import 'dart:math' as math;

import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/railway/domain/entities/train_color.dart';

// PLANNER: the "never impossible, never a collision" guarantee.
//
// Trains never stop and have constant speed, so a train that leaves at t0 occupies a point at
// path distance d during [t0 + d/v, t0 + (d + L)/v]. A new train is released only if:
//  (1) no collision is possible: every train reserves ALL routes it could physically take (any
//      switch setting, so also after a wrong tap). At every shared node the occupancy windows are
//      apart by a safety margin, and on every shared edge the order of the two trains is the same
//      at both ends (no overtaking). Positions are linear in time, so both ends prove the edge.
//  (2) a one-finger tap schedule exists that sets every switch in time: each tap comes after the
//      train in front has passed the switch, at least `react` s after the train left the tunnel,
//      before the train arrives, and taps are at least `tapSpacing` apart (earliest deadline
//      first). The schedule itself is the proof that a perfect solution exists.
// If either fails, the train waits in the tunnel.

/// When a train is at a node, and which way the switch must point for it (null = any way).
class Visit {
  Visit(this.node, this.tIn, this.tOut);

  final String node;
  final double tIn;
  final double tOut;
  int? dir;
}

class Plan {
  const Plan(this.visits, this.edgeSet);

  final Map<String, Visit> visits;
  final Set<String> edgeSet;
}

/// A tap the player has to make (also what the autopilot does).
class TapJob {
  TapJob({required this.sw, required this.dir, required this.ready, required this.deadline, this.onIce = false});

  final String sw;
  final int dir;
  final double ready;
  final double deadline;

  /// The switch is frozen: the first tap only breaks the ice, a second one turns it.
  final bool onIce;
  double at = 0;
  bool done = false;
}

/// What the planner needs to know about a train.
abstract interface class PlannedTrain {
  Plan get plan;
  double get v;
  double get seenAt;
  double get react;
}

Plan _visitsFromEdges(TrackMap map, String tunnelId, List<List<String>> edgeLists, double t0, double v, double len) {
  final Map<String, Visit> visits = {};
  final Set<String> edgeSet = {};
  final Map<String, Set<int>> used = {};
  void add(String nodeId, double d) {
    visits.putIfAbsent(nodeId, () => Visit(nodeId, t0 + d / v, t0 + (d + len) / v));
  }

  for (final List<String> list in edgeLists) {
    double d = 0;
    add(tunnelId, 0);
    for (final String eid in list) {
      final TrackEdge e = map.edges[eid]!;
      final TrackNode from = map.nodes[e.from]!;
      edgeSet.add(eid);
      if (from.type == NodeType.switchNode) {
        used.putIfAbsent(e.from, () => {}).add(from.outs.indexOf(eid));
      }
      d += e.len;
      add(e.to, d);
    }
  }
  used.forEach((sw, set) {
    visits[sw]!.dir = set.length == 1 ? set.first : null;
  });
  return Plan(visits, edgeSet);
}

/// Reservation over every route from the tunnel (any switch setting), with switch directions taken
/// from the routes to the train's own colours (what the player has to set).
Plan safePlan(TrackMap map, String tunnelId, List<TrainColor> colors, double t0, double v, double len) {
  final List<Route> routes = map.paths[tunnelId]!;
  final Plan all = _visitsFromEdges(map, tunnelId, [for (final Route p in routes) p.edges], t0, v, len);
  final Plan own = _visitsFromEdges(
    map,
    tunnelId,
    [
      for (final Route p in routes)
        if (colors.contains(p.color)) p.edges,
    ],
    t0,
    v,
    len,
  );
  for (final Visit x in all.visits.values) {
    x.dir = own.visits[x.node]?.dir;
  }
  return all;
}

/// True when two trains could meet anywhere.
bool pairConflict(PlannedTrain a, PlannedTrain b, PlannerConfig cfg) {
  final double m = cfg.marginPx / (a.v < b.v ? a.v : b.v);
  for (final MapEntry<String, Visit> e in a.plan.visits.entries) {
    final Visit va = e.value;
    final Visit? vb = b.plan.visits[e.key];
    if (vb == null) {
      continue;
    }
    if (!(vb.tIn >= va.tOut + m || va.tIn >= vb.tOut + m)) {
      return true;
    }
  }
  for (final String eid in a.plan.edgeSet) {
    if (!b.plan.edgeSet.contains(eid)) {
      continue;
    }
    final List<String> ends = eid.split('>');
    final double s1 = (a.plan.visits[ends[0]]!.tIn - b.plan.visits[ends[0]]!.tIn).sign;
    final double s2 = (a.plan.visits[ends[1]]!.tIn - b.plan.visits[ends[1]]!.tIn).sign;
    if (s1 != s2) {
      return true;
    }
  }
  return false;
}

/// The one-finger tap schedule for all trains, or null when none exists. The first turn of a switch in [frozen] takes
/// two taps; nobody is expected to tap a switch before its time in [notBefore] (it just froze or turned by itself).
List<TapJob>? planTaps(
  TrackMap map,
  List<PlannedTrain> trains,
  Map<String, int> switches,
  double now,
  PlannerConfig cfg, {
  Set<String> frozen = const {},
  Map<String, double> notBefore = const {},
}) {
  final List<TapJob> jobs = [];
  for (final TrackNode n in map.nodes.values) {
    if (n.type != NodeType.switchNode) {
      continue;
    }
    final List<(PlannedTrain, Visit)> list = [
      for (final PlannedTrain tr in trains)
        if (tr.plan.visits[n.id] != null && tr.plan.visits[n.id]!.tOut > now) (tr, tr.plan.visits[n.id]!),
    ]..sort((a, b) => a.$2.tIn.compareTo(b.$2.tIn));
    int state = switches[n.id] ?? 0;
    double free = math.max(now, notBefore[n.id] ?? now);
    bool ice = frozen.contains(n.id);
    for (final (PlannedTrain tr, Visit v) in list) {
      // No locks: once a train's head is past the switch its way is fixed, so the switch is free again.
      final double busyTill = v.tIn;
      if (v.tIn <= now || v.dir == null) {
        free = free > busyTill ? free : busyTill;
        continue;
      }
      if (v.dir != state) {
        final double r = [free + cfg.unlockReact, tr.seenAt + tr.react, now].reduce((a, b) => a > b ? a : b);
        jobs.add(TapJob(sw: n.id, dir: v.dir!, ready: r, deadline: v.tIn - cfg.tapLead, onIce: ice));
        ice = false;
        state = v.dir!;
      }
      free = free > busyTill ? free : busyTill;
    }
  }
  jobs.sort((a, b) => a.deadline.compareTo(b.deadline));
  double last = double.negativeInfinity;
  for (final TapJob j in jobs) {
    final double tau = j.ready > last + cfg.tapSpacing ? j.ready : last + cfg.tapSpacing;
    final double end = j.onIce ? tau + cfg.tapSpacing : tau;
    if (end > j.deadline) {
      return null;
    }
    j.at = tau;
    last = end;
  }
  return jobs;
}
