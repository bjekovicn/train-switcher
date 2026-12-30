import 'dart:math' as math;

import '/app/railway/domain/entities/game_banner.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/score_effect.dart';
import '/app/railway/domain/logic/vec.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/events/ride_event.dart';
import '/app/ride/domain/logic/ride_bonus.dart';
import '/app/ride/domain/logic/ride_config.dart';
import '/app/ride/domain/logic/ride_summary.dart';

/// A gift on one track of a junction. A bait gift stands on a wrong track and looks the same.
class Gift {
  Gift({required this.arm, required this.kind, required this.bait, required this.x});

  final int arm;
  final GiftKind kind;

  /// An extra car gift: the colour kept free for it (no later junction uses it as a board colour).
  TrainColor? reserved;

  /// On a wrong track. A bait gift turns into a real one while an extra car makes its track right.
  bool bait;
  late final bool baitAtStart = bait;

  /// World x where the train picks it up.
  final double x;
  bool taken = false;
  double? takenT;
}

/// A junction: the line splits into 2–4 tracks (top to bottom), each passes one station,
/// then they join again. Part of the running simulation.
class Junction {
  Junction({
    required this.index,
    required this.split,
    required this.length,
    required this.offsets,
    required this.stations,
    required this.needs,
    required this.board,
    required this.lever,
    required this.react,
    required this.rush,
    required this.builtSpeed,
    required this.signLead,
  }) : needs0 = List.unmodifiable(needs);

  final int index;

  /// World x of the split; the tracks join again at [join].
  final double split;
  final double length;
  final List<double> offsets;

  /// Station colour on each track, top to bottom.
  final List<TrainColor> stations;

  /// Tracks whose station colour is on the train: usually one, sometimes two (then one has a gift or
  /// roadworks). An extra car can add more before the junction is reached.
  List<int> needs;

  /// The right tracks it was built with.
  final List<int> needs0;

  /// The first right track it was built with.
  int get need => needs0.first;

  /// Colour of the passengers who board when [need] is served.
  final TrainColor board;
  final double react;
  final bool rush;

  /// Track speed (px/s) this junction was built for; the train never goes faster while it is ahead.
  final double builtSpeed;

  /// The sign stands this far before the split (further at high speed, so it is seen in time).
  final double signLead;

  /// After a rocket: the lever was put on a right track and roadworks never close that track.
  bool keepLever = false;

  int lever;
  int? locked;

  /// Colours on board when the train reaches this junction (known once the one before is passed).
  List<TrainColor>? before;

  // roadworks: decided on generation, shown late
  bool roadworks = false;
  double _closedPick = 0;
  double? revealX;
  bool revealed = false;
  double? revealT;
  int? closed;
  bool hit = false;

  bool served = false;
  double? signT;

  Gift? gift;

  /// People waiting on each platform.
  List<int> waiting = const [];

  /// The track whose platform is packed with people (null: none). It can be a wrong track.
  int? crowd;

  /// A dark stretch of line before the split: world x where it starts and ends.
  (double, double)? tunnel;
  double? tunnelIn;

  /// Passed during a rocket: every track is right.
  bool rocket = false;

  /// The split was passed during a magnet: the right station pulls in everyone waiting at this junction, even
  /// when the magnet ends before the station.
  bool magnet = false;

  /// Game time when a magnet pulled the passengers of the other platforms (looks only).
  double? pulledAt;

  /// The track whose passengers get off at the station (null: none).
  int? cargo;

  /// Tutorial step of this junction (1..3, 0 = none): two plain tracks, nothing else.
  int tut = 0;

  double get join => split + length;
  int get arms => stations.length;
  int get current => locked ?? lever;
}

/// Ride mode simulation: your train drives on its own and you pick the track at every junction.
/// Pure logic, no drawing. Guarantees (tested): the sign never lies and never changes, the right
/// tracks are exactly those whose colour is on board, nothing costs a life in a rocket, the player always has enough time, and a perfect player never loses a life.
class RideGame {
  RideGame({
    this.cfg = const RideConfig(),
    int? seed,
    this.autopilot = false,
    int startStage = 0,
    bool tutorial = false,
    List<RideBonus> bonus = const [],
    int startKmh = 0,
  }) : _bonus = List.of(bonus),
       _rng = math.Random(seed ?? DateTime.now().microsecondsSinceEpoch) {
    this.tutorial = tutorial && !autopilot;
    first = cfg.stages[startStage.clamp(0, cfg.stages.length - 1)].at;
    passed = first;
    stageIdx = cfg.stageIndex(first);
    // a fast locomotive starts as if the player had tapped the speedometer a few times (never in the tutorial)
    if (startKmh > 0 && !this.tutorial) {
      boost = startKmh.toDouble().clamp(cfg.speed.base, cfg.tapMax);
    }
    speed = speedFor(first);
    lives = cfg.lives;
    final List<TrainColor> pal = List.of(cfg.stageAt(first).palette);
    for (int i = 0; i < cfg.cars; i++) {
      cars.add(pal.removeAt(_rng.nextInt(pal.length)));
    }
    _gen(first, List.of(cars));
    _gen(first + 1, null);
    _windowStart[first] = 0;
  }

  final RideConfig cfg;
  final bool autopilot;
  final math.Random _rng;

  late final int first;
  double time = 0;
  double headX = 0;
  late double speed;
  late int lives;
  int score = 0;
  int streak = 0;
  int delivered = 0;
  late int passed;
  late int stageIdx;
  bool over = false;
  RideLoss? lastLoss;
  final List<TrainColor> cars = [];
  final List<Junction> junctions = [];
  final List<RideEvent> events = [];

  /// First game ever: the first [tutorialJunctions] junctions are guided (2 plain tracks, no life lost). The first 3
  /// teach the lever; after them every other junction carries one gift on the right track, in the order of
  /// [tutorialGifts], so every gift can be taken and seen working at once. Between two gifts comes one plain junction,
  /// so the player has time to read what the gift does.
  /// At the first two everything holds while the sign is on screen and the lever points to a wrong
  /// track ([holding]). The UI turns it off when the player skips it.
  late bool tutorial;
  static const int tutorialLeverJunctions = 3;
  static const int tutorialJunctions = tutorialLeverJunctions + 5 * 2 - 1;
  // The rocket is last: while it runs every track is right, so a player would no longer steer to the gifts after it.
  static const List<GiftKind> tutorialGifts = [
    GiftKind.shield,
    GiftKind.slow,
    GiftKind.magnet,
    GiftKind.car,
    GiftKind.rocket,
  ];
  Junction? holding;

  /// The gift of tutorial junction [tut] (1..[tutorialJunctions]), null on a lever or a pause junction.
  static GiftKind? tutorialGiftAt(int tut) {
    final int k = tut - tutorialLeverJunctions - 1;
    return k < 0 || k.isOdd || k ~/ 2 >= tutorialGifts.length ? null : tutorialGifts[k ~/ 2];
  }

  /// Per game, for the end screen and the statistics.
  int bestStreak = 0;
  int giftsTaken = 0;
  int baitsAvoided = 0;
  int tunnelsPassed = 0;
  int passengers = 0;

  /// Gifts taken this game by kind, and the most passengers a magnet pulled in at once.
  final Map<GiftKind, int> giftKinds = {};
  int maxMagnet = 0;

  /// Bonus effects still to start (1.5 s into the game), and whether the one continue was used.
  final List<RideBonus> _bonus;
  bool revived = false;

  /// Distance on the speedometer this game (km/h × time).
  double km = 0;
  final List<ScoreEffect> effects = [];
  final Map<int, double> _windowStart = {};

  /// While a rocket runs: when it may end (it ends at the next split after this time) and when it started.
  double? rocketUntil;
  double rocketFrom = 0;

  /// km/h floor raised by taps on the speedometer, and the top speed of this game.
  late double boost = cfg.speed.base;
  int maxKmh = 0;

  /// The extra car while it rides along.
  ExtraCar? extra;

  /// Shield, slow motion and magnet: when each ends (null when off) and when it started.
  double? shieldUntil;
  double shieldFrom = 0;
  double? slowUntil;
  double slowFrom = 0;
  double? magnetUntil;
  double magnetFrom = 0;

  /// Test counters.
  int unfair = 0;
  int wrongSigns = 0;
  int builtOnScreen = 0;
  int livesLostInRocket = 0;
  int tunnels = 0;
  int signBeforeTunnel = 0;
  int rockets = 0;

  /// Rocket gifts taken while a rocket already ran (must stay 0: never a rocket into a rocket).
  int rocketsInRocket = 0;
  int shieldSaves = 0;
  int extraCars = 0;
  int extraDelivered = 0;
  int magnetPulls = 0;
  double minSpare = double.infinity;
  final List<RideLifeReason> lifeReasons = [];

  double get visibleAhead => cfg.screenWidth - cfg.trainX;
  bool get rocket => rocketUntil != null;
  bool get shield => shieldUntil != null;
  bool get slow => slowUntil != null;
  bool get magnet => magnetUntil != null;

  /// Speedometer km/h at junction [j] with a given [floor] raised by taps.
  double kmhFor(int j, double floor) => cfg.speed.after(floor, j);
  double _px(double kmh) => cfg.scale.px(kmh);
  double speedFor(int j) => _px(kmhFor(j, boost));

  /// Built for the speed now plus headroom, and never below what taps can reach (a tap adds speed at once).
  double _buildSpeed(int j) =>
      _px(math.min(cfg.speed.limit, math.max(kmhFor(j, boost) + cfg.speedHeadroom, kmhFor(j, cfg.tapMax))));

  /// What the speedometer shows: the real speed (a rocket tops out at the max). Slower than the line speed (slow
  /// motion) it falls in proportion, so it never drops to 0.
  int get kmh {
    final double line = speedFor(passed);
    if (speed < line) {
      return (kmhFor(passed, boost) * speed / line).round();
    }
    return cfg.scale.kmh(speed).clamp(0.0, cfg.speed.limit).round();
  }

  bool get canBoost => !over && boost < cfg.tapMax && kmhFor(passed, boost) < cfg.speed.limit;

  /// A tap on the speedometer.
  bool boostTap() {
    if (!canBoost) {
      return false;
    }
    boost = math.min(cfg.tapMax, math.max(cfg.speed.base, boost) + cfg.tapStep);
    // +10 km/h at once (Nick, 29.11.); slow motion and a rocket keep their own speed
    if (!rocket && !slow) {
      speed = math.max(speed, math.min(speedFor(passed), active?.builtSpeed ?? double.infinity));
    }
    events.add(const SpeedBoosted());
    return true;
  }

  /// Where the train meets the barrier of a closed track.
  double barrierX(Junction j) => j.split + cfg.barrierAt;

  /// The tunnel at world x, if any.
  (double, double)? tunnelAt(double x) {
    for (final Junction j in junctions) {
      final (double, double)? t = j.tunnel;
      if (t != null && x >= t.$1 && x < t.$2) {
        return t;
      }
    }
    return null;
  }

  double get rocketLeft => rocketUntil == null ? 0 : math.max(0, rocketUntil! - time);
  double get shieldLeft => shieldUntil == null ? 0 : math.max(0, shieldUntil! - time);
  double get slowLeft => slowUntil == null ? 0 : math.max(0, slowUntil! - time);
  double get magnetLeft => magnetUntil == null ? 0 : math.max(0, magnetUntil! - time);
  int get multiplier => multiplierFor(streak);

  /// Combo multiplier the next station pays after [streak] right stations in a row.
  int multiplierFor(int streak) => math.min(cfg.comboMax, 1 + streak ~/ cfg.comboEvery);

  /// The tutorial still guards this game (mistakes cost nothing).
  bool get _tutorialSafe => tutorial && passed <= first + tutorialJunctions;

  Junction? junction(int i) {
    for (final Junction j in junctions) {
      if (j.index == i) {
        return j;
      }
    }
    return null;
  }

  T _pick<T>(List<T> list) => list[_rng.nextInt(list.length)];

  int _pickArms(Map<int, double> w) {
    double r = _rng.nextDouble() * w.values.fold<double>(0, (a, b) => a + b);
    for (final MapEntry<int, double> e in w.entries) {
      r -= e.value;
      if (r <= 0) {
        return e.key;
      }
    }
    return w.keys.last;
  }

  /// Time a player needs at a junction with [arms] tracks: read the sign, then tap up to arms - 1 times.
  double needTime(double react, int arms) => react + (arms - 2) * cfg.tapSpacing;

  // Junction i is built while the outcome of junction i-1 is still open. The needed colour is one
  // that is on board whatever happens at i-1; every other colour is one that cannot be on board
  // either way. So the sign is never wrong and never changes.
  Junction _gen(int i, List<TrainColor>? before) {
    final Junction? prev = junction(i - 1);
    final ResolvedRideStage stg = cfg.stageAt(i);
    final List<TrainColor> pal = stg.palette;
    final List<TrainColor> surely;
    final List<TrainColor> maybe;
    if (before != null) {
      surely = List.of(before);
      maybe = List.of(before);
    } else {
      surely = prev!.before!.where((c) => !prev.needs.any((a) => prev.stations[a] == c)).toList();
      maybe = [...prev.before!, prev.board];
    }
    // an extra car on its way out: its colour is never needed again, and never a wrong station
    final ExtraCar? ex = extra;
    if (ex != null && ex.leaving) {
      surely.remove(ex.color);
      maybe.add(ex.color);
    }
    final bool giftsOn = i >= cfg.giftsFrom;
    final int tut = tutorial && i < first + tutorialJunctions ? i - first + 1 : 0;
    final bool hasTunnel =
        tut == 0 && i >= cfg.tunnelsFrom && i > first + 1 && (i - cfg.tunnelsFrom) % cfg.tunnelEvery == 0;
    // roadworks only where two tracks are right: one of them, or a wrong one, closes
    final bool works =
        tut == 0 && !hasTunnel && stg.roadworks && surely.length >= 2 && _rng.nextDouble() < cfg.roadworksChance;
    final bool twoRight = tut == 0 && !works && giftsOn && surely.length >= 2 && _rng.nextDouble() < cfg.doubleChance;
    final List<TrainColor> needCols = [];
    while (needCols.length < (twoRight || works ? 2 : 1)) {
      needCols.add(surely.removeAt(_rng.nextInt(surely.length)));
    }
    // tutorial: one colour no tutorial junction uses, so the extra car of the gift lesson can always join
    final TrainColor? lesson = tut > 0 ? _lessonColour(pal) : null;
    final List<TrainColor> others = pal.where((c) => !maybe.contains(c) && c != lesson).toList();
    // The first junction of a level that brings more tracks always shows the most it allows.
    final bool intro = cfg.stages.any((s) => s.at == i && s.arms != null);
    // right after a tunnel: only 2 tracks
    final int want = hasTunnel || tut > 0 ? 2 : (intro ? stg.arms.keys.reduce(math.max) : _pickArms(stg.arms));
    final int arms = math.max(needCols.length, math.min(want, others.length + needCols.length));
    final List<TrainColor> stations = [];
    while (stations.length < arms - needCols.length) {
      stations.add(others.removeAt(_rng.nextInt(others.length)));
    }
    for (final TrainColor c in needCols) {
      stations.insert(_rng.nextInt(stations.length + 1), c);
    }
    final List<int> needs = [
      for (int a = 0; a < arms; a++)
        if (needCols.contains(stations[a])) a,
    ];
    final Set<TrainColor> held = _heldColours;
    final List<TrainColor> boardOff = pal.where((c) => !maybe.contains(c) && c != lesson).toList();
    final List<TrainColor> boardFrom = boardOff.where((c) => !held.contains(c)).toList();
    final TrainColor board = _pick(boardFrom.isEmpty ? boardOff : boardFrom);

    final double v = _buildSpeed(i);
    final double react = cfg.react.at(i);
    final double gapT = cfg.gapTime.at(i) * (cfg.inRush(i) ? cfg.rushGapMul : 1);
    final double prevJoin = prev?.join ?? 0;
    final List<int> waiting = [for (int a = 0; a < arms; a++) 1 + _rng.nextInt(cfg.maxWaiting)];
    // at high speed the sign stands further back, so it comes on screen early enough for the full react time
    final double signLead = math.max(cfg.signLead, v * (needTime(react, arms) + cfg.tapLead + 0.1) - 30 - visibleAhead);
    double gap = [
      signLead + cfg.minGap,
      v * gapT,
      v * (needTime(react, arms) + cfg.tapLead + 0.05) - cfg.armLength,
    ].reduce(math.max);
    final double tunnelReact = needTime(react * cfg.tunnelReactMul, arms);
    // tunnel exit to split: the shorter time, and the sign always stands after the exit
    final double exitBefore = math.max(
      signLead + cfg.tunnelSignGap,
      v * (tunnelReact + cfg.tapLead + cfg.tunnelExitLead),
    );
    // the sign must be off screen (it counts as seen at visibleAhead + 30) when the head goes in, and the tunnel is
    // always a long dark stretch, also at high speed (there the first rule alone left a stub that only flashed)
    final double tunnelLength = math.max(visibleAhead + 30 + 40 - (exitBefore - signLead), v * cfg.tunnelMinTime);
    if (hasTunnel) {
      gap = math.max(gap, 30 + tunnelLength + exitBefore);
    }
    // the first split: further away when a game starts fast, so its sign is built off screen and gives the full time
    final double split = i == first
        ? [
            cfg.firstSplitAt,
            signLead + 40 + visibleAhead + 30,
            v * (needTime(react, arms) + cfg.tapLead + 0.15),
          ].reduce(math.max)
        : prevJoin + gap;
    final Junction j =
        Junction(
            index: i,
            split: split,
            length: cfg.armLength,
            offsets: cfg.armOffsets[arms]!,
            stations: stations,
            needs: needs,
            board: board,
            // tutorial: the lever starts on the wrong track, so the player has to move it
            lever: tut > 0 ? (needs.first == 0 ? 1 : 0) : _rng.nextInt(arms),
            react: hasTunnel ? tunnelReact : needTime(react, arms),
            rush: cfg.inRush(i),
            builtSpeed: v,
            signLead: signLead,
          )
          ..tut = tut
          ..before = before == null ? null : List.of(before)
          ..waiting = waiting
          ..tunnel = hasTunnel ? (split - exitBefore - tunnelLength, split - exitBefore) : null;
    if (hasTunnel) {
      tunnels++;
    }
    final GiftKind? lessonGift = tutorialGiftAt(tut);
    if (lessonGift != null) {
      j.gift = _tutorialGift(j, needs.first, lessonGift);
    } else if (twoRight) {
      j.gift = _makeGift(j, needs[_rng.nextInt(needs.length)], bait: false);
    } else if (tut == 0 && !works && giftsOn && arms > 1 && _rng.nextDouble() < cfg.baitChance) {
      final List<int> wrongArms = [
        for (int a = 0; a < arms; a++)
          if (a != j.need) a,
      ];
      j.gift = _makeGift(j, wrongArms[_rng.nextInt(wrongArms.length)], bait: true);
    }
    if (tut == 0) {
      _placeCrowd(j);
    }
    if (works) {
      j.roadworks = true;
      j._closedPick = _rng.nextDouble();
      final double rt = math.max(cfg.revealBefore, j.react + cfg.tapLead + cfg.minRevealLead);
      j.revealX = split - v * rt;
    }
    if (split - signLead - 40 - headX < visibleAhead) {
      builtOnScreen++;
    }
    junctions.add(j);
    return j;
  }

  // Now and then one platform is packed, only where there is more to choose from: on a right track without the gift, or
  // on a wrong one as bait.
  void _placeCrowd(Junction j) {
    if ((j.arms < 3 && j.needs0.length < 2) || _rng.nextDouble() >= cfg.crowdChance) {
      return;
    }
    final List<int> free = [
      for (int a = 0; a < j.arms; a++)
        if (a != j.gift?.arm) a,
    ];
    final List<int> right = free.where(j.needs0.contains).toList();
    final List<int> wrong = free.where((a) => !j.needs0.contains(a)).toList();
    final bool bait = wrong.isNotEmpty && _rng.nextDouble() < cfg.crowdBaitShare;
    final int arm = _pick(bait ? wrong : right);
    j.crowd = arm;
    j.waiting[arm] = cfg.crowd;
  }

  Gift _makeGift(Junction j, int arm, {required bool bait}) {
    final List<TrainColor> free = _carColours(j);
    final GiftKind kind = _giftKind(j, free.isNotEmpty);
    final Gift g = Gift(arm: arm, kind: kind, bait: bait, x: j.split + j.length * cfg.giftAt);
    if (kind == GiftKind.car) {
      g.reserved = _pick(free);
    }
    return g;
  }

  TrainColor? _lesson;

  TrainColor _lessonColour(List<TrainColor> pal) {
    final TrainColor c = _lesson ?? _pick(pal.where((c) => !cars.contains(c)).toList());
    _lesson = c;
    return c;
  }

  // A tutorial gift: the kind is fixed (slow motion too, although the train is still slow), always on the right track.
  Gift _tutorialGift(Junction j, int arm, GiftKind kind) {
    final Gift g = Gift(arm: arm, kind: kind, bait: false, x: j.split + j.length * cfg.giftAt);
    if (kind == GiftKind.car) {
      g.reserved = _lesson;
    }
    return g;
  }

  // Colours an extra car can have at the moment the train picks the gift of junction [j] up, whatever is built until
  // then: not on the train, not a board colour of any junction not served yet, not a station of [j] (its track is
  // locked by then). Empty when no extra car can be promised: one is riding or waits on
  // an earlier junction, or a start bonus car is coming.
  List<TrainColor> _carColours(Junction j) {
    if (extra != null || _bonus.any((b) => b.kind == GiftKind.car)) {
      return const [];
    }
    final Set<TrainColor> bad = {...cars, j.board, ...j.stations};
    for (final Junction k in junctions) {
      final Gift? g = k.gift;
      if (g != null && g.kind == GiftKind.car && !g.taken && headX <= k.join) {
        return const [];
      }
      // earlier junctions are served by the time the gift is reached: their stations no longer matter, but their
      // board colours become cars
      if (!k.served) {
        bad.add(k.board);
      }
    }
    return cfg.stageAt(j.index).palette.where((c) => !bad.contains(c)).toList();
  }

  // The colours kept for extra car gifts that wait on the track: later junctions never use them as a board colour.
  Set<TrainColor> get _heldColours => {
    for (final Junction k in junctions)
      if (k.gift case final Gift g when g.kind == GiftKind.car && !g.taken && g.reserved != null && headX <= k.join)
        g.reserved!,
  };

  // A gift that would do nothing is never chosen: no slow motion while the train is slower than
  // [RideConfig.slowMinKmh], no extra car when none can be promised, no life when the lives are full and no rocket
  // while a rocket runs or another one waits ahead.
  GiftKind _giftKind(Junction j, bool carFits) {
    // lives only go up through life gifts, so a life gift is worth it while the lives and the life gifts still
    // waiting on the track (a bait one turns real under a rocket or an extra car) do not fill them
    final int waitingLives = junctions.where((k) {
      final Gift? g = k.gift;
      return g != null && g.kind == GiftKind.life && !g.taken && headX <= k.join;
    }).length;
    final bool lifeFits = lives + waitingLives < cfg.lives;
    // never a rocket into a rocket (Nick, 9.12.): none while one runs or while one still waits on the track ahead
    final bool rocketFits =
        !rocket &&
        !junctions.any((k) {
          final Gift? g = k.gift;
          return g != null && g.kind == GiftKind.rocket && !g.taken && headX <= k.join;
        });
    final Map<GiftKind, double> kinds = {
      for (final MapEntry<GiftKind, double> e in cfg.giftKinds.entries)
        if (!(e.key == GiftKind.car && !carFits) &&
            !(e.key == GiftKind.life && !lifeFits) &&
            !(e.key == GiftKind.rocket && !rocketFits) &&
            !(e.key == GiftKind.slow && kmhFor(j.index, boost) < cfg.slowMinKmh))
          e.key: e.value,
    };
    double r = _rng.nextDouble() * kinds.values.fold(0.0, (a, b) => a + b);
    for (final MapEntry<GiftKind, double> e in kinds.entries) {
      if (r < e.value) {
        return e.key;
      }
      r -= e.value;
    }
    return kinds.keys.last;
  }

  /// The next junction the lever works on.
  Junction? get active {
    for (final Junction j in junctions) {
      if (j.locked == null) {
        return j;
      }
    }
    return null;
  }

  /// Moves the lever to [arm], or to the next track down (wrapping to the top) when null.
  void tap([int? arm]) {
    if (over) {
      return;
    }
    final Junction? j = active;
    if (j == null) {
      return;
    }
    final int to = arm == null ? (j.lever + 1) % j.arms : arm.clamp(0, j.arms - 1);
    if (to == j.lever) {
      return;
    }
    j.lever = to;
    events.add(LeverMoved(j.index));
  }

  /// Height of one row on a junction sign (smaller rows when there are more tracks), and the sign's box: its left edge
  /// in the world, its top and its size.
  // Smaller than before (Nick, 26.12., twice: from 62 wide to 50 and then to 40). The sign is drawn 50 wide and
  // scaled by [signScale].
  static const double signScale = 0.8;
  static const double signWidth = 50 * signScale;

  /// Between the edge of the sign and its first and last row.
  static const double signPadding = 5 * signScale;

  /// How far round the sign a tap still counts: more than before, because the sign is small.
  static const double _signReach = 14;

  double signRowHeight(int arms) => (arms > 2 ? 18 : 22) * signScale;
  ({double x, double y, double height}) signBox(Junction j) {
    final double height = signPadding * 2 + signRowHeight(j.arms) * j.arms;
    return (x: j.split - j.signLead - signWidth / 2, y: cfg.trackY - 42 - height, height: height);
  }

  /// The track of the next junction under a tap at screen position ([sx], [sy]): a row of its sign or
  /// one of its tracks. Null anywhere else; then a tap moves the lever to the next track.
  int? armAt(double sx, double sy) {
    final Junction? j = active;
    if (j == null) {
      return null;
    }
    final double x = sx + headX - cfg.trainX;
    final double rowH = signRowHeight(j.arms);
    final ({double x, double y, double height}) box = signBox(j);
    if (x >= box.x - _signReach &&
        x <= box.x + signWidth + _signReach &&
        sy >= box.y - _signReach &&
        sy <= box.y + box.height + _signReach) {
      return ((sy - box.y - signPadding) / rowH).floor().clamp(0, j.arms - 1);
    }
    if (x < j.split + 30 || x > j.join) {
      return null;
    }
    final double px = x.clamp(j.split + cfg.curve, j.join - cfg.curve);
    int? best;
    double bd = 46;
    for (int a = 0; a < j.arms; a++) {
      // the station and the train stand above the rail: so does the finger
      final double d = (sy + 12 - armY(j, a, px)).abs();
      if (d < bd) {
        bd = d;
        best = a;
      }
    }
    return best;
  }

  /// The best track from what the player can see right now.
  int bestArm(Junction j) {
    if (rocket) {
      // every track is right: take the gift if there is one
      return j.gift?.arm ?? j.lever;
    }
    if (j.gift != null && !j.gift!.bait) {
      return j.gift!.arm;
    }
    // among the right tracks still open, the one with more people waiting
    final List<int> open = [
      for (final int a in j.needs)
        if (!(j.revealed && a == j.closed)) a,
    ];
    int best = open.first;
    for (final int a in open) {
      if (j.waiting[a] > j.waiting[best] || (j.waiting[a] == j.waiting[best] && a == j.lever)) {
        best = a;
      }
    }
    return best;
  }

  /// Perfect-player autopilot (tests and demo).
  void botStep() {
    final Junction? j = active;
    if (j == null || j.signT == null) {
      return;
    }
    final double since = time - [_windowStart[j.index] ?? 0, j.signT!, j.revealT ?? 0].reduce(math.max);
    if (since < cfg.botDelay) {
      return;
    }
    final int b = bestArm(j);
    if (j.lever != b) {
      tap(b);
    }
  }

  double armY(Junction j, int arm, double x) => cfg.trackY + j.offsets[arm] * armShape(x - j.split);

  static double _smooth(double v) {
    final double c = v.clamp(0.0, 1.0);
    return c * c * (3 - 2 * c);
  }

  /// 0..1: how far a track is from the main line at distance t after the split.
  double armShape(double t) {
    if (t <= 0 || t >= cfg.armLength) {
      return 0;
    }
    if (t < cfg.curve) {
      return _smooth(t / cfg.curve);
    }
    if (t > cfg.armLength - cfg.curve) {
      return _smooth((cfg.armLength - t) / cfg.curve);
    }
    return 1;
  }

  double pathY(double x) {
    for (final Junction j in junctions) {
      if (x > j.split && x < j.join) {
        return armY(j, j.current, x);
      }
    }
    return cfg.trackY;
  }

  /// Centre of the locomotive and every car.
  List<TrackPoint> carPositions() => [
    for (int k = 0; k <= cars.length; k++)
      () {
        final double x = headX - k * cfg.carSpacing;
        return TrackPoint(x, pathY(x), math.atan2(pathY(x + 3) - pathY(x - 3), 6));
      }(),
  ];

  /// This game so far, for the statistics, the achievements and the daily missions.
  RideSummary get summary => RideSummary(
    score: score,
    stations: delivered,
    passengers: passengers,
    bestStreak: bestStreak,
    maxKmh: maxKmh,
    junction: passed,
    junctionsPassed: passed - first,
    tunnels: tunnelsPassed,
    gifts: giftsTaken,
    giftKinds: Map.unmodifiable(giftKinds),
    baitsAvoided: baitsAvoided,
    km: km,
    seconds: time,
    shieldSaves: shieldSaves,
    maxMagnet: maxMagnet,
  );

  /// After the last life: go on with 1 life, a fresh streak and a short shield. Only once per game.
  bool revive() {
    if (!over || revived) {
      return false;
    }
    revived = true;
    over = false;
    lives = 1;
    streak = 0;
    shieldFrom = time;
    shieldUntil = time + 3;
    events.add(const RideRevived());
    return true;
  }

  /// Whether a stash item would do something now: no shield or magnet while one runs; an extra car only when no
  /// car rides or waits on the track and a colour is free. Never in the tutorial or after the last life.
  bool canUseStash(GiftKind kind) {
    if (over || tutorial) {
      return false;
    }
    return switch (kind) {
      GiftKind.shield => !shield,
      GiftKind.magnet => !magnet,
      GiftKind.life => lives < cfg.lives,
      GiftKind.car =>
        extra == null &&
            !junctions.any((k) => k.gift?.kind == GiftKind.car && !k.gift!.taken && headX <= k.join) &&
            _freeCarColors().isNotEmpty,
      _ => false,
    };
  }

  /// Turns a stash item on now (the same effect its gift gives); false when it would do nothing.
  bool useStash(GiftKind kind) {
    if (!canUseStash(kind)) {
      return false;
    }
    _applyBonus(RideBonus(kind));
    return true;
  }

  // A start bonus: the same effect the gift gives, [RideBonus.times] as long.
  void _applyBonus(RideBonus b) {
    final double t = b.times.toDouble();
    // slow motion at the start (below the minimum speed) would do nothing: a saved one becomes a shield
    final GiftKind kind = b.kind == GiftKind.slow && kmhFor(passed, boost) < cfg.slowMinKmh ? GiftKind.shield : b.kind;
    switch (kind) {
      case GiftKind.rocket:
        rocketFrom = time;
        rocketUntil = time + cfg.rocketDuration * t;
        events.add(const RideBanner(GameBanner.rocket));
      case GiftKind.shield:
        shieldFrom = time;
        shieldUntil = time + cfg.shieldDuration * t;
        events.add(const RideBanner(GameBanner.shield));
      case GiftKind.slow:
        slowFrom = time;
        slowUntil = time + cfg.slowDuration * t;
        events.add(const RideBanner(GameBanner.slowMotion));
      case GiftKind.magnet:
        magnetFrom = time;
        magnetUntil = time + cfg.magnetDuration * t;
        events.add(const RideBanner(GameBanner.magnet));
      case GiftKind.car:
        final Gift g = Gift(arm: 0, kind: GiftKind.car, bait: false, x: headX + 40);
        _addExtraCar(g, cfg.trackY - 60);
        final ExtraCar? ex = extra;
        if (ex != null && t > 1) {
          extra = ExtraCar(color: ex.color, from: ex.from, until: time + cfg.carDuration * t);
        }
      case GiftKind.life:
        if (lives >= cfg.lives) {
          return;
        }
        lives++;
        effects.add(ScoreEffect(kind: ScoreEffectKind.extraLife, x: headX, y: cfg.trackY - 40, time: time));
    }
    events.add(GiftTaken(kind));
  }

  void _loseLife(RideLifeReason reason, TrainColor? station, double x, double y) {
    if (_tutorialSafe) {
      // tutorial: the mistake is shown, but costs nothing
      events.add(const TutorialMiss());
      effects.add(ScoreEffect(kind: ScoreEffectKind.miss, x: x, y: y, time: time, color: station));
      return;
    }
    if (rocket) {
      livesLostInRocket++;
    }
    if (shield) {
      // the shield takes the mistake: no life lost, the streak goes on
      shieldSaves++;
      events.add(const ShieldSaved());
      effects.add(ScoreEffect(kind: ScoreEffectKind.shieldSaved, x: x, y: y, time: time));
      return;
    }
    if (multiplier > 1) {
      events.add(ComboLost(multiplier));
    }
    lives--;
    streak = 0;
    lastLoss = RideLoss(reason, station);
    lifeReasons.add(reason);
    events.add(RideLifeLost(reason));
    effects.add(
      ScoreEffect(
        kind: reason == RideLifeReason.wrongStation ? ScoreEffectKind.miss : ScoreEffectKind.poof,
        x: x,
        y: y,
        time: time,
        color: station,
      ),
    );
    if (lives <= 0) {
      over = true;
      events.add(const RideGameOver());
    }
  }

  void update(double dt) {
    if (over) {
      return;
    }
    if (tutorial) {
      // tutorial steps 1 and 2: everything waits while the sign is well on screen and the lever is wrong
      final Junction? a = active;
      holding =
          a != null &&
              a.tut > 0 &&
              a.tut <= 2 &&
              a.signT != null &&
              headX >= a.split - a.signLead - visibleAhead + 170 &&
              a.lever != a.need
          ? a
          : null;
      if (holding != null) {
        return;
      }
    }
    time += dt;
    if (_bonus.isNotEmpty && time >= 1.5) {
      _bonus.forEach(_applyBonus);
      _bonus.clear();
    }
    // never faster than the junction ahead was built for
    final double base = math.min(speedFor(passed), active?.builtSpeed ?? double.infinity);
    maxKmh = math.max(maxKmh, math.min(kmh, kmhFor(passed, boost).round()));
    if (shield && time >= shieldUntil!) {
      shieldUntil = null;
    }
    final ExtraCar? ex = extra;
    if (ex != null && ex.delivering == null) {
      if (!ex.leaving && time >= ex.until) {
        ex.leaving = true;
      }
      // time is up: it uncouples once no station still to come shows its colour
      if (ex.leaving && !junctions.any((k) => !k.served && k.stations.contains(ex.color))) {
        _dropExtraCar();
      }
    }
    if (rocket) {
      final double up = _smooth((time - rocketFrom) / cfg.rocketRamp);
      final double down = _smooth(rocketLeft / cfg.rocketBrake);
      final double top = _px(math.max(cfg.rocketMinKmh, cfg.scale.kmh(base) + cfg.rocketAddKmh));
      final double goal = math.min(base + (top - base) * up * (0.12 + 0.88 * down), cfg.rocketMaxSpeed);
      speed += (goal - speed) * math.min(1, dt * 8);
    } else {
      if (slow && time >= slowUntil!) {
        slowUntil = null;
      }
      final double target = slow ? base * cfg.slowSpeedMul : base;
      if (speed > target) {
        // brake softly
        speed = math.max(target, speed - base * 2 * dt);
      } else {
        speed = math.min(target, speed + (target - speed) * math.min(1, dt * 1.5) + 0.0001);
      }
    }
    headX += speed * dt;
    km += kmh * dt / 3600;
    if (autopilot) {
      botStep();
    }

    for (final Junction j in List.of(junctions)) {
      // in a tunnel no sign is seen; outside, a sign shows once it is on screen
      final double ahead = j.split - j.signLead - 30 - headX;
      if (j.signT == null && tunnelAt(headX) == null && ahead <= visibleAhead) {
        j.signT = time;
        // what this sign shows, for one-time tips (the UI decides what is new to the player)
        final Gift? g = j.gift;
        final Set<RideSight> seen = {
          if (g != null) g.bait ? RideSight.bait : RideSight.gift,
          if (j.arms == 3) RideSight.threeTracks,
          if (j.arms >= 4) RideSight.fourTracks,
        };
        if (seen.isNotEmpty) {
          events.add(SignSeen(seen));
        }
      }
      // check: the sign must not have been on screen before the train goes into the tunnel
      if (j.tunnel != null && j.tunnelIn == null && headX >= j.tunnel!.$1) {
        j.tunnelIn = time;
        tunnelsPassed++;
        events.add(const SignSeen({RideSight.tunnel}));
        if (j.signT != null) {
          signBeforeTunnel++;
        }
      }
      // roadworks appear, often on the track the lever points to right now
      if (j.roadworks && !j.revealed && headX >= j.revealX!) {
        if ((j._closedPick < cfg.closeSetArmChance && !j.keepLever) || j.arms < 2) {
          j.closed = j.lever;
        } else {
          final List<int> other = [
            for (int a = 0; a < j.arms; a++)
              if (a != j.lever) a,
          ];
          j.closed = other[(j._closedPick * 1000).floor() % other.length];
        }
        j.revealed = true;
        j.revealT = time;
        events.add(RoadworksAppeared(j.index));
      }
      if (j.locked == null && headX >= j.split) {
        _passSplit(j);
      }
      final Gift? g = j.gift;
      if (g != null && !g.taken && j.locked == g.arm && headX >= g.x) {
        _takeGift(j, g);
      }
      if (j.locked != null && j.locked == j.closed && !j.hit && headX >= barrierX(j)) {
        j.hit = true;
        final double bx = barrierX(j);
        if (j.rocket) {
          // a rocket smashes through
          effects.add(ScoreEffect(kind: ScoreEffectKind.poof, x: bx, y: armY(j, j.locked!, bx), time: time));
        } else {
          j.served = true;
          _loseLife(RideLifeReason.closedTrack, null, bx, armY(j, j.locked!, bx));
        }
      }
      final double sx = j.split + j.length * cfg.stationAt;
      if (j.locked != null && !j.served && headX >= sx) {
        _serve(j, sx);
      }
    }
    junctions.removeWhere((j) => j.join < headX - 1200);
    effects.removeWhere((e) => time - e.time >= 1.4);
  }

  void _takeGift(Junction j, Gift g) {
    g.taken = true;
    g.takenT = time;
    final double y = armY(j, g.arm, g.x) - 34;
    if (g.bait && !j.rocket) {
      events.add(const TrapSprung());
      effects.add(ScoreEffect(kind: ScoreEffectKind.trap, x: g.x, y: y, time: time));
      return;
    }
    events.add(GiftTaken(g.kind));
    giftsTaken++;
    giftKinds[g.kind] = (giftKinds[g.kind] ?? 0) + 1;
    if (g.kind == GiftKind.life) {
      if (lives < cfg.lives) {
        lives++;
        effects.add(ScoreEffect(kind: ScoreEffectKind.extraLife, x: g.x, y: y, time: time));
      } else {
        score += cfg.fullLifePoints;
        effects.add(ScoreEffect(kind: ScoreEffectKind.points, x: g.x, y: y, time: time, points: cfg.fullLifePoints));
      }
    } else if (g.kind == GiftKind.rocket) {
      rockets++;
      if (rocket) {
        rocketsInRocket++;
      } else {
        rocketFrom = time;
      }
      rocketUntil = math.max(rocketUntil ?? 0, time + cfg.rocketDuration);
      events.add(const RideBanner(GameBanner.rocket));
    } else if (g.kind == GiftKind.shield) {
      if (!shield) {
        shieldFrom = time;
      }
      shieldUntil = math.max(shieldUntil ?? 0, time + cfg.shieldDuration);
      events.add(const RideBanner(GameBanner.shield));
    } else if (g.kind == GiftKind.slow) {
      if (!slow) {
        slowFrom = time;
      }
      slowUntil = math.max(slowUntil ?? 0, time + cfg.slowDuration);
      events.add(const RideBanner(GameBanner.slowMotion));
    } else if (g.kind == GiftKind.magnet) {
      if (!magnet) {
        magnetFrom = time;
      }
      magnetUntil = math.max(magnetUntil ?? 0, time + cfg.magnetDuration);
      events.add(const RideBanner(GameBanner.magnet));
    } else {
      _addExtraCar(g, y);
    }
  }

  // Extra car joins: a colour the train lacks that no junction already entered and no boarding colour
  // uses. Every station ahead in that colour becomes a right track.
  List<TrainColor> _freeCarColors() {
    final Set<TrainColor> bad = {...cars};
    for (final Junction k in junctions) {
      if (k.served) {
        continue;
      }
      bad.add(k.board);
      if (k.locked != null) {
        bad.addAll(k.stations);
      }
    }
    return cfg.stageAt(passed).palette.where((c) => !bad.contains(c)).toList();
  }

  void _addExtraCar(Gift g, double y) {
    final List<TrainColor> ok = _freeCarColors();
    if (extra != null || ok.isEmpty) {
      score += cfg.fullLifePoints;
      effects.add(ScoreEffect(kind: ScoreEffectKind.points, x: g.x, y: y, time: time, points: cfg.fullLifePoints));
      return;
    }
    // prefer a colour a station ahead shows, so the extra car helps right away
    final List<TrainColor> ahead = ok
        .where((c) => junctions.any((k) => k.locked == null && k.stations.contains(c)))
        .toList();
    final TrainColor? kept = g.reserved;
    final TrainColor color = kept != null && ok.contains(kept) ? kept : _pick(ahead.isNotEmpty ? ahead : ok);
    cars.add(color);
    extra = ExtraCar(color: color, from: time, until: time + cfg.carDuration);
    for (final Junction k in junctions) {
      if (k.locked == null) {
        k.before?.add(color);
        _setNeeds(k);
      }
    }
    extraCars++;
    effects.add(ScoreEffect(kind: ScoreEffectKind.extraCar, x: g.x, y: y, time: time, color: color));
  }

  // Right tracks of a junction not reached yet: its own colour(s), plus the extra car's.
  void _setNeeds(Junction k) {
    final ExtraCar? ex = extra;
    final TrainColor? add = ex != null && ex.delivering == null ? ex.color : null;
    k.needs = [
      for (int a = 0; a < k.arms; a++)
        if (k.needs0.contains(a) || k.stations[a] == add) a,
    ];
    // a gift on a track that became right is no bait any more (and turns back when the car is gone)
    final Gift? g = k.gift;
    if (g != null) {
      g.bait = g.baitAtStart && !k.needs.contains(g.arm);
    }
  }

  // The extra car uncouples: it stays on the line and the train drives on.
  void _dropExtraCar() {
    final ExtraCar ex = extra!;
    final List<TrackPoint> pos = carPositions();
    final int k = cars.lastIndexOf(ex.color);
    final TrackPoint at = pos[k >= 0 ? k + 1 : pos.length - 1];
    if (k >= 0) {
      cars.removeAt(k);
    }
    extra = null;
    for (final Junction j in junctions) {
      if (j.locked == null) {
        j.before?.remove(ex.color);
        _setNeeds(j);
      }
    }
    effects.add(
      ScoreEffect(kind: ScoreEffectKind.carLeft, x: at.x, y: at.y, time: time, color: ex.color, angle: at.angle),
    );
    events.add(const ExtraCarLeft());
  }

  void _passSplit(Junction j) {
    j.locked = j.lever;
    j.rocket = rocket;
    j.magnet = magnet;
    // the magnet also ends right after a split, so it covers whole junctions
    if (magnet && time >= magnetUntil!) {
      magnetUntil = null;
    }
    // the rocket ends right after a split, so the next junction gets its full time at normal speed
    if (rocket && time >= rocketUntil!) {
      rocketUntil = null;
      speed = math.min(speedFor(j.index + 1), junction(j.index + 1)?.builtSpeed ?? double.infinity);
      events.add(const RocketEnded());
      // recovery (Nick, 29.11.): the next junctions start with the lever on a right track, and their
      // roadworks never close the track the lever is on
      for (final Junction k in junctions) {
        if (k.locked != null || k.index > j.index + 2) {
          continue;
        }
        final List<int> ok = [
          for (final int a in k.needs)
            if (!(k.revealed && a == k.closed)) a,
        ];
        if (ok.isNotEmpty && !ok.contains(k.lever)) {
          k.lever = ok.first;
        }
        k.keepLever = true;
      }
    }
    // fairness: time from "lever works here, sign visible, barrier shown" to the deadline
    if (!j.rocket) {
      final double avail = [_windowStart[j.index] ?? 0, j.signT ?? double.infinity, j.revealT ?? 0].reduce(math.max);
      final double spare = (time - cfg.tapLead) - avail - j.react;
      minSpare = math.min(minSpare, spare);
      if (spare < -0.02) {
        unfair++;
      }
    }
    _windowStart[j.index + 1] = time;
    final Junction? nx = junction(j.index + 1);
    // in a rocket every track is right: the passengers of the first right track get off
    j.cargo = j.needs.contains(j.locked) && j.closed != j.locked ? j.locked : (j.rocket ? j.need : null);
    final ExtraCar? ex = extra;
    if (ex != null && ex.delivering == null && j.cargo != null && j.stations[j.cargo!] == ex.color) {
      // the extra car's passengers get off here, then it uncouples (its seat is not refilled)
      ex.delivering = j.index;
      nx?.before = [...j.before!]..remove(ex.color);
      for (final Junction k in junctions) {
        if (k.locked == null) {
          if (k != nx) {
            k.before?.remove(ex.color);
          }
          _setNeeds(k);
        }
      }
    } else if (nx != null) {
      nx.before = j.cargo != null
          ? [for (final TrainColor c in j.before!) c == j.stations[j.cargo!] ? j.board : c]
          : List.of(j.before!);
    }
    passed = j.index + 1;
    _gen(j.index + 2, null);
    final int si = cfg.stageIndex(passed);
    if (si != stageIdx) {
      stageIdx = si;
      final RideStage s = cfg.stages[si];
      if (s.banner != null) {
        events.add(RideBanner(s.banner!));
      }
    }
  }

  void _serve(Junction j, double sx) {
    j.served = true;
    final Gift? left = j.gift;
    if (left != null && left.bait && !left.taken) {
      baitsAvoided++;
    }
    final TrainColor col = j.stations[j.locked!];
    final double y = armY(j, j.locked!, sx) + (j.offsets[j.locked!] <= 0 ? -66 : -24);
    // sanity: the needed colour is on board, the other ones are not
    for (int a = 0; a < j.arms; a++) {
      if (j.needs.contains(a) != cars.contains(j.stations[a])) {
        wrongSigns++;
      }
    }
    if (j.cargo != null) {
      final TrainColor out = j.stations[j.cargo!];
      final int k = cars.indexOf(out);
      final bool extraOut = extra?.delivering == j.index;
      if (!extraOut) {
        cars[k] = j.board;
      }
      streak++;
      delivered++;
      bestStreak = math.max(bestStreak, streak);
      // the multiplier just went up (every comboEvery stations, up to comboMax)
      if (multiplierFor(streak) > multiplierFor(streak - 1)) {
        events.add(ComboUp(multiplierFor(streak)));
      }
      final int m = math.min(cfg.comboMax, 1 + (streak - 1) ~/ cfg.comboEvery);
      int people = j.waiting[j.cargo!];
      if (j.magnet || magnet) {
        // magnet: the passengers of every other platform come too, also in a rocket and when it was turned on
        // only after the split
        for (int a = 0; a < j.arms; a++) {
          if (a != j.cargo) {
            people += j.waiting[a];
          }
        }
        j.pulledAt = time;
        magnetPulls++;
        maxMagnet = math.max(maxMagnet, people);
        events.add(MagnetPulled(j.index));
      }
      passengers += people;
      final int pts = cfg.points * people * m;
      score += pts;
      events.add(PassengersDelivered(junction: j.index, car: k, multiplier: m));
      effects.add(ScoreEffect(kind: ScoreEffectKind.points, x: sx, y: y, time: time, points: pts, color: out));
      if (extraOut) {
        extraDelivered++;
        _dropExtraCar();
      }
    } else {
      _loseLife(RideLifeReason.wrongStation, col, sx, y);
    }
  }
}

/// The extra car from a gift, while it rides along.
class ExtraCar {
  ExtraCar({required this.color, required this.from, required this.until});

  final TrainColor color;
  final double from;
  final double until;

  /// Time is up: it uncouples as soon as no station still to come shows its colour.
  bool leaving = false;

  /// Index of the junction where its passengers get off; then it uncouples there.
  int? delivering;
}
