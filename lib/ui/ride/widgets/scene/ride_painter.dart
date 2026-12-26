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
      _ponds(canvas, f);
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
      paintLanterns(canvas, f, scene.lanterns);
      paintWeather(canvas, f, t);
    }
    final double wind = ((game.speed - 330) / 300).clamp(0.0, 1.0) * 0.5 + scene.rocket * 0.8;
    paintSpeedLines(canvas, f, wind, golden: scene.rocket > 0.3);
    _mood(canvas);
    canvas.restore();
  }

  bool _isJunction(double x) => game.junctions.any((j) => x > j.split + 40 && x < j.join - 40);

  // Where no tree grows: under the tracks of a junction, on a tunnel's mountain, by a pond.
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
      TrackArt.straight(canvas, colors, f.x(from), f.x(j.split + 1), SceneFrame.rail);
      JunctionPaint.sprite(
        f,
        game,
        j,
      ).paint(canvas, f.x(j.split) - TrackArt.marginX, SceneFrame.rail - TrackArt.marginTop, colors: colors);
      from = j.join - 1;
    }
    TrackArt.straight(canvas, colors, f.x(from), f.x(f.to + 10), SceneFrame.rail);
    for (final Junction j in game.junctions) {
      final double? river = j.river;
      if (river != null && f.sees(f.x(river), 90)) {
        _bridge(canvas, f.x(river));
      }
    }
  }

  void _ponds(Canvas canvas, SceneFrame f) {
    for (final Junction j in game.junctions) {
      final double? river = j.river;
      if (river == null || !f.sees(f.x(river), 90)) {
        continue;
      }
      final double x = f.x(river);
      final Path bed = Path()
        ..moveTo(x - 58, 229)
        ..quadraticBezierTo(x - 46, 268, x, 270)
        ..quadraticBezierTo(x + 46, 268, x + 58, 229)
        ..close();
      final Path water = Path()..moveTo(x - 70, 280);
      for (double i = -70; i <= 70; i += 7) {
        water.lineTo(x + i, 241 + math.sin(i * 0.13 + f.time * 2.5) * 1.6);
      }
      water
        ..lineTo(x + 70, 280)
        ..close();
      canvas
        ..fillPath(bed, colors.ink)
        ..save()
        ..clipPath(bed)
        ..fillPath(water, colors.scene.water);
      for (int i = 0; i < 4; i++) {
        canvas.box(
          x - 34 + i * 18 + math.sin(f.time + i) * 4,
          247.0 + i % 2 * 6,
          11,
          1.6,
          colors.white.withValues(alpha: 0.55),
        );
      }
      canvas.restore();
    }
  }

  void _bridge(Canvas canvas, double x) {
    final Path truss = Path()
      ..moveTo(x - 60, 230)
      ..lineTo(x + 60, 230)
      ..moveTo(x - 48, 210)
      ..lineTo(x + 48, 210);
    for (double i = -60; i < 60; i += 24) {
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
    for (final Lantern l in scene.lanterns) {
      yield (x: l.x, y: l.y, radius: 34 * l.size, color: colors.scene.lamp, alpha: f.lamps * 0.7);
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
