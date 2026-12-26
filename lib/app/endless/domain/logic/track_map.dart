import 'dart:math' as math;

import '/app/endless/domain/logic/endless_config.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/vec.dart';

/// A node of the track graph (tunnel, switch, merge or station).
class TrackNode {
  TrackNode(this.def);

  final NodeDef def;

  /// Outgoing edges. On a switch, sorted top to bottom: index 0 = upper way, 1 = lower way.
  final List<String> outs = [];
  final List<String> ins = [];

  String get id => def.id;
  NodeType get type => def.type;
  double get x => def.x;
  double get y => def.y;
  TrainColor? get color => swapped ?? def.color;

  /// A station's colour after a Junction swap (null: its own colour).
  TrainColor? swapped;
  bool get rush => def.rush;
}

/// A piece of track between two nodes, sampled as a smooth curve.
class TrackEdge {
  TrackEdge(this.id, this.from, this.to, this.pts, this.cum) : len = cum.last;

  final String id;
  final String from;
  final String to;
  final List<Vec> pts;
  final List<double> cum;
  final double len;

  TrackPoint pointAt(double s) {
    final double d = s.clamp(0.0, len);
    int lo = 0;
    int hi = cum.length - 1;
    while (hi - lo > 1) {
      final int mid = (lo + hi) >> 1;
      if (cum[mid] <= d) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final double seg = (cum[hi] - cum[lo]) == 0 ? 1 : cum[hi] - cum[lo];
    final double f = (d - cum[lo]) / seg;
    final Vec a = pts[lo];
    final Vec b = pts[hi];
    return TrackPoint(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, math.atan2(b.y - a.y, b.x - a.x));
  }
}

/// One tunnel → station route. In a valid map every (tunnel, station) pair has exactly one,
/// so a train's colour fully determines its path.
class Route {
  const Route(this.station, this.color, this.edges);

  final String station;
  final TrainColor color;
  final List<String> edges;
}

class TrackMap {
  TrackMap._(this.def, this.nodes, this.edges, this.paths);

  /// Builds the graph. Trains run left to right, every node faces right.
  factory TrackMap.build(MapDef def, {bool geometryOnly = false}) {
    final Map<String, TrackNode> nodes = {for (final NodeDef n in def.nodes) n.id: TrackNode(n)};
    final Map<String, TrackEdge> edges = {};
    for (final (String a, String b) in def.edges) {
      final String id = '$a>$b';
      final TrackNode na = nodes[a]!;
      final TrackNode nb = nodes[b]!;
      final double d = math.sqrt(math.pow(nb.x - na.x, 2) + math.pow(nb.y - na.y, 2));
      final double k = 0.42 * d;
      final List<Vec> pts = _bezier(Vec(na.x, na.y), Vec(na.x + k, na.y), Vec(nb.x - k, nb.y), Vec(nb.x, nb.y), 40);
      final List<double> cum = [0];
      for (int i = 1; i < pts.length; i++) {
        cum.add(cum[i - 1] + math.sqrt(math.pow(pts[i].x - pts[i - 1].x, 2) + math.pow(pts[i].y - pts[i - 1].y, 2)));
      }
      edges[id] = TrackEdge(id, a, b, pts, cum);
      na.outs.add(id);
      nb.ins.add(id);
    }
    for (final TrackNode n in nodes.values) {
      if (n.type == NodeType.switchNode) {
        n.outs.sort((e1, e2) => nodes[edges[e1]!.to]!.y.compareTo(nodes[edges[e2]!.to]!.y));
      }
    }
    final TrackMap map = TrackMap._(def, nodes, edges, {});
    if (!geometryOnly) {
      map.paths.addAll(map._computePaths());
    }
    return map;
  }

  final MapDef def;
  final Map<String, TrackNode> nodes;
  final Map<String, TrackEdge> edges;

  /// Every tunnel → station route, by tunnel id.
  final Map<String, List<Route>> paths;

  /// Station [id] takes colour [c] (a Junction change, only when no train on the track carries either colour).
  void recolor(String id, TrainColor c) {
    nodes[id]!.swapped = c;
    paths.updateAll((_, list) => [for (final Route r in list) Route(r.station, nodes[r.station]!.color!, r.edges)]);
  }

  static List<Vec> _bezier(Vec p0, Vec p1, Vec p2, Vec p3, int n) {
    final List<Vec> pts = [];
    for (int i = 0; i <= n; i++) {
      final double t = i / n;
      final double u = 1 - t;
      pts.add(
        Vec(
          u * u * u * p0.x + 3 * u * u * t * p1.x + 3 * u * t * t * p2.x + t * t * t * p3.x,
          u * u * u * p0.y + 3 * u * u * t * p1.y + 3 * u * t * t * p2.y + t * t * t * p3.y,
        ),
      );
    }
    return pts;
  }

  /// The edge a train takes when its head leaves [nodeId]; null at a station.
  String? nextEdge(String nodeId, Map<String, int> switches) {
    final TrackNode n = nodes[nodeId]!;
    if (n.type == NodeType.station) {
      return null;
    }
    if (n.type == NodeType.switchNode) {
      return n.outs[switches[nodeId] ?? 0];
    }
    return n.outs.first;
  }

  Map<String, List<Route>> _computePaths() {
    final Map<String, List<Route>> res = {};
    for (final TrackNode t in nodes.values.where((n) => n.type == NodeType.tunnel)) {
      final List<Route> list = [];
      void walk(String nodeId, List<String> soFar) {
        final TrackNode n = nodes[nodeId]!;
        if (n.type == NodeType.station) {
          list.add(Route(nodeId, n.color!, soFar));
          return;
        }
        for (final String eid in n.type == NodeType.switchNode ? n.outs : [n.outs.first]) {
          walk(edges[eid]!.to, [...soFar, eid]);
        }
      }

      walk(t.id, []);
      res[t.id] = list;
    }
    return res;
  }

  /// Problems with the map: two routes to one station, or a tunnel that reaches no station.
  List<String> validate() {
    final List<String> problems = [];
    paths.forEach((t, list) {
      final Set<String> seen = {};
      for (final Route p in list) {
        if (!seen.add(p.station)) {
          problems.add('two routes $t → ${p.station}');
        }
      }
      if (list.isEmpty) {
        problems.add('tunnel $t reaches no station');
      }
    });
    return problems;
  }

  /// The switch closest to a tap, within [radius].
  String? switchAt(double x, double y, double radius) {
    String? best;
    double bd = radius;
    for (final TrackNode n in nodes.values) {
      if (n.type != NodeType.switchNode) {
        continue;
      }
      final double d = math.sqrt(math.pow(n.x - x, 2) + math.pow(n.y - y, 2));
      if (d < bd) {
        bd = d;
        best = n.id;
      }
    }
    return best;
  }
}
