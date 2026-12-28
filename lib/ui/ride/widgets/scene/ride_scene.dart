import 'dart:math' as math;
import 'dart:ui';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/score_effect.dart';
import '/app/railway/domain/logic/vec.dart';
import '/app/ride/domain/logic/ride_config.dart';
import '/app/ride/domain/logic/ride_game.dart';
import '/ui/ride/widgets/scene/particle.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/decor/holidays.dart';
import '/ui/shared/widgets/painting/side/decor/roof_cover.dart';
import '/ui/shared/widgets/painting/side/decor/station_decor.dart';
import '/ui/shared/widgets/painting/side/passenger/passenger_look.dart';
import '/ui/shared/widgets/painting/side/passenger/passenger_paint.dart';
import '/ui/shared/widgets/painting/side/loco_side_paint.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/track_art.dart';
import '/ui/shared/widgets/painting/side/world.dart';
import '/ui/shared/widgets/painting/side/world_art.dart';

/// A ring of light that runs over the land from a right station (world units).
class LightWave {
  LightWave(this.x, this.y);

  final double x;
  final double y;
  double age = 0;
}

/// How the ride looks right now: only looks, never rules. It follows the game frame by frame. Day and night take turns
/// by the time of the game alone (Nick, 26.12.): nothing the player does and no tunnel changes them. The game never
/// waits for anything here.
class RideScene {
  // Seconds of the game: every game starts with a whole day, then it slowly gets dark, a shorter night, and dawn.
  static const double _day = 70;
  static const double _dusk = 12;
  static const double _night = 40;

  /// The light of deep night; full day is 1.
  static const double _nightLight = 0.04;

  /// How light it is [t] seconds into a game.
  static double lightAt(double t) {
    final double at = t % (_day + _dusk + _night + _dusk);
    final double dark = at < _day + _dusk ? (at - _day) / _dusk : 1 - (at - _day - _dusk - _night) / _dusk;
    final double k = dark.clamp(0.0, 1.0);
    return 1 - (1 - _nightLight) * k * k * (3 - 2 * k);
  }

  RideGame? _game;
  final math.Random _rnd = math.Random();

  World world = World.spring;

  /// Santa hats and fairy lights; the date is read when a game starts.
  bool festive = false;

  /// Called when the train rides into a new world (inside a tunnel).
  void Function(World world)? onWorld;

  double time = 0;
  double light = 1;

  /// The camera follows a climbing train a little.
  double tilt = 0;
  double shake = 0;

  /// 0..1: inside a tunnel, slow motion, a rocket, the bright moment after a tunnel.
  double dark = 0;

  double slow = 0;
  double rocket = 0;

  /// 0..1: how much faster than before the rocket the train already is.
  double rush = 0;
  double _cruise = 0;
  double flash = 0;

  final List<Particle> particles = [];
  final List<LightWave> waves = [];
  List<TrackPoint> cars = const [];

  /// Junction index → how far its lever has swung (0..1 over its tracks).
  final Map<int, double> levers = {};

  /// Junction index → the game time of the last tap on its switch (the ring round the switch).
  final Map<int, double> tapped = {};
  final Map<int, int> _set = {};

  final Set<int> _lit = {};
  final Set<Gift> _taken = {};
  final Set<ScoreEffect> _seen = {};
  double? _hurtAt;
  int _multiplier = 1;
  (double, double)? _tunnel;
  bool _swapped = false;
  final List<void Function()> _toDraw = [];
  World? _ready;

  /// The tunnel the train is in.
  (double, double)? get tunnel => _tunnel;

  void _reset(RideGame game, ArtPalette c) {
    _game = game;
    festive = isHoliday(DateTime.now());
    light = 1;
    tilt = shake = dark = slow = rocket = rush = flash = 0;
    particles.clear();
    waves.clear();
    levers.clear();
    tapped.clear();
    _set.clear();
    _lit.clear();
    _taken.clear();
    _seen.clear();
    _toDraw.clear();
    _hurtAt = null;
    _multiplier = game.multiplier;
    _tunnel = null;
    _ready = null;
    if (world != World.spring) {
      final World old = world;
      world = World.spring;
      SpriteCache.shared.drop((key) => key is Record && _isOf(key, old));
    }
  }

  static bool _isOf(Record key, World world) => switch (key) {
    (final World w, _) => w == world,
    (final World w, _, _) => w == world,
    _ => false,
  };

  // The pictures of the next world, one per frame while the train rides, so nothing stutters in the tunnel.
  void _prepare(World next, RideConfig cfg, ArtPalette c, Locomotive loco) {
    _ready = next;
    final RoofCover? cover = RoofCover.of(next);
    _toDraw
      ..clear()
      ..addAll(WorldArt.all(c, next))
      ..addAll([
        for (final List<double> offsets in cfg.armOffsets.values)
          () => TrackArt.junction(c, next, offsets: offsets, length: cfg.armLength, shape: _game!.armShape),
        for (final TrainColor color in TrainColor.values) () => TrackArt.station(c, next, color, festive: festive),
        if (cover != null) ...[() => locoCover(c, loco, cover), () => carCover(c, cover)],
        if (next == World.winter) ...[
          () => TrackArt.signSnow(c),
          for (final TrainColor color in TrainColor.values) () => snowman(c, color),
        ],
        // one picture per call: every kind of clothes, and the same with a Santa hat on holidays
        for (final TrainColor color in TrainColor.values)
          for (int n = 0; n < PassengerLook.kinds(next) * (festive ? 2 : 1); n++)
            () => dressedPassenger(c, color, PassengerLook(next, n, festive: festive)),
      ]);
  }

  void update(
    double dt,
    RideGame game, {
    required ArtPalette colors,
    required Locomotive loco,
    required Map<int, double> served,
    required double? hurtAt,
  }) {
    if (!identical(game, _game)) {
      _reset(game, colors);
    }
    time += dt;
    cars = game.carPositions();
    if (_toDraw.isNotEmpty) {
      _toDraw.removeLast()();
    }
    double towards(double from, double to, double rate) => from + (to - from) * math.min(1, dt * rate);
    _follow(game, colors, served, hurtAt);
    light = lightAt(game.time);
    slow = towards(slow, game.slow ? 1 : 0, 5);
    rocket = towards(rocket, game.rocket ? 1 : 0, 3);
    if (!game.rocket) {
      _cruise = game.speed;
    }
    // the wind comes only once the train really is faster (Nick, 26.12.)
    rush = towards(rush, game.rocket ? ((game.speed - _cruise - 45) / 60).clamp(0.0, 1.0) : 0, 4);
    shake = math.max(0, shake - dt * 2.4);
    flash = math.max(0, flash - dt);
    tilt = towards(tilt, (game.cfg.trackY - cars.first.y) * 0.2, 4);
    _tunnels(dt, game, colors, loco);
    for (final Junction j in game.junctions) {
      final double to = j.arms > 1 ? j.current / (j.arms - 1) : 0.5;
      levers[j.index] = towards(levers[j.index] ?? to, to, 18);
      final int? was = _set[j.index];
      if (was != null && was != j.lever && j.locked == null) {
        tapped[j.index] = game.time;
      }
      _set[j.index] = j.lever;
    }
    levers.removeWhere((i, _) => i < game.passed - 4);
    tapped.removeWhere((i, _) => i < game.passed - 4);
    _set.removeWhere((i, _) => i < game.passed - 4);
    for (final LightWave w in waves) {
      w.age += dt * 1.15;
    }
    waves.removeWhere((w) => w.age >= 1);
    if (game.slow) {
      dt *= 0.5;
    }
    particles.removeWhere((p) => !p.move(dt));
    if (!game.over) {
      _trail(dt, game, colors, loco);
    }
  }

  void _tunnels(double dt, RideGame game, ArtPalette c, Locomotive loco) {
    final (double, double)? now = game.tunnelAt(game.headX);
    if (_ready != world.next && game.junctions.any((j) => j.tunnel != null && j.tunnel!.$1 > game.headX)) {
      _prepare(world.next, game.cfg, c, loco);
    }
    if (now != null && _tunnel == null) {
      _tunnel = now;
      _swapped = false;
    }
    // As it always was (Nick, 26.12.): in a tunnel the whole screen is dark and only the headlight shows the line.
    // It gets dark and light again over a fifth of a second at any speed (at least 50 units), and it is light again
    // a little after the exit.
    dark = 0;
    for (final Junction j in game.junctions) {
      final (double, double)? t = j.tunnel;
      if (t != null && game.headX > t.$1 - 10 && game.headX < t.$2 + 40) {
        final double fade = math.max(50, game.speed * 0.2);
        dark = math.min(1, math.min((game.headX - t.$1 + 10) / fade, (t.$2 + 40 - game.headX) / fade));
      }
    }
    if (now != null && !_swapped && dark >= 1) {
      // nobody sees the change: it is dark
      _swapped = true;
      final World old = world;
      world = world.next;
      SpriteCache.shared.drop((key) => key is Record && _isOf(key, old));
      onWorld?.call(world);
    }
    if (now == null && _tunnel != null) {
      _tunnel = null;
    }
  }

  // What happened since the last frame.
  void _follow(RideGame game, ArtPalette c, Map<int, double> served, double? hurtAt) {
    for (final Junction j in game.junctions) {
      if (served.containsKey(j.index) && _lit.add(j.index)) {
        _rightStation(game, j, c);
      }
      final Gift? g = j.gift;
      if (g != null && g.taken && _taken.add(g) && !g.bait) {
        _burst(
          cars.first.x + 10,
          cars.first.y - 20,
          [c.scene.warm, c.white, c.scene.gold],
          30,
          150,
          forward: game.speed * 0.7,
          add: true,
        );
      }
    }
    if (hurtAt != _hurtAt) {
      _hurtAt = hurtAt;
      if (hurtAt != null) {
        shake = 1;
      }
    }
    for (final ScoreEffect e in game.effects) {
      if (!_seen.add(e)) {
        continue;
      }
      if (e.kind == ScoreEffectKind.shieldSaved) {
        shake = 0.5;
      } else if (e.kind == ScoreEffectKind.poof) {
        _burst(e.x, e.y - 12, [c.scene.hurt, c.white], 30, 190);
      }
    }
    _seen.retainAll(game.effects);
    if (game.multiplier > _multiplier) {
      for (int i = 0; i < 3 + game.multiplier; i++) {
        firework(
          game.headX + 60 + _rnd.nextDouble() * 380,
          30 + _rnd.nextDouble() * 70,
          c.glow(TrainColor.values[i % TrainColor.values.length]),
          delay: i * 0.17,
        );
      }
    }
    _multiplier = game.multiplier;
  }

  // A ring of light runs over the land, passengers jump.
  void _rightStation(RideGame game, Junction j, ArtPalette c) {
    final int arm = j.cargo ?? j.current;
    final double x = j.split + j.length / 2;
    final double y = game.armY(j, arm, x);
    waves.add(LightWave(x, y));
    _board(game, j, arm);
    if (j.pulledAt != null) {
      for (int a = 0; a < j.arms; a++) {
        if (a != arm) {
          _board(game, j, a, delay: 0.35);
        }
      }
    }
    final int k = 1 + arm % math.max(1, cars.length - 1);
    final TrackPoint car = cars[math.min(k, cars.length - 1)];
    for (int i = 0; i < 2; i++) {
      particles.add(
        Particle(
          ParticleKind.leaving,
          x: car.x - 20 - i * 11,
          y: car.y - 16,
          vx: -26.0 - i * 8,
          vy: -95.0 - i * 12,
          gravity: 300,
          life: 0.95,
          passenger: j.stations[arm],
          look: lookOf(j, arm, i),
        ),
      );
    }
    _burst(
      car.x,
      car.y - 18,
      [c.glow(j.stations[arm]), c.white, c.scene.gold],
      26,
      150,
      forward: game.speed * 0.6,
      up: 50,
    );
  }

  /// What passenger [i] of a station wears and carries; the same on the platform and on the way into the car.
  PassengerLook lookOf(Junction j, int arm, int i) => PassengerLook(world, j.index + arm * 2 + i, festive: festive);

  /// Where passenger [i] stands on a platform, from its middle. The first three stand right of the house; a crowd stands
  /// on both sides of it (Nick, 28.12.), with a second row looking over the first. A higher number is further back.
  static Offset spot(int i) => _spots[i % _spots.length];
  static const List<Offset> _spots = [
    Offset(33, 0),
    Offset(45, 0),
    Offset(57, 0),
    Offset(-57, 0),
    Offset(-45, 0),
    Offset(-33, 0),
    Offset(39, -9),
    Offset(51, -9),
    Offset(-51, -9),
    Offset(-39, -9),
  ];

  void _board(RideGame game, Junction j, int arm, {double delay = 0}) {
    final double x = j.split + j.length / 2;
    // a crowd boards in the same time as three people: at high speed the train is soon far away
    final double pace = math.min(1, 3 / j.waiting[arm]);
    for (int i = 0; i < j.waiting[arm]; i++) {
      particles.add(
        Particle(
          ParticleKind.boarding,
          x: x + spot(i).dx,
          y: game.armY(j, arm, x) - 3 + spot(i).dy,
          life: 0.55 + i * pace * 0.07 + delay,
          wait: i * pace * 0.05 + delay * 0.4,
          passenger: j.stations[arm],
          look: lookOf(j, arm, i),
          car: 1 + i % math.max(1, cars.length - 1),
        ),
      );
    }
  }

  void _burst(
    double x,
    double y,
    List<Color> colors,
    int count,
    double speed, {
    double forward = 0,
    double up = 0,
    bool add = false,
  }) {
    for (int i = 0; i < count; i++) {
      final double a = _rnd.nextDouble() * math.pi * 2;
      final double v = speed * (0.3 + _rnd.nextDouble() * 0.7);
      _spark(
        Particle(
          ParticleKind.spark,
          x: x,
          y: y,
          vx: math.cos(a) * v + forward,
          vy: math.sin(a) * v - up,
          gravity: 160,
          life: 0.8 * (0.6 + _rnd.nextDouble() * 0.6),
          size: 2.6 * (0.5 + _rnd.nextDouble()),
          color: colors[i % colors.length],
          add: add,
        ),
      );
    }
  }

  void _spark(Particle p) {
    if (particles.length < 260) {
      particles.add(p);
    }
  }

  void firework(double x, double y, Color color, {double delay = 0}) {
    for (int i = 0; i < 22; i++) {
      final double a = i / 22 * math.pi * 2;
      final double v = 62.0 + i % 2 * 26;
      _spark(
        Particle(
          ParticleKind.firework,
          x: x,
          y: y,
          vx: math.cos(a) * v + (_game?.speed ?? 0) * 0.65,
          vy: math.sin(a) * v,
          gravity: 30,
          wait: delay,
          life: delay + 1.1 + _rnd.nextDouble() * 0.4,
          size: 7,
          color: color,
        ),
      );
    }
  }

  // Smoke from the chimney.
  void _trail(double dt, RideGame game, ArtPalette c, Locomotive loco) {
    final TrackPoint head = cars.first;
    final double cos = math.cos(head.angle);
    final double sin = math.sin(head.angle);
    if (loco.smokes && _rnd.nextDouble() < dt * 12) {
      final Offset chimney = onTrainLoco(locoChimney(loco));
      _spark(
        Particle(
          ParticleKind.smoke,
          x: head.x + chimney.dx * cos - chimney.dy * sin,
          y: head.y + chimney.dy * cos + chimney.dx * sin,
          vx: game.speed * 0.55,
          vy: -34 - _rnd.nextDouble() * 18,
          life: 0.9 + _rnd.nextDouble() * 0.3,
          size: 3.5,
        ),
      );
    }
  }
}
