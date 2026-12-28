import 'dart:math' as math;

import '/app/endless/domain/events/endless_event.dart';
import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/planner.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/railway/domain/entities/game_banner.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/score_effect.dart';
import '/app/railway/domain/logic/vec.dart';

enum EndlessMode { play, drain, morph, over }

enum TrainState { run, docking, done, dead }

/// A train on the track. Part of the running simulation, so it changes every frame.
class Train implements PlannedTrain {
  Train({
    required this.id,
    required this.colors,
    required this.rainbow,
    required this.type,
    required this.tunnel,
    required this.v,
    required this.len,
    required this.cars,
    required this.t0,
    required this.seenAt,
    required this.react,
    required this.plan,
    this.gold = false,
  });

  final int id;
  final List<TrainColor> colors;
  final bool rainbow;
  final TrainType type;
  final String tunnel;
  @override
  final double v;
  final double len;
  final int cars;

  /// When the train leaves the tunnel (later than now for an announced express).
  final double t0;
  @override
  final double seenAt;
  @override
  final double react;
  @override
  final Plan plan;
  final bool gold;

  final List<String> route = [];
  final List<double> routeCum = [];
  double head = 0;
  TrainState state = TrainState.run;

  /// Turned the wrong way: blinks and goes wherever the track takes it.
  bool lost = false;
}

/// The train waiting in the tunnel.
class NextTrain {
  const NextTrain({
    required this.tunnel,
    required this.type,
    required this.colors,
    required this.rainbow,
    this.gold = false,
  });

  final String tunnel;
  final TrainType type;
  final List<TrainColor> colors;
  final bool rainbow;
  final bool gold;
}

enum RushPhase { fadeIn, open, fadeOut }

class _RushTunnel {
  _RushTunnel(this.left);

  RushPhase phase = RushPhase.fadeIn;
  int left;
}

/// Endless mode simulation: trains leave tunnels, the player sets switches, trains reach stations.
/// Pure logic, no drawing. Guarantees (tested): trains never collide, whatever the player does,
/// and a perfect player never loses a life.
class EndlessGame {
  EndlessGame({
    this.cfg = const EndlessConfig(),
    int? seed,
    this.autopilot = false,
    int startStage = 0,
    int? startDelivered,
    this.favour = const {},
    this.favourChance = 0.3,
  }) : _rng = math.Random(seed ?? DateTime.now().microsecondsSinceEpoch) {
    final int st = startStage.clamp(0, cfg.stages.length - 1);
    stageIdx = st;
    delivered = startDelivered ?? cfg.stages[st].at;
    lives = cfg.lives;
    _nextRushAt = cfg.rush.firstAt + delivered;
    _setMap(cfg.stages[st].map);
    _pickNext();
    _nextSpawnAt = cfg.firstSpawnDelay;
  }

  final EndlessConfig cfg;
  final bool autopilot;

  /// Junction, the colours the goal still needs: a normal train takes one of them more often ([favourChance]), so the
  /// level does not drag.
  Set<TrainColor> favour;
  final double favourChance;

  /// Junction winter: frozen switches; the first tap breaks the ice, the next one turns the switch.
  final Set<String> frozen = {};

  // when the player can first be expected to tap a switch that froze or turned by itself
  final Map<String, double> _notBefore = {};

  /// No new train leaves while this is on (a Junction level reached its goal and the track empties).
  bool holdSpawns = false;
  final math.Random _rng;

  double time = 0;
  final List<Train> trains = [];
  int _nextId = 1;
  final Map<String, int> switches = {};
  late int lives;
  int score = 0;
  late int delivered;
  int streak = 0;
  final List<EndlessEvent> events = [];
  final List<ScoreEffect> effects = [];
  EndlessMode mode = EndlessMode.play;
  List<TapJob> _tapPlan = [];
  late int stageIdx;
  late String mapId;
  late TrackMap map;
  late NextTrain next;
  double _nextSpawnAt = 0;
  double? _lastT0;
  List<TrainColor>? _lastColors;
  EndlessLoss? lastLoss;

  // map change (4 → 8 stations): drain the track, then morph
  String? _pendingMap;
  GameBanner? _pendingBanner;
  double morphT = 0;
  MapDef? morphFrom;
  MapDef? morphTo;

  // rush sessions
  final Map<String, _RushTunnel> _rush = {};
  final Map<String, double> tunnelAlpha = {};
  late int _nextRushAt;

  /// Test counters.
  int collisions = 0;
  int spawned = 0;
  double minWindow = double.infinity;

  EndlessStage get stage => cfg.stages[stageIdx];
  double get nextSpawnAt => _nextSpawnAt;
  int get multiplier => math.min(cfg.comboMax, 1 + streak ~/ cfg.comboEvery);

  void _setMap(String id) {
    mapId = id;
    map = TrackMap.build(cfg.maps[id]!);
    for (final TrackNode n in map.nodes.values) {
      if (n.type == NodeType.switchNode) {
        switches.putIfAbsent(n.id, () => 0);
      }
    }
  }

  double _diff(String key) {
    final int n = delivered;
    final double val = switch (key) {
      'speed' => cfg.speed.at(n),
      'spawnGap' => cfg.spawnGap.at(n),
      _ => cfg.react.at(n),
    };
    final StageEase? e = stage.ease;
    if (e == null || n - stage.at >= e.over) {
      return val;
    }
    final double k = math.max(0, n - stage.at) / e.over;
    final double mul = switch (key) {
      'speed' => e.speedMul,
      'spawnGap' => e.gapMul,
      _ => e.reactMul,
    };
    return val * (mul + (1 - mul) * k);
  }

  // ---- rush sessions ----
  List<String> get _rushTunnels => [
    for (final TrackNode n in map.nodes.values)
      if (n.type == NodeType.tunnel && n.rush) n.id,
  ];

  bool _tunnelOpen(String id) {
    if (!map.nodes[id]!.rush) {
      return true;
    }
    final _RushTunnel? r = _rush[id];
    return r != null && r.phase == RushPhase.open && r.left > 0;
  }

  void _maybeStartRush() {
    final RushConfig rc = cfg.rush;
    if (_rush.isNotEmpty || delivered < _nextRushAt) {
      return;
    }
    List<String> ids = _rushTunnels;
    if (ids.isEmpty) {
      return;
    }
    if (!(delivered >= rc.doubleFrom && _rng.nextDouble() < rc.doubleChance)) {
      ids = [ids[_rng.nextInt(ids.length)]];
    }
    for (final String id in ids) {
      _rush[id] = _RushTunnel(rc.trains);
      tunnelAlpha[id] = tunnelAlpha[id] ?? 0;
    }
    events.add(const EndlessBanner(GameBanner.rush));
  }

  void _stepRush(double h) {
    final double k = h / cfg.rush.fade;
    for (final String id in _rush.keys.toList()) {
      final _RushTunnel r = _rush[id]!;
      if (r.phase == RushPhase.fadeIn) {
        tunnelAlpha[id] = math.min(1, (tunnelAlpha[id] ?? 0) + k);
        if (tunnelAlpha[id]! >= 1) {
          r.phase = RushPhase.open;
        }
      } else if (r.phase == RushPhase.open && r.left <= 0) {
        // close once its last train has left the tunnel track and it is not the waiting train
        final bool busy =
            trains.any((t) => t.tunnel == id && t.state == TrainState.run && t.route.length < 2) || next.tunnel == id;
        if (!busy) {
          r.phase = RushPhase.fadeOut;
        }
      } else if (r.phase == RushPhase.fadeOut) {
        tunnelAlpha[id] = math.max(0, tunnelAlpha[id]! - k);
        if (tunnelAlpha[id]! <= 0) {
          _rush.remove(id);
          if (_rush.isEmpty) {
            _nextRushAt = delivered + cfg.rush.every;
          }
        }
      }
    }
  }

  TrainType _pickType() {
    final List<MapEntry<TrainType, double>> w = stage.types.entries.where((e) => e.value > 0).toList();
    double r = _rng.nextDouble() * w.fold<double>(0, (s, e) => s + e.value);
    for (final MapEntry<TrainType, double> e in w) {
      r -= e.value;
      if (r <= 0) {
        return e.key;
      }
    }
    return w.last.key;
  }

  void _pickNext() {
    final List<String> tunnels = map.paths.keys.where(_tunnelOpen).toList();
    final String tunnel = tunnels[_rng.nextInt(tunnels.length)];
    final TrainType type = _pickType();
    List<TrainColor> opts = [for (final Route p in map.paths[tunnel]!) p.color];
    // An express never takes the colour of the train before it.
    if (type == TrainType.fast && _lastColors != null) {
      final List<TrainColor> o = opts.where((c) => !_lastColors!.contains(c)).toList();
      if (o.isNotEmpty) {
        opts = o;
      }
    }
    final int want = cfg.trainTypes[type]!.colors;
    final List<TrainColor> colors;
    // two Junction stations can share a colour for a while: a train still gets different colours
    final int distinct = opts.toSet().length;
    if (want == 0) {
      colors = opts.toSet().toList();
    } else {
      final List<TrainColor> pool = List.of(opts);
      final List<TrainColor> picked = [];
      while (picked.length < math.min(want, distinct)) {
        final TrainColor c = pool.removeAt(_rng.nextInt(pool.length));
        if (!picked.contains(c)) {
          picked.add(c);
        }
      }
      picked.sort((a, b) => opts.indexOf(a).compareTo(opts.indexOf(b)));
      colors = picked;
    }
    final bool gold = cfg.goldChance > 0 && type == TrainType.normal && _rng.nextDouble() < cfg.goldChance;
    final List<TrainColor> wanted = opts.where(favour.contains).toSet().toList();
    if (wanted.isNotEmpty &&
        type == TrainType.normal &&
        !favour.contains(colors.first) &&
        _rng.nextDouble() < favourChance) {
      final TrainColor c = wanted[_rng.nextInt(wanted.length)];
      next = NextTrain(tunnel: tunnel, type: type, colors: [c], rainbow: false, gold: gold);
      return;
    }
    next = NextTrain(tunnel: tunnel, type: type, colors: colors, rainbow: want == 0, gold: gold);
  }

  /// After Junction stations changed colour: picks the waiting train again when one of its colours has no station that
  /// its tunnel reaches.
  void repickIfGone() {
    final Set<TrainColor> have = {for (final Route r in map.paths[next.tunnel]!) r.color};
    if (!next.colors.every(have.contains)) {
      _pickNext();
    }
  }

  void _released() {
    _lastT0 = trains.last.t0;
    _pickNext();
    _nextSpawnAt = math.max(time + _diff('spawnGap'), trains.last.t0);
  }

  // The waiting train cannot leave fairly: another one takes its place. With more tries the first that can leave does,
  // so the track never stays empty for long.
  void _repick() {
    for (int i = 0; i < cfg.planner.repickTries; i++) {
      _pickNext();
      final TrainTypeConfig tt = cfg.trainTypes[next.type]!;
      final bool quiet = tt.quietBefore == 0 || time >= (_lastT0 ?? double.negativeInfinity) + tt.quietBefore;
      if (cfg.planner.repickTries > 1 && quiet && _tryRelease()) {
        _released();
        return;
      }
    }
    _nextSpawnAt = time;
  }

  /// Can the waiting train leave the tunnel now (planner guarantees)?
  bool _tryRelease() {
    final NextTrain nx = next;
    final TrainTypeConfig tt = cfg.trainTypes[nx.type]!;
    final double v = _diff('speed') * tt.speedMul * (nx.gold ? cfg.goldSpeedMul : 1);
    final double len = tt.cars * cfg.car.spacing;
    final double t0 = time + tt.announce;
    final Train cand = Train(
      id: _nextId,
      colors: nx.colors,
      rainbow: nx.rainbow,
      type: nx.type,
      tunnel: nx.tunnel,
      v: v,
      len: len,
      cars: tt.cars,
      t0: t0,
      seenAt: t0,
      react: _diff('react'),
      plan: safePlan(map, nx.tunnel, nx.colors, t0, v, len),
      gold: nx.gold,
    );
    // Every train reserves ALL ways it could take, so trains never meet, also after a wrong turn.
    for (final Train t in trains) {
      if ((t.state == TrainState.run || t.state == TrainState.docking) && pairConflict(t, cand, cfg.planner)) {
        return false;
      }
    }
    final List<PlannedTrain> active = [...trains.where((t) => !t.lost), cand];
    final List<TapJob>? plan = planTaps(
      map,
      active,
      switches,
      time,
      cfg.planner,
      frozen: frozen,
      notBefore: _notBefore,
    );
    if (plan == null) {
      return false;
    }
    _nextId++;
    cand.route.add(map.nodes[nx.tunnel]!.outs.first);
    cand.routeCum.add(0);
    trains.add(cand);
    _lastColors = cand.colors;
    final _RushTunnel? r = _rush[nx.tunnel];
    if (r != null && r.left > 0) {
      r.left--;
    }
    _tapPlan = plan;
    spawned++;
    for (final TapJob j in plan) {
      minWindow = math.min(minWindow, j.deadline - j.ready);
    }
    events.add(tt.announce > 0 ? ExpressAnnounced(cand.id) : TrainLeft(cand.id));
    return true;
  }

  /// The player taps a switch. Switches are never locked: a train past a switch keeps its way.
  void tap(String switchId) {
    if (mode == EndlessMode.over) {
      return;
    }
    if (frozen.remove(switchId)) {
      events.add(IceBroken(switchId));
      return;
    }
    switches[switchId] = 1 - (switches[switchId] ?? 0);
    events.add(SwitchFlipped(switchId));
  }

  // The tap schedule if [sw] turned ([turn]) or froze right now; null when the player could not make it any more, or
  // when a train is too close to it.
  List<TapJob>? _planWith(String sw, {required bool turn}) {
    final List<Train> active = trains.where((t) => t.state == TrainState.run && !t.lost).toList();
    for (final Train t in active) {
      final double at = t.plan.visits[sw]?.tIn ?? double.negativeInfinity;
      if (at > time && at < time + 1.5) {
        return null;
      }
    }
    return planTaps(
      map,
      active,
      {...switches, if (turn) sw: 1 - (switches[sw] ?? 0)},
      time,
      cfg.planner,
      frozen: {...frozen, if (!turn) sw},
      notBefore: {..._notBefore, sw: time + _diff('react')},
    );
  }

  /// The wind may turn (or the frost may take) [sw] now and the player still has time for everything.
  bool canDisturb(String sw, {required bool turn}) =>
      mode == EndlessMode.play && (turn || !frozen.contains(sw)) && _planWith(sw, turn: turn) != null;

  /// Turns [sw] by itself (wind) or freezes it, only when that is fair. False when nothing happened.
  bool disturb(String sw, {required bool turn}) {
    if (!canDisturb(sw, turn: turn)) {
      return false;
    }
    _tapPlan = _planWith(sw, turn: turn)!;
    _notBefore[sw] = time + _diff('react');
    if (turn) {
      switches[sw] = 1 - (switches[sw] ?? 0);
      events.add(SwitchFlipped(sw));
    } else {
      frozen.add(sw);
    }
    return true;
  }

  /// A train that still has to pass [sw] is on the track.
  bool isAwaited(String sw) => trains.any(
    (t) => t.state == TrainState.run && !t.lost && (t.plan.visits[sw]?.dir != null) && t.plan.visits[sw]!.tIn > time,
  );

  void _setSwitch(String id, int dir) {
    if (switches[id] != dir) {
      tap(id);
    }
  }

  double _routeEnd(Train t) => t.routeCum.last + map.edges[t.route.last]!.len;

  TrackPoint? _posOnRoute(Train t, double s) {
    if (s < 0) {
      return null;
    }
    for (int i = 0; i < t.route.length; i++) {
      final TrackEdge e = map.edges[t.route[i]]!;
      if (s <= t.routeCum[i] + e.len) {
        return e.pointAt(s - t.routeCum[i]);
      }
    }
    return null;
  }

  /// Centre of every visible car, loco first.
  List<TrackPoint> carPositions(Train t) => [for (final (_, TrackPoint p) in carsOnTrack(t)) p];

  /// The cars that are on the track now, each with its place in the train: the first ones may already be inside the
  /// station.
  List<(int, TrackPoint)> carsOnTrack(Train t) {
    final List<(int, TrackPoint)> out = [];
    for (int i = 0; i < t.cars; i++) {
      final TrackPoint? p = _posOnRoute(t, t.head - cfg.car.length / 2 - i * cfg.car.spacing);
      if (p != null) {
        out.add((i, p));
      }
    }
    return out;
  }

  /// Advances the simulation in small fixed steps.
  void update(double dt) {
    const double step = 1 / 120;
    double left = dt;
    while (left > 1e-9) {
      final double h = math.min(step, left);
      _step(h);
      left -= h;
    }
  }

  void _step(double h) {
    if (mode == EndlessMode.over) {
      return;
    }
    if (mode == EndlessMode.drain && trains.isEmpty) {
      mode = EndlessMode.morph;
      morphT = 0;
      morphFrom = cfg.maps[mapId];
      morphTo = cfg.maps[_pendingMap];
      if (_pendingBanner != null) {
        events.add(EndlessBanner(_pendingBanner!));
      }
    }
    time += h;
    if (autopilot) {
      botStep();
    }
    _stepRush(h);

    if (mode == EndlessMode.morph) {
      morphT += h / cfg.morphTime;
      if (morphT >= 1) {
        _setMap(_pendingMap!);
        morphFrom = null;
        morphTo = null;
        mode = EndlessMode.play;
        _pickNext();
        _nextSpawnAt = time + 0.8;
      }
      return;
    }

    if (mode == EndlessMode.play && !holdSpawns && time >= _nextSpawnAt) {
      final double qb = cfg.trainTypes[next.type]!.quietBefore;
      final bool exclusiveOnTrack = trains.any((t) => cfg.trainTypes[t.type]!.exclusive && t.state == TrainState.run);
      if (exclusiveOnTrack) {
        // express on the track: nobody else leaves
      } else if (qb > 0 && time < (_lastT0 ?? double.negativeInfinity) + qb) {
        // quiet before the express
      } else if (_tryRelease()) {
        _released();
      } else if (time - _nextSpawnAt > cfg.planner.repickAfter) {
        _repick();
      }
    }

    for (final Train t in trains) {
      if (t.state != TrainState.run && t.state != TrainState.docking) {
        continue;
      }
      t.head = t.v * (time - t.t0);
      while (t.state == TrainState.run && t.head >= _routeEnd(t)) {
        final TrackEdge lastE = map.edges[t.route.last]!;
        final TrackNode node = map.nodes[lastE.to]!;
        if (node.type == NodeType.station) {
          _arrive(t, node);
          break;
        }
        final String ne = map.nextEdge(node.id, switches)!;
        if (node.type == NodeType.switchNode && !t.lost) {
          final int? need = t.plan.visits[node.id]?.dir;
          if (need != null && node.outs[need] != ne) {
            t.lost = true;
          }
        }
        t.routeCum.add(_routeEnd(t));
        t.route.add(ne);
      }
      if (t.state == TrainState.docking && t.head - t.len > _routeEnd(t)) {
        t.state = TrainState.done;
      }
    }
    trains.removeWhere((t) => t.state == TrainState.done || t.state == TrainState.dead);
    _checkCollisions();
    effects.removeWhere((e) => time - e.time >= 1.2);
  }

  void _arrive(Train t, TrackNode node) {
    if (t.colors.contains(node.color)) {
      t.state = TrainState.docking;
      streak++;
      final int mult = math.min(cfg.comboMax, 1 + (streak - 1) ~/ cfg.comboEvery);
      final int pts = cfg.trainTypes[t.type]!.points * mult;
      score += pts;
      delivered++;
      events.add(TrainDelivered(points: pts, multiplier: mult, station: node.color!, gold: t.gold));
      effects.add(
        ScoreEffect(
          kind: ScoreEffectKind.points,
          x: node.x,
          y: node.y - 40,
          time: time,
          points: pts,
          color: node.color,
        ),
      );
      _checkStage();
      _maybeStartRush();
    } else {
      t.state = TrainState.dead;
      effects.add(ScoreEffect(kind: ScoreEffectKind.poof, x: node.x, y: node.y - 20, time: time));
      _loseLife(
        EndlessLoss(reason: LifeReason.wrongStation, colorsOnTrain: t.colors, rainbow: t.rainbow, station: node.color),
      );
    }
  }

  // Should never happen (planner guarantee). Counted for tests, never costs a life.
  void _checkCollisions() {
    final double cd = cfg.car.collisionDist;
    final List<Train> live = trains.where((t) => t.state == TrainState.run || t.state == TrainState.docking).toList();
    final List<List<TrackPoint>> cars = [for (final Train t in live) carPositions(t)];
    for (int i = 0; i < live.length; i++) {
      for (int j = i + 1; j < live.length; j++) {
        for (final TrackPoint a in cars[i]) {
          for (final TrackPoint b in cars[j]) {
            if ((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y) < cd * cd) {
              collisions++;
            }
          }
        }
      }
    }
  }

  void _loseLife(EndlessLoss loss) {
    lives--;
    streak = 0;
    lastLoss = loss;
    events.add(EndlessLifeLost(loss.reason));
    if (lives <= 0) {
      mode = EndlessMode.over;
      events.add(const EndlessGameOver());
    }
  }

  void _checkStage() {
    final int nextIdx = stageIdx + 1;
    if (nextIdx >= cfg.stages.length || delivered < cfg.stages[nextIdx].at) {
      return;
    }
    stageIdx = nextIdx;
    final EndlessStage st = cfg.stages[nextIdx];
    if (st.map != mapId) {
      mode = EndlessMode.drain;
      _pendingMap = st.map;
      _pendingBanner = st.banner;
    } else {
      if (st.banner != null) {
        events.add(EndlessBanner(st.banner!));
      }
      if ((st.types[next.type] ?? 0) <= 0) {
        _pickNext();
      }
    }
  }

  /// A rewarded ad after the last life: the game goes on with 1 life. False when the game is not over.
  bool revive() {
    if (mode != EndlessMode.over) {
      return false;
    }
    lives = 1;
    mode = EndlessMode.play;
    _nextSpawnAt = math.max(_nextSpawnAt, time + 1);
    return true;
  }

  /// Perfect-player autopilot: runs the planner's tap schedule (tests and demo).
  void botStep() {
    for (final TapJob j in _tapPlan) {
      if (!j.done && time >= j.at) {
        if (frozen.contains(j.sw) && switches[j.sw] != j.dir) {
          tap(j.sw);
          j.at = time + cfg.planner.tapSpacing;
          continue;
        }
        j.done = true;
        _setSwitch(j.sw, j.dir);
      }
    }
  }

  /// Is the given tunnel blinking for a waiting express?
  bool expressWaiting(String tunnelId) => trains.any((t) => t.tunnel == tunnelId && t.t0 > time);

  /// Rush tunnels fade in and out; normal tunnels are always fully visible.
  double tunnelVisibility(String id) => map.nodes[id]?.rush == true ? (tunnelAlpha[id] ?? 0) : 1;

  /// Any position on the map, for drawing.
  Vec nodePos(String id) => Vec(map.nodes[id]!.x, map.nodes[id]!.y);
}
