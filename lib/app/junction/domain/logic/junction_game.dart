import 'dart:math' as math;

import '/app/endless/domain/events/endless_event.dart';
import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/endless_game.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/app/junction/domain/logic/junction_maps.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/score_effect.dart';

enum ChangePhase { announce, show, borrowed, back }

/// A change of a swap level: [ids] take the colours [to] (and later [back], when they [borrowed] a colour).
class StationChange {
  const StationChange({required this.ids, required this.to, required this.back, this.borrowed, this.source});

  final List<String> ids;
  final List<TrainColor> to;
  final List<TrainColor> back;

  /// More than two stations move at once (every free station takes another one's colour).
  bool get shuffle => borrowed == null && ids.length > 2;

  /// The colour two stations took from [source] for a while; null for a swap or a shuffle.
  final TrainColor? borrowed;
  final String? source;
}

/// One Junction level on top of the endless simulation (same planner, so the same guarantees: no collisions, a
/// perfect player never loses a life). Counts the trains that meet the goal; after the goal no new train leaves, and
/// the level is won when the track is empty.
class JunctionGame {
  JunctionGame(this.level, {int? seed, bool autopilot = false})
    : sim = EndlessGame(
        cfg: configFor(level),
        seed: seed,
        autopilot: autopilot,
        startDelivered: level.start,
        favour: {?level.color, if (level.has(JunctionTwist.everyStation)) ...JunctionMaps.colors(level.map)},
        favourChance: level.has(JunctionTwist.everyStation) ? 0.8 : 0.55,
      ),
      _rng = math.Random(seed ?? DateTime.now().microsecondsSinceEpoch) {
    _swapAt = level.has(JunctionTwist.swap) ? 14 : double.infinity;
    _gustAt = level.has(JunctionTwist.wind) ? 7 : double.infinity;
    _frostAt = level.has(JunctionTwist.ice) ? 4 : double.infinity;
  }

  final JunctionLevel level;
  final EndlessGame sim;

  /// Trains that count toward the goal so far.
  int counted = 0;

  /// Trains that reached each station ([JunctionTwist.everyStation]).
  final Map<TrainColor, int> perStation = {};

  /// Lives went to 0 once and a rewarded ad brought one back (then at most 1 star).
  bool revived = false;
  bool won = false;

  final math.Random _rng;
  double _swapAt = double.infinity;
  double _swapT = 0;

  // wind and frost: the switch they are about to take, since when, and when the next one comes
  double _gustAt = double.infinity;
  double _frostAt = double.infinity;
  double _since = 0;

  /// The switch the wind blows at ([frost]: that freezes over), announced before anything happens to it.
  String? threatened;
  bool frost = false;

  /// How far the wind or the frost has come, 0 to 1.
  double get threat => threatened == null ? 0 : ((sim.time - _since) / _warning).clamp(0, 1);

  static const double _warning = 1.2;

  /// The change being announced or in effect (a swap level), null otherwise.
  StationChange? change;
  ChangePhase? phase;

  /// The stations that blink: the ones about to change, and for a while the ones that just did.
  List<String>? blinking;

  /// Grows with every announcement, so the screen can pop its banner.
  int announcements = 0;

  bool get lost => sim.mode == EndlessMode.over;

  /// Stars for a won level: 3 without a mistake, 1 when a rewarded ad saved it.
  int get stars => revived ? 1 : 3;

  /// Runs the simulation; the events stay in [EndlessGame.events] for the caller.
  void update(double dt) {
    if (won) {
      return;
    }
    final int from = sim.events.length;
    sim.update(dt);
    for (int i = from; i < sim.events.length; i++) {
      final EndlessEvent e = sim.events[i];
      if (e is TrainDelivered) {
        _count(e);
      }
    }
    // no points in Junction: only the poof of a wrong station stays, and what a golden train was worth
    sim.effects.removeWhere((e) => e.kind == ScoreEffectKind.points && e.color != null);
    _swapTick();
    _weatherTick();
    final bool goal = counted >= level.goal;
    sim.holdSpawns = goal || _holding;
    if (goal && sim.trains.isEmpty && sim.mode == EndlessMode.play) {
      won = true;
    }
  }

  void _count(TrainDelivered e) {
    if (level.has(JunctionTwist.everyStation)) {
      perStation.update(e.station, (n) => n + 1, ifAbsent: () => 1);
      final int each = level.each;
      counted = perStation.values.fold(0, (sum, n) => sum + math.min(n, each));
      sim.favour = {
        for (final TrainColor c in JunctionMaps.colors(level.map))
          if ((perStation[c] ?? 0) < each) c,
      };
    } else if (level.color == null || e.station == level.color) {
      counted += e.gold ? JunctionLevel.goldWorth : 1;
      if (e.gold) {
        final TrackNode at = sim.map.nodes.values.firstWhere((n) => n.color == e.station);
        sim.effects.add(
          ScoreEffect(
            kind: ScoreEffectKind.points,
            x: at.x + 26,
            y: at.y - 22,
            time: sim.time,
            points: JunctionLevel.goldWorth,
          ),
        );
      }
    }
  }

  // Wind and ice (Nick 28.12.: more interesting levels). Announced 1.2 s ahead on the switch itself, and done only when
  // the planner finds a tap schedule for it, so the player always has time to answer.
  void _weatherTick() {
    final double t = sim.time;
    final String? at = threatened;
    if (at != null) {
      if (t - _since < _warning) {
        return;
      }
      // a train came too close meanwhile: wait a little, then let it go
      if (sim.disturb(at, turn: !frost) || t - _since > _warning + 1.5) {
        threatened = null;
        if (frost) {
          _frostAt = t + 3 + _rng.nextDouble() * 3;
        } else {
          _gustAt = t + 3 + _rng.nextDouble() * 3;
        }
      }
      return;
    }
    if (sim.mode != EndlessMode.play || counted >= level.goal || t < math.min(_gustAt, _frostAt)) {
      return;
    }
    final bool cold = _frostAt <= _gustAt;
    final List<String> can = sim.switches.keys.where((s) => sim.canDisturb(s, turn: !cold)).toList();
    // never more than half of the switches under ice
    if (can.isEmpty || (cold && sim.frozen.length >= (sim.switches.length / 2).ceil())) {
      if (cold) {
        _frostAt = t + 0.5;
      } else {
        _gustAt = t + 0.5;
      }
      return;
    }
    // where a train is coming it matters
    final List<String> awaited = can.where(sim.isAwaited).toList();
    final List<String> from = awaited.isNotEmpty && _rng.nextDouble() < 0.7 ? awaited : can;
    threatened = from[_rng.nextInt(from.length)];
    frost = cold;
    _since = t;
  }

  // Swap levels (Nick 10.12.: sudden and often): every 10-15 s the stations change, announced 1.5 s ahead with the
  // stations blinking. Either two stations trade colours, or two take a third one's colour for 10 s and then go back.
  // Fair: a change only touches colours no train on the track carries, nothing new leaves during an announcement, and
  // going back waits until no train of the borrowed colour is out.
  void _swapTick() {
    final double t = sim.time;
    switch (phase) {
      case null:
        if (sim.mode == EndlessMode.play && t >= _swapAt) {
          change = _plan();
          if (change == null) {
            _swapAt = t + 0.5;
          } else {
            phase = ChangePhase.announce;
            _swapT = t;
            blinking = change!.borrowed == null ? change!.ids : [change!.source!, ...change!.ids];
            announcements++;
          }
        }
      case ChangePhase.announce:
        if (t - _swapT >= 1.5) {
          _apply(change!.to);
          phase = change!.borrowed == null ? ChangePhase.show : ChangePhase.borrowed;
          _swapT = t;
        }
      case ChangePhase.show:
        if (t - _swapT >= 1.5) {
          phase = null;
          change = null;
          blinking = null;
          _swapAt = t + 10 + _rng.nextDouble() * 5;
        }
      case ChangePhase.borrowed:
        if (t - _swapT >= 1.5) {
          blinking = null;
        }
        if (t - _swapT >= 10) {
          phase = ChangePhase.back;
          _swapT = t;
          blinking = change!.ids;
          announcements++;
        }
      case ChangePhase.back:
        if (t - _swapT >= 1.5 && !_onTrack().contains(change!.borrowed)) {
          _apply(change!.back);
          phase = ChangePhase.show;
          _swapT = t;
        }
    }
  }

  bool get _holding => phase == ChangePhase.announce || phase == ChangePhase.back;

  Set<TrainColor> _onTrack() => {for (final Train tr in sim.trains) ...tr.colors};

  StationChange? _plan() {
    final Set<TrainColor> busy = _onTrack();
    final List<String> st = [
      for (final TrackNode n in sim.map.nodes.values)
        if (n.type == NodeType.station) n.id,
    ];
    TrainColor col(String id) => sim.map.nodes[id]!.color!;
    final List<String> free = st.where((id) => !busy.contains(col(id)) && col(id) != level.color).toList();
    if (free.length < 2) {
      return null;
    }
    final double roll = _rng.nextDouble();
    // shuffle (Nick 11.12.): every free station takes another one's colour, none keeps its own
    if (roll < 0.3 && free.length >= 3) {
      final List<TrainColor> cs = [for (final String id in free) col(id)];
      final int k = 1 + _rng.nextInt(free.length - 1);
      return StationChange(
        ids: List.of(free),
        to: [for (int i = 0; i < free.length; i++) cs[(i + k) % free.length]],
        back: const [],
      );
    }
    final String x = free.removeAt(_rng.nextInt(free.length));
    final String y = free.removeAt(_rng.nextInt(free.length));
    if (roll < 0.75) {
      return StationChange(ids: [x, y], to: [col(y), col(x)], back: const []);
    }
    final List<String> src = st.where((id) => id != x && id != y).toList();
    final String from = src[_rng.nextInt(src.length)];
    return StationChange(
      ids: [x, y],
      to: [col(from), col(from)],
      back: [col(x), col(y)],
      borrowed: col(from),
      source: from,
    );
  }

  void _apply(List<TrainColor> colors) {
    for (int i = 0; i < colors.length; i++) {
      sim.map.recolor(change!.ids[i], colors[i]);
    }
    sim.repickIfGone();
  }

  /// After a rewarded ad: on with 1 life.
  bool revive() {
    if (!sim.revive()) {
      return false;
    }
    revived = true;
    return true;
  }

  /// The endless config for [level]: one stage, its lives, its rush, the side tunnels open for three tunnels.
  static EndlessConfig configFor(JunctionLevel level) {
    final bool three = level.has(JunctionTwist.threeTunnels);
    final StageEase? ease = three
        ? const StageEase(speedMul: 0.85, gapMul: 1.15, reactMul: 1.1, over: 6)
        : level.intro
        ? const StageEase(speedMul: 0.7, gapMul: 1.5, reactMul: 1.3, over: 10)
        : !JunctionMaps.busy.contains(level.map)
        ? null
        : const StageEase(speedMul: 0.85, gapMul: 1.2, reactMul: 1.15, over: 8);
    final int? rush = three ? null : level.rushFirst;
    return EndlessConfig(
      lives: level.lives,
      // bigger trains than the endless mode (Nick 10.12.), with gaps to match, so the planner's guarantees hold
      car: const CarConfig(length: 22, spacing: 26, width: 17, collisionDist: 17),
      planner: const PlannerConfig(marginPx: 40, repickAfter: 1, repickTries: 8),
      trainTypes: _trainTypes,
      stages: [
        EndlessStage(at: level.start, level: EndlessLevel.start, map: level.map, types: level.types, ease: ease),
      ],
      rush: rush == null
          ? const RushConfig(firstAt: 1 << 30)
          : RushConfig(firstAt: rush, every: rush + 4, doubleFrom: 45),
      maps: three ? {level.map: _openTunnels(JunctionMaps.all[level.map]!)} : JunctionMaps.all,
      goldChance: level.has(JunctionTwist.gold) ? 0.22 : 0,
    );
  }

  // the express must feel fast (Nick 11.12.); it is alone on the track, and the planner still gives it enough time
  static final Map<TrainType, TrainTypeConfig> _trainTypes = {
    ...EndlessConfig.defaultTrainTypes,
    TrainType.fast: const TrainTypeConfig(
      cars: 2,
      speedMul: 2.4,
      points: 15,
      announce: 1.8,
      quietBefore: 2.0,
      exclusive: true,
    ),
  };

  static MapDef _openTunnels(MapDef m) => MapDef(
    nodes: [for (final NodeDef n in m.nodes) NodeDef(n.id, n.type, n.x, n.y, color: n.color)],
    edges: m.edges,
    stationScale: m.stationScale,
  );
}
