import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/railway/domain/logic/score_effect.dart';
import '/app/ride/domain/logic/ride_game.dart';
import '/core/theme/app_colors.dart';
import '/ui/ride/widgets/scene/junction_paint.dart';
import '/ui/ride/widgets/scene/particle.dart';
import '/ui/ride/widgets/scene/ride_scene.dart';
import '/ui/ride/widgets/scene/ride_train_paint.dart';
import '/ui/ride/widgets/scene/river_paint.dart';
import '/ui/ride/widgets/scene/tunnel_paint.dart';
import '/ui/shared/extensions/train_color_values.dart';
import '/ui/shared/widgets/painting/effect_paint.dart';
import '/ui/shared/widgets/painting/scene/air_paint.dart';
import '/ui/shared/widgets/painting/scene/ground_paint.dart';
import '/ui/shared/widgets/painting/scene/light_paint.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/scene/sky_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/track_art.dart';

/// Texts that float up in the ride scene.
typedef RideWords = ({String extraCar, String extraLife, String trap, String shield});

/// Draws the ride from the side. Back to front: sky, hills, ground and tracks; the dark with every light in it; then
/// what must be read at any speed (stations, signs, gifts, the train) at full brightness; then the air.
class RidePainter extends CustomPainter {
  RidePainter({
    required this.game,
    required this.scene,
    required this.colors,
    required this.loco,
    required this.view,
    required this.top,
    required this.scoreStyle,
    required this.words,
    required ValueListenable<int> repaint,
  }) : super(repaint: repaint);

  final RideGame game;
  final RideScene scene;
  final ArtPalette colors;
  final Locomotive loco;

  /// What of the stage's surroundings is on the screen (stage units).
  final Rect view;

  /// How far the scene stands below the top of the stage.
  final double top;
  final TextStyle scoreStyle;
  final RideWords words;

  AppColors get _app => colors.app;

  @override
  void paint(Canvas canvas, Size size) {
    if (scene.cars.isEmpty) {
      canvas.drawRect(view, Paint()..color = _app.background);
      return;
    }
    final double t = scene.time;
    final double lift = scene.tilt;
    final SceneFrame f = SceneFrame(
      colors: colors,
      view: view,
      camera: game.headX - game.cfg.trainX,
      lift: lift,
      tilt: lift,
      world: scene.world,
      light: scene.shownLight.clamp(0.0, 1.0),
      time: t,
    );
    final double slowLeft = (game.slowLeft / game.cfg.slowDuration).clamp(0.0, 1.0);
    void onGround(void Function() draw) {
      canvas
        ..save()
        ..translate(0, lift);
      draw();
      canvas.restore();
    }

    canvas
      ..save()
      ..translate(0, top);
    if (scene.shake > 0) {
      canvas.translate(math.sin(t * 71) * 5 * scene.shake, math.sin(t * 97) * 4 * scene.shake);
    }
    paintSky(canvas, f);
    paintSkyClock(canvas, f, Offset(view.left + view.width * 0.52, f.horizon * 0.62), scene.slow, slowLeft);
    paintHills(canvas, f);
    onGround(() {
      paintGround(canvas, f, clear: _isBuilt);
      _tracks(canvas, f);
    });
    final List<Offset> lamps = JunctionPaint.caveLamps(f, game);
    paintDarkness(canvas, f, _spots(f, lamps));
    paintWindows(canvas, f, scene.goal, clear: (x) => _isJunction(x + f.camera));
    onGround(() {
      for (final Offset l in lamps) {
        paintGlow(canvas, colors, l.dx, l.dy, 18, colors.scene.lamp, 0.8, add: true);
        canvas.disc(l.dx, l.dy, 1.9, colors.scene.lampLight);
      }
      JunctionPaint(canvas, f, game, scene).paint();
      paintTunnels(canvas, f, game, scene, slowLeft: slowLeft);
      RideTrainPaint(canvas, f, game, scene, loco).paint();
      _waves(canvas, f);
      _particles(canvas, f);
      _effects(canvas, f);
    });
    if (scene.dark < 0.5) {
      paintWeather(canvas, f, t);
    }
    final double wind = ((game.speed - 330) / 300).clamp(0.0, 1.0) * 0.5 * (1 - scene.rocket) + scene.rush * 0.9;
    paintSpeedLines(canvas, f, wind, golden: scene.rush > 0.05);
    _mood(canvas);
    canvas.restore();
  }

  bool _isJunction(double x) => game.junctions.any((j) => x > j.split + 40 && x < j.join - 40);

  // Where no tree grows: under the tracks of a junction, on a tunnel's mountain, by a river.
  bool _isBuilt(double x) => game.junctions.any((j) {
    final (double, double)? t = j.tunnel;
    final double? river = j.river;
    return (x > j.split - 26 && x < j.join + 26) ||
        (t != null && x > t.$1 - 90 && x < t.$2 + 90) ||
        (river != null && (x - river).abs() < 74);
  });

  void _tracks(Canvas canvas, SceneFrame f) {
    double from = f.from - 10;
    for (final Junction j in game.junctions) {
      if (j.join < f.from - 20) {
        continue;
      }
      if (j.split > f.to + 20) {
        break;
      }
      final Sprite sprite = JunctionPaint.sprite(f, game, j);
      final Offset at = Offset(f.x(j.split) - TrackArt.marginX, SceneFrame.rail - TrackArt.marginTop);
      if (j.drawbridge && f.sees(f.x(game.barrierX(j)), 120)) {
        _crossing(canvas, f, j, () => sprite.paint(canvas, at.dx, at.dy, colors: colors));
      } else {
        sprite.paint(canvas, at.dx, at.dy, colors: colors);
      }
      from = j.join - 1;
    }
    // a river under the plain line: the stream behind it, the water in front, and a bridge
    final RiverPaint river = RiverPaint(canvas, f, game.cfg.riverWidth);
    for (final Junction j in game.junctions) {
      final double? at = j.river;
      if (at != null && f.sees(f.x(at), 90)) {
        river.far(f.x(at));
      }
    }
    TrackArt.straight(canvas, colors, f.x(from), f.x(f.to + 10), SceneFrame.rail);
    for (final Junction j in game.junctions) {
      final double? at = j.river;
      if (at != null && f.sees(f.x(at), 90)) {
        final double x = f.x(at);
        river.near(x);
        _bridge(canvas, x);
        river.boat(river.middle(x, RiverPaint.shore + 58), RiverPaint.shore + 58);
      }
    }
  }

  // A river crosses a junction with a drawbridge: the stream behind the line shows through an opening in the wall of
  // the highest track, the water in front lies over the cave, and every track below the ground crosses it on a
  // bridge. The closed track has an opening instead (its leaves are drawn with the junction).
  void _crossing(Canvas canvas, SceneFrame f, Junction j, void Function() paintJunction) {
    final RiverPaint river = RiverPaint(canvas, f, game.cfg.riverWidth);
    final double at = game.barrierX(j);
    final double x = f.x(at);
    // once the train has run into it (a shield), the bridge is down again
    final int? open = j.revealed && !j.hit ? j.closed : null;
    double Function(double) rail(int arm) =>
        (sx) => game.armY(j, arm, sx + f.camera);
    river.far(x);
    final Path holes = Path();
    Path? opening;
    final int top = j.offsets.indexOf(j.offsets.reduce(math.min));
    if (j.offsets[top] < -20) {
      final double g = river.gap(RiverPaint.shore) - 5;
      opening = river.wallOpening(x, rail(top)(x - g) + 12, rail(top)(x + g) + 12);
      holes.addPath(opening, Offset.zero);
    }
    final List<int> below = [
      for (int a = 0; a < j.arms; a++)
        if (game.armY(j, a, at) > SceneFrame.rail + 4) a,
    ];
    if (open != null && !below.contains(open)) {
      // the opened track is part of the junction's picture: cut it out
      final double g = river.gap(RiverPaint.shore);
      holes.addPolygon([
        for (double sx = x - g; sx <= x + g; sx += 4) Offset(sx, rail(open)(sx) - 5),
        for (double sx = x + g; sx >= x - g; sx -= 4) Offset(sx, rail(open)(sx) + 14),
      ], true);
    }
    canvas
      ..save()
      ..clipPath(Path.combine(PathOperation.difference, Path()..addRect(f.view.inflate(400)), holes));
    paintJunction();
    canvas.restore();
    if (opening != null) {
      river.wallEdges(opening);
    }
    river.near(x);
    for (final int a in below) {
      final double y = game.armY(j, a, at);
      final (double from, double to) = river.ends(x, y);
      if (a == open) {
        final double m = river.middle(x, y);
        river
          ..span(from, m - river.gap(y), rail(a))
          ..span(m + river.gap(y), to, rail(a));
      } else {
        river.span(from, to, rail(a));
      }
    }
  }

  void _bridge(Canvas canvas, double x) {
    final Path truss = Path()
      ..moveTo(x - 36, 230)
      ..lineTo(x + 36, 230)
      ..moveTo(x - 24, 210)
      ..lineTo(x + 24, 210);
    for (double i = -36; i < 36; i += 24) {
      truss
        ..moveTo(x + i, 230)
        ..lineTo(x + i + 12, 210)
        ..lineTo(x + i + 24, 230);
    }
    canvas
      ..drawPath(truss, pen(colors.ink, 5))
      ..drawPath(truss, pen(colors.scene.bridge, 2.6));
  }

  Iterable<LightSpot> _spots(SceneFrame f, List<Offset> lamps) sync* {
    yield* trainSpots(f, [for (final car in scene.cars) Offset(f.x(car.x), car.y)], scene.cars.first.angle);
    for (final Offset l in lamps) {
      yield (x: l.dx, y: l.dy + 8, radius: 46, color: colors.scene.lamp, alpha: 0.8);
    }
    for (final Junction j in game.junctions) {
      if (j.split > f.to + 60 || j.join < f.from) {
        continue;
      }
      for (int a = 0; a < j.arms; a++) {
        yield (
          x: f.x(j.split + j.length / 2),
          y: SceneFrame.rail + j.offsets[a] - 20,
          radius: 105,
          color: colors.glow(j.stations[a]),
          alpha: 0.25 + f.lamps * 0.6,
        );
      }
      yield (x: f.x(j.split - j.signLead), y: 150, radius: 70, color: colors.scene.moonlight, alpha: f.lamps * 0.6);
    }
    for (final LightWave w in scene.waves) {
      yield (
        x: f.x(w.x),
        y: w.y - 20,
        radius: 60 + w.age * 620,
        color: colors.scene.warm,
        alpha: (1.2 - w.age).clamp(0.0, 1.0) * 0.95,
      );
    }
    if (scene.rocket > 0.02) {
      yield (
        x: f.x(scene.cars.first.x) - 40,
        y: scene.cars.first.y - 10,
        radius: 220,
        color: colors.scene.lamp,
        alpha: scene.rocket * 0.8,
      );
    }
  }

  void _waves(Canvas canvas, SceneFrame f) {
    for (final LightWave w in scene.waves) {
      final double a = (1 - w.age).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(f.x(w.x), w.y - 14),
        w.age * 640,
        pen(colors.scene.warm.withValues(alpha: a * 0.26), 12 * a + 2)..blendMode = BlendMode.plus,
      );
    }
  }

  void _particles(Canvas canvas, SceneFrame f) {
    for (final Particle p in scene.particles) {
      final double x = f.x(p.x);
      final double u = p.done;
      final Color color = p.color ?? colors.white;
      switch (p.kind) {
        case ParticleKind.boarding:
          final car = scene.cars[math.min(p.car, scene.cars.length - 1)];
          final double q = ((p.age - p.wait) / (p.life - p.wait)).clamp(0.0, 1.0);
          canvas
            ..save()
            ..translate(x + (f.x(car.x) - x) * q * q, p.y + (car.y - 14 - p.y) * q - math.sin(q * math.pi) * 40)
            ..rotate(q * math.pi * 2);
          paintPassenger(canvas, colors, p.passenger!, scale: 1.25 - q * 0.5);
          canvas.restore();
        case ParticleKind.leaving:
          canvas
            ..save()
            ..translate(x, p.y);
          paintPassenger(canvas, colors, p.passenger!, scale: 1.25 * math.min(1, (1 - u) * 4), hop: 1);
          canvas.restore();
        case ParticleKind.smoke:
          canvas.disc(
            x,
            p.y,
            p.size + u * 13,
            scene.dark > 0
                ? colors.scene.smokeNight.withValues(alpha: (1 - u) * 0.5)
                : Color.lerp(
                    colors.scene.smoke,
                    colors.white,
                    0.35 + f.light * 0.65,
                  )!.withValues(alpha: (1 - u) * 0.75),
          );
        case ParticleKind.firework:
          if (p.age < p.wait) {
            continue;
          }
          final double v = ((p.age - p.wait) / (p.life - p.wait)).clamp(0.0, 1.0);
          paintGlow(canvas, colors, x, p.y, p.size * (1 - v * 0.6), color, 1 - v, add: true);
          paintGlow(canvas, colors, x, p.y, p.size * 0.4, colors.white, 1 - v, add: true);
        case ParticleKind.spark:
          canvas.drawCircle(
            Offset(x, p.y),
            p.size * (1 - u * 0.6),
            Paint()
              ..color = color.withValues(alpha: math.min(1, (1 - u) * 2))
              ..blendMode = p.add ? BlendMode.plus : BlendMode.srcOver,
          );
      }
    }
  }

  void _effects(Canvas canvas, SceneFrame f) {
    for (final ScoreEffect e in game.effects) {
      final double k = (game.time - e.time) / 1.2;
      final Offset at = Offset(f.x(e.x), e.y);
      void text(String words, Color color) =>
          paintFloatingText(canvas, _app, words, scoreStyle.copyWith(color: color), at, k);
      switch (e.kind) {
        case ScoreEffectKind.points:
          text('+${e.points}', _app.accent);
        case ScoreEffectKind.extraCar:
          text(words.extraCar, e.color == null ? _app.success : _app.train(e.color!));
        case ScoreEffectKind.carLeft:
          // the uncoupled extra car stays behind and fades away
          canvas
            ..save()
            ..translate(at.dx, at.dy)
            ..rotate(e.angle);
          paintSideCar(canvas, colors, e.color!, alpha: (1 - k).clamp(0.0, 0.999));
          canvas.restore();
        case ScoreEffectKind.miss:
          text('✕', _app.danger);
        case ScoreEffectKind.poof:
          paintPoof(canvas, at, _app.accent, k);
        case ScoreEffectKind.extraLife:
          text(words.extraLife, _app.danger);
        case ScoreEffectKind.trap:
          text(words.trap, _app.danger);
        case ScoreEffectKind.shieldSaved:
          text(words.shield, _app.shieldLight);
      }
    }
  }

  // Slow motion closes in from the sides, a mistake turns the edges red, the end of a tunnel is bright.
  void _mood(Canvas canvas) {
    final Rect all = view.inflate(10);
    void edges(Color color, double strength) => canvas.drawRect(
      all,
      Paint()
        ..shader = RadialGradient(
          radius: view.width * 0.62 / view.shortestSide,
          colors: [
            color.withValues(alpha: 0),
            color.withValues(alpha: strength),
          ],
          stops: const [0.3, 1],
        ).createShader(view),
    );
    if (scene.slow > 0.02) {
      edges(colors.scene.slow, 0.6 * scene.slow);
    }
    if (scene.shake > 0) {
      edges(colors.scene.hurt, 0.55 * scene.shake);
    }
    if (scene.flash > 0) {
      canvas.drawRect(all, Paint()..color = colors.scene.warm.withValues(alpha: math.min(1, scene.flash * 1.5)));
    }
  }

  /// Drops the drawn pictures (the graphics memory can be lost while the app is in the background).
  static void forgetPictures() => SpriteCache.shared.clear();

  @override
  bool shouldRepaint(RidePainter old) => true;
}
