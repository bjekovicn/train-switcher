import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/common/domain/score_effect.dart';
import '/app/common/domain/vec.dart';
import '/app/ride/domain/ride_config.dart';
import '/app/ride/domain/ride_event.dart';
import '/app/ride/domain/ride_game.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/extensions/train_color_values.dart';
import '/ui/shared/widgets/painting/effect_paint.dart';
import '/ui/shared/widgets/painting/lever_paint.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/station_paint.dart';
import '/ui/shared/widgets/painting/train_paint.dart';

/// Draws the ride mode: the camera follows your train, the hills move slower than the track.
class RidePainter extends CustomPainter {
  RidePainter({
    required this.game,
    required this.colors,
    required this.scoreStyle,
    required this.extraCarText,
    required this.extraLifeText,
    required this.trapText,
    required this.shieldText,
    required this.now,
    required this.lastFlip,
    required this.carFlash,
    required this.served,
    required this.hurtAt,
    required super.repaint,
  });

  final RideGame game;
  final AppColors colors;
  final TextStyle scoreStyle;
  final String extraCarText;
  final String extraLifeText;
  final String trapText;
  final String shieldText;

  /// Game time used for every animation here.
  final double now;

  /// Junction index, game time and lever position before the last tap.
  final (int, double, int)? lastFlip;
  final Map<int, double> carFlash;
  final Map<int, double> served;
  final double? hurtAt;

  RideConfig get cfg => game.cfg;

  /// The scene is drawn this far past each edge of the stage, so it fills the whole screen when the screen is wider
  /// (or taller) than the stage, and nothing (a new car, a rail) is cut off at the stage edge.
  static const double _overscan = 200;

  static double _hash(double n) {
    final double x = math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double camX = game.headX - cfg.trainX;
    _background(canvas, size, camX);
    canvas
      ..save()
      ..translate(-camX, 0);
    _rivers(canvas, camX - _overscan, size.width + 2 * _overscan);
    _tracks(canvas, camX - _overscan, size.width + 2 * _overscan);
    _stations(canvas);
    final Junction? act = game.active;
    final bool inTunnel = game.tunnelAt(game.headX) != null;
    for (final Junction j in game.junctions) {
      final double sx = j.split - j.signLead;
      // in a tunnel the signs ahead stay dark
      if (sx > camX - _overscan && sx < camX + size.width + _overscan && !(inTunnel && sx > game.headX)) {
        _sign(canvas, j, j == act);
      }
      if (j.revealed && j.closed != null && !j.hit) {
        final double bx = game.barrierX(j);
        if (j.drawbridge) {
          _lift(canvas, j, math.min(1, (now - j.revealT!) / 0.6));
        } else {
          _barrier(canvas, Offset(bx, game.armY(j, j.closed!, bx)), math.min(1, (now - j.revealT!) / 0.35));
        }
      }
    }
    _gifts(canvas);
    _tunnels(canvas, camX - _overscan, size.width + 2 * _overscan);
    _rocketGlow(canvas);
    _magnetFx(canvas);
    _train(canvas);
    _shieldBubble(canvas);
    _extraCarRing(canvas);
    if (act != null && !inTunnel) {
      final (int, double, int)? f = lastFlip != null && lastFlip!.$1 == act.index ? lastFlip : null;
      final double? age = f == null ? null : now - f.$2;
      final double pulse = age == null ? 0 : math.max(0, 1 - age / 0.35);
      paintLever(canvas, colors, Offset(act.split - 34, cfg.trackY + 40), leverAngle(act.lever, act.arms, age, f?.$3));
      final double off = act.offsets[act.lever];
      paintSwitchDisc(canvas, colors, Offset(act.split, cfg.trackY), math.atan2(off, 110) * 0.9, pulse, radius: 15);
    }
    _effects(canvas);
    canvas.restore();
    _darkness(canvas, size, camX);
    _speedLines(canvas, size);
    _slowTint(canvas, size);
  }

  // 0..1: fades a timed gift in over [fadeIn] s and out over its last 0.6 s.
  double _fade(bool on, double left, double from, double fadeIn) =>
      on ? math.min(1, math.min(left / 0.6, (game.time - from) / fadeIn)) : 0;

  // Shield: a soft blue bubble around the whole train; it blinks in its last second, then it is gone.
  void _shieldBubble(Canvas canvas) {
    final double fade = _fade(game.shield, game.shieldLeft, game.shieldFrom, 0.3);
    if (fade <= 0) {
      return;
    }
    final double a = fade * (game.shieldLeft < 1.2 ? 0.4 + 0.6 * math.cos(now * 10).abs() : 1);
    final List<TrackPoint> pos = game.carPositions();
    final TrackPoint h = pos.first;
    final TrackPoint t = pos.last;
    final double rx = math.sqrt(math.pow(h.x - t.x, 2) + math.pow(h.y - t.y, 2)) / 2 + 26;
    final double ry = 22 + math.sin(now * 3) * 1.5;
    canvas
      ..save()
      ..translate((h.x + t.x) / 2, (h.y + t.y) / 2)
      ..rotate(math.atan2(h.y - t.y, h.x - t.x));
    final Rect oval = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
    canvas
      ..drawOval(oval, PaintKit.fill(colors.shield, 0.16 * a))
      ..drawOval(oval, PaintKit.stroke(colors.shieldLight, 2, 0.85 * a))
      ..drawArc(oval.deflate(5), math.pi * 1.15, math.pi * 0.25, false, PaintKit.stroke(colors.light, 2.5, 0.6 * a))
      ..restore();
  }

  // Magnet: a red glow under the train and field waves ahead of the locomotive.
  void _magnetFx(Canvas canvas) {
    final double a = _fade(game.magnet, game.magnetLeft, game.magnetFrom, 0.3);
    if (a <= 0) {
      return;
    }
    final List<TrackPoint> pos = game.carPositions();
    final Paint glow = PaintKit.glow(colors.magnet.withValues(alpha: 0.35 * a), 16);
    for (final TrackPoint p in pos) {
      canvas.drawCircle(Offset(p.x, p.y), 14, glow);
    }
    for (int i = 0; i < 3; i++) {
      final double k = (now * 1.5 + i / 3) % 1;
      final double r = 14 + k * 40;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(pos.first.x + 10, pos.first.y), radius: r),
        -0.9,
        1.8,
        false,
        PaintKit.stroke(colors.magnet, 2, a * (1 - k) * 0.8),
      );
    }
  }

  // Slow motion: a cool tint at the screen edges.
  void _slowTint(Canvas canvas, Size size) {
    final double a = _fade(game.slow, game.slowLeft, game.slowFrom, 0.4);
    if (a <= 0) {
      return;
    }
    final Rect r = Offset.zero & size;
    final Paint p = Paint()
      ..shader = RadialGradient(
        radius: 0.65 * size.width / size.shortestSide,
        colors: [
          colors.slowMotion.withValues(alpha: 0),
          colors.slowMotion.withValues(alpha: 0.28 * a),
        ],
        stops: const [0.3, 1],
      ).createShader(r);
    canvas.drawRect(r, p);
  }

  double get _rocketAlpha =>
      game.rocket ? math.min(1, math.min(game.rocketLeft / 0.6, (game.time - game.rocketFrom) / 0.3)) : 0;

  // A gift on a track: a gold-rimmed box with a heart (life) or a rocket. A bait gift looks the same.
  void _gifts(Canvas canvas) {
    for (final Junction j in game.junctions) {
      final Gift? g = j.gift;
      if (g == null) {
        continue;
      }
      final double k = g.taken ? (now - g.takenT!) / 0.4 : 0;
      if (k >= 1) {
        continue;
      }
      final double y = game.armY(j, g.arm, g.x) - 2 + math.sin(now * 4 + j.index) * 2;
      canvas
        ..save()
        ..translate(g.x, y - k * 18)
        ..scale(1 + k * 0.6);
      final double a = 1 - k;
      final RRect box = PaintKit.rr(-13, -13, 26, 26, 7);
      canvas
        ..drawRRect(box, PaintKit.glow(colors.accent.withValues(alpha: 0.8 * a), 10))
        ..drawRRect(box, PaintKit.fill(colors.button, a))
        ..drawRRect(box, PaintKit.stroke(colors.accent, 2.4, a));
      switch (g.kind) {
        case GiftKind.life:
          final Path heart = Path()
            ..moveTo(0, 5.2)
            ..cubicTo(-9.4, -1, -6.3, -9.4, 0, -4.2)
            ..cubicTo(6.3, -9.4, 9.4, -1, 0, 5.2);
          canvas.drawPath(heart, PaintKit.fill(colors.danger, a));
        case GiftKind.rocket:
          _rocketIcon(canvas, a);
        case GiftKind.shield:
          _shieldIcon(canvas, a);
        case GiftKind.slow:
          _hourglassIcon(canvas, a);
        case GiftKind.magnet:
          _magnetIcon(canvas, a);
        case GiftKind.car:
          _carIcon(canvas, a);
      }
      canvas.restore();
    }
  }

  void _rocketIcon(Canvas canvas, double a) {
    canvas
      ..save()
      ..rotate(math.pi / 4)
      ..scale(0.85);
    final Path flame = Path()
      ..moveTo(-3, 6)
      ..lineTo(0, 12)
      ..lineTo(3, 6)
      ..close();
    final Path body = Path()
      ..moveTo(0, -10)
      ..quadraticBezierTo(5, -4, 4, 6)
      ..lineTo(-4, 6)
      ..quadraticBezierTo(-5, -4, 0, -10)
      ..close();
    final Path fins = Path()
      ..moveTo(-4, 2)
      ..lineTo(-7, 7)
      ..lineTo(-4, 6)
      ..close()
      ..moveTo(4, 2)
      ..lineTo(7, 7)
      ..lineTo(4, 6)
      ..close();
    canvas
      ..drawPath(flame, PaintKit.fill(colors.trainOrange, a))
      ..drawPath(body, PaintKit.fill(colors.text, a))
      ..drawCircle(const Offset(0, -2), 2, PaintKit.fill(colors.trainBlue, a))
      ..drawPath(fins, PaintKit.fill(colors.danger, a))
      ..restore();
  }

  void _shieldIcon(Canvas canvas, double a) {
    final Path outer = Path()
      ..moveTo(0, -9)
      ..lineTo(8, -6)
      ..quadraticBezierTo(8, 5, 0, 10)
      ..quadraticBezierTo(-8, 5, -8, -6)
      ..close();
    final Path shine = Path()
      ..moveTo(0, -6)
      ..lineTo(5, -4)
      ..quadraticBezierTo(5, 3, 0, 7)
      ..close();
    canvas
      ..drawPath(outer, PaintKit.fill(colors.shield, a))
      ..drawPath(shine, PaintKit.fill(colors.shieldLight, a));
  }

  void _hourglassIcon(Canvas canvas, double a) {
    final Path glass = Path()
      ..moveTo(-5, -7.5)
      ..lineTo(5, -7.5)
      ..lineTo(0.8, 0)
      ..lineTo(5, 7.5)
      ..lineTo(-5, 7.5)
      ..lineTo(-0.8, 0)
      ..close();
    final Path sand = Path()
      ..moveTo(-3, -5.5)
      ..lineTo(3, -5.5)
      ..lineTo(0, -1)
      ..close()
      ..moveTo(-4, 7)
      ..lineTo(4, 7)
      ..lineTo(0, 3)
      ..close();
    canvas
      ..drawRect(const Rect.fromLTWH(-7, -10, 14, 2.5), PaintKit.fill(colors.hourglass, a))
      ..drawRect(const Rect.fromLTWH(-7, 7.5, 14, 2.5), PaintKit.fill(colors.hourglass, a))
      ..drawPath(glass, PaintKit.stroke(colors.shieldLight, 1.6, a))
      ..drawPath(sand, PaintKit.fill(colors.shield, a));
  }

  // Extra car: a little green car with a plus.
  void _carIcon(Canvas canvas, double a) {
    canvas
      ..drawRRect(PaintKit.rr(-9, -5, 18, 10, 3), PaintKit.fill(colors.success, a))
      ..drawCircle(const Offset(-5, 6), 2.2, PaintKit.fill(colors.coupler, a))
      ..drawCircle(const Offset(5, 6), 2.2, PaintKit.fill(colors.coupler, a))
      ..drawLine(
        const Offset(-3.5, 0),
        const Offset(3.5, 0),
        PaintKit.stroke(colors.text, 2, a)..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        const Offset(0, -3.5),
        const Offset(0, 3.5),
        PaintKit.stroke(colors.text, 2, a)..strokeCap = StrokeCap.round,
      );
  }

  // The extra car rides with a ring in its colour; it blinks while it is about to leave.
  void _extraCarRing(Canvas canvas) {
    final ExtraCar? ex = game.extra;
    if (ex == null) {
      return;
    }
    final List<TrackPoint> pos = game.carPositions();
    final TrackPoint p = pos[math.min(pos.length - 1, game.cars.length)];
    final double k = math.min(1, (game.time - ex.from) / 0.5);
    final bool going = ex.leaving || ex.delivering != null;
    final double blink = going ? 0.35 + 0.65 * math.cos(now * 8).abs() : 1;
    final Color col = colors.train(ex.color);
    canvas
      ..save()
      ..translate(p.x, p.y)
      ..rotate(p.angle)
      ..drawRRect(PaintKit.rr(-17, -13, 34, 26, 9), PaintKit.glow(col.withValues(alpha: 0.5 * blink), 6))
      ..drawRRect(PaintKit.rr(-17, -13, 34, 26, 9), PaintKit.stroke(col, 2, blink * (0.5 + 0.5 * (1 - k))))
      ..restore();
  }

  void _magnetIcon(Canvas canvas, double a) {
    final Path shoe = Path()
      ..moveTo(-5.5, -9)
      ..lineTo(-5.5, 1)
      ..arcTo(Rect.fromCircle(center: const Offset(0, 1), radius: 5.5), math.pi, -math.pi, false)
      ..lineTo(5.5, -9);
    canvas
      ..drawPath(shoe, PaintKit.stroke(colors.magnet, 5.5, a)..strokeCap = StrokeCap.butt)
      ..drawLine(const Offset(-5.5, -10), const Offset(-5.5, -6), PaintKit.stroke(colors.moon, 5.5, a))
      ..drawLine(const Offset(5.5, -10), const Offset(5.5, -6), PaintKit.stroke(colors.moon, 5.5, a));
  }

  // Rocket: a golden glow under the train, and speed lines across the screen.
  void _rocketGlow(Canvas canvas) {
    final double a = _rocketAlpha;
    if (a <= 0) {
      return;
    }
    final Paint glow = PaintKit.glow(colors.accent.withValues(alpha: 0.45 * a), 18);
    for (final TrackPoint p in game.carPositions()) {
      canvas.drawCircle(Offset(p.x, p.y), 15, glow);
    }
  }

  void _speedLines(Canvas canvas, Size size) {
    final double a = _rocketAlpha;
    if (a <= 0) {
      return;
    }
    final Paint p = PaintKit.stroke(colors.text, 2, 0.35 * a)..strokeCap = StrokeCap.round;
    for (int i = 0; i < 14; i++) {
      final double y = 30.0 + (i * 97) % 340;
      final double len = 40.0 + (i * 53) % 60;
      final double x = size.width - (now * 900 + i * 131) % (size.width + len);
      canvas.drawLine(Offset(x, y), Offset(x + len, y), p);
    }
  }

  void _background(Canvas canvas, Size size, double camX) {
    // day and night: midday, dusk, midnight, dawn
    final double ph = game.dayPhase;
    final List<(Color, Color, Color)> skies = [
      (colors.skyDay, colors.hillFarDay, colors.hillNearDay),
      (colors.skyDusk, colors.hillFarDusk, colors.hillNearDusk),
      (colors.skyNight, colors.hillFarNight, colors.hillNearNight),
      (colors.skyDawn, colors.hillFarDawn, colors.hillNearDawn),
    ];
    final double f = ph * 4;
    final int i = f.floor() % 4;
    final double t = f - f.floorToDouble();
    final double e = t * t * (3 - 2 * t);
    final (Color, Color, Color) s0 = skies[i];
    final (Color, Color, Color) s1 = skies[(i + 1) % 4];
    final Color sky = Color.lerp(s0.$1, s1.$1, e)!;
    canvas.drawRect(
      Offset.zero.translate(-_overscan, -_overscan) & (size + const Offset(2 * _overscan, 2 * _overscan)),
      PaintKit.fill(sky),
    );
    final double night = math.max(0, 1 - (ph - 0.5).abs() / 0.2);
    final double day = math.max(0, 1 - math.min(ph, 1 - ph) / 0.3);
    if (night > 0) {
      // stars: many small ones that twinkle, and a few bright ones with a cross
      for (int k = 0; k < 80; k++) {
        final double sw = size.width + 2 * _overscan;
        final double x = ((_hash(k * 3.1) * sw - camX * 0.03) % sw) - _overscan;
        final double y = 6 + _hash(k * 7.7) * 150;
        final bool big = _hash(k * 5.3) > 0.88;
        final double r = big ? 1.9 : 0.8 + _hash(k * 2.9) * 0.9;
        final double twinkle = 0.15 * math.sin(now * (1.5 + _hash(k.toDouble()) * 2) + k);
        final Paint p = PaintKit.fill(colors.star, (night * (0.45 + 0.4 * _hash(k * 1.3) + twinkle)).clamp(0.0, 1.0));
        canvas.drawCircle(Offset(x, y), r, p);
        if (big) {
          canvas
            ..drawRect(Rect.fromLTWH(x - 5, y - 0.5, 10, 1), p)
            ..drawRect(Rect.fromLTWH(x - 0.5, y - 5, 1, 10), p);
        }
      }
      // a moon that is partly covered (not a full disc): a soft glow, a few craters, a shaded upper right
      const Offset m = Offset(470, 50);
      final Path lit = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: m, radius: 21)),
        Path()..addOval(Rect.fromCircle(center: m + const Offset(11, -7), radius: 19)),
      );
      canvas
        ..drawPath(lit, PaintKit.glow(colors.moon.withValues(alpha: 0.5 * night), 12))
        ..drawPath(lit, PaintKit.fill(colors.moon, night))
        ..save()
        ..clipPath(lit);
      for (final (double dx, double dy, double r) in const [
        (-7.0, -5.0, 4.5),
        (6.0, 4.0, 3.5),
        (-3.0, 9.0, 2.5),
        (8.0, -8.0, 2.0),
      ]) {
        canvas.drawCircle(m + Offset(dx, dy), r, PaintKit.fill(colors.moonCrater, night));
      }
      canvas.restore();
    }
    if (day > 0) {
      canvas
        ..drawCircle(const Offset(470, 48), 20, PaintKit.glow(colors.sun.withValues(alpha: math.min(1, day * 1.5)), 15))
        ..drawCircle(const Offset(470, 48), 20, PaintKit.fill(colors.sun, math.min(1, day * 1.5)));
    }
    void layer(double k, double base, double a1, double f1, double a2, double f2, Color c) {
      final Path p = Path()..moveTo(-_overscan, size.height + _overscan);
      for (double x = -_overscan; x <= size.width + _overscan + 8; x += 8) {
        final double wx = x + camX * k;
        p.lineTo(x, base + a1 * math.sin(wx * f1) + a2 * math.sin(wx * f2 + 1.7));
      }
      p
        ..lineTo(size.width + _overscan, size.height + _overscan)
        ..close();
      canvas.drawPath(p, PaintKit.fill(c));
    }

    final Color farHill = Color.lerp(s0.$2, s1.$2, e)!;
    final Color nearHill = Color.lerp(s0.$3, s1.$3, e)!;
    // far mountains with snow caps, clouds and a few birds, all standing still (no flicker)
    _mountains(canvas, size, Color.lerp(sky, farHill, 0.55)!, day);
    _clouds(canvas, size, night);
    _birds(canvas, day);
    layer(0.15, 112, 16, 0.009, 9, 0.023, farHill);
    // trees and bushes stand on the ridge of their hill and move with it, never in the air
    _ridgeTrees(canvas, size, camX, 0.15, 112, 16, 0.009, 9, 0.023, farHill, night, scale: 0.6, cell: 34);
    layer(0.4, 146, 12, 0.013, 7, 0.031, nearHill);
    _ridgeTrees(canvas, size, camX, 0.4, 146, 12, 0.013, 7, 0.031, nearHill, night, scale: 1, cell: 50);
  }

  /// A mountain range behind everything: a jagged silhouette that stands still (so it never flickers).
  void _mountains(Canvas canvas, Size size, Color c, double day) {
    final Path p = Path()..moveTo(-_overscan, 150);
    final List<Offset> peaks = [];
    for (double x = -_overscan; x <= size.width + _overscan + 40; x += 20) {
      final double wx = x + 140;
      final double h = 54 + 26 * math.sin(wx * 0.011) + 14 * math.sin(wx * 0.027 + 2.1) + 8 * math.sin(wx * 0.061);
      p.lineTo(x, 150 - h * 0.62);
      if (h > 88) {
        peaks.add(Offset(x, 150 - h * 0.62));
      }
    }
    p
      ..lineTo(size.width + _overscan + 40, 150)
      ..close();
    canvas.drawPath(p, PaintKit.fill(c));
    final Paint snow = PaintKit.fill(colors.light, 0.55 * (0.35 + 0.65 * day));
    for (final Offset o in peaks) {
      canvas.drawPath(
        Path()
          ..moveTo(o.dx - 9, o.dy + 8)
          ..lineTo(o.dx - 3, o.dy + 4)
          ..lineTo(o.dx, o.dy + 9)
          ..lineTo(o.dx + 4, o.dy + 4)
          ..lineTo(o.dx + 10, o.dy + 9)
          ..lineTo(o.dx, o.dy - 1)
          ..close(),
        snow,
      );
    }
  }

  /// Soft clouds that stand still; they fade into the dark at night.
  void _clouds(Canvas canvas, Size size, double night) {
    final double a = 0.9 * (1 - 0.82 * night);
    for (int k = 0; k < 6; k++) {
      final double w = size.width + 2 * _overscan;
      final double x = _hash(k * 4.1) * w - _overscan;
      final double y = 90 + _hash(k * 9.3) * 30;
      final double s = 0.8 + _hash(k * 6.1) * 0.7;
      final Paint p = PaintKit.fill(colors.light, 0.4 * a);
      canvas
        ..drawOval(Rect.fromCenter(center: Offset(x, y), width: 54 * s, height: 16 * s), p)
        ..drawOval(Rect.fromCenter(center: Offset(x - 12 * s, y - 6 * s), width: 30 * s, height: 16 * s), p)
        ..drawOval(Rect.fromCenter(center: Offset(x + 10 * s, y - 8 * s), width: 34 * s, height: 18 * s), p);
    }
  }

  /// Three small birds in the sky in the daytime. They stay where they are, so they never flicker.
  void _birds(Canvas canvas, double day) {
    if (day < 0.3) {
      return;
    }
    final Paint p = PaintKit.stroke(colors.shade, 1.4, 0.45 * day);
    for (int k = 0; k < 3; k++) {
      final double x = 300 + k * 118.0 + _hash(k * 3.3) * 40;
      final double y = 56 + k * 15.0 + _hash(k * 5.1) * 8;
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, y + 1)
          ..quadraticBezierTo(x - 2.5, y - 4, x, y)
          ..quadraticBezierTo(x + 2.5, y - 4, x + 6, y + 1),
        p,
      );
    }
  }

  /// Trees and bushes placed along one hill ridge. They use the same wave and the same scroll speed as the
  /// hill, so they stay planted on it.
  void _ridgeTrees(
    Canvas canvas,
    Size size,
    double camX,
    double k,
    double base,
    double a1,
    double f1,
    double a2,
    double f2,
    Color hill,
    double night, {
    required double scale,
    required double cell,
  }) {
    double ridge(double wx) => base + a1 * math.sin(wx * f1) + a2 * math.sin(wx * f2 + 1.7);
    final double dark = 0.45 * night;
    final Color leaf = Color.lerp(Color.lerp(colors.tree, hill, scale < 1 ? 0.35 : 0), colors.shade, dark)!;
    final Color leafLight = Color.lerp(colors.treeLight, colors.shade, dark)!;
    final Color trunk = Color.lerp(colors.trunk, colors.shade, dark)!;
    final double off = camX * k;
    final int k0 = ((off - _overscan - 30) / cell).floor();
    final int k1 = ((off + size.width + _overscan + 30) / cell).ceil();
    for (int n = k0; n <= k1; n++) {
      final double seed = n + base;
      final double h = _hash(seed);
      if (h > 0.62) {
        continue;
      }
      final double wx = n * cell + _hash(seed + 0.5) * cell * 0.7;
      final double x = wx - off;
      final double ground = ridge(wx) + 2;
      if (h > 0.5) {
        // a bush
        final double r = (4 + _hash(seed + 0.3) * 3) * scale;
        canvas
          ..drawCircle(Offset(x - r * 0.6, ground - r * 0.5), r * 0.8, PaintKit.fill(leaf))
          ..drawCircle(Offset(x + r * 0.6, ground - r * 0.5), r * 0.8, PaintKit.fill(leaf))
          ..drawCircle(Offset(x, ground - r * 0.9), r * 0.9, PaintKit.fill(leaf))
          ..drawCircle(Offset(x - r * 0.2, ground - r * 1.1), r * 0.35, PaintKit.fill(leafLight));
        continue;
      }
      final double r = (7 + _hash(seed + 0.9) * 5) * scale;
      final double y = ground - r * 0.9;
      canvas
        ..drawOval(
          Rect.fromCenter(center: Offset(x + 3 * scale, ground), width: r * 2.2, height: r * 0.7),
          PaintKit.fill(colors.shade, 0.22),
        )
        ..drawRect(Rect.fromLTWH(x - 1.5 * scale, y, 3 * scale, r * 0.9), PaintKit.fill(trunk))
        ..drawCircle(Offset(x - r * 0.45, y - r * 0.1), r * 0.7, PaintKit.fill(leaf))
        ..drawCircle(Offset(x + r * 0.45, y - r * 0.1), r * 0.7, PaintKit.fill(leaf))
        ..drawCircle(Offset(x, y - r * 0.55), r * 0.8, PaintKit.fill(leaf))
        ..drawCircle(Offset(x - r * 0.25, y - r * 0.8), r * 0.35, PaintKit.fill(leafLight));
    }
  }

  void _tracks(Canvas canvas, double camX, double width) {
    final double x0 = camX - 60;
    final double x1 = camX + width + 60;
    final List<(List<Offset>, bool)> paths = [];
    double cur = x0;
    final List<Junction> js = game.junctions.where((j) => j.join > x0 && j.split < x1).toList()
      ..sort((a, b) => a.split.compareTo(b.split));
    for (final Junction j in js) {
      if (j.split > cur) {
        paths.add(([Offset(cur, cfg.trackY), Offset(j.split, cfg.trackY)], true));
      }
      for (int a = 0; a < j.arms; a++) {
        paths.add((
          [for (double x = j.split; x <= j.join + 0.1; x += 6) Offset(x, game.armY(j, a, x))],
          a == j.current,
        ));
      }
      cur = math.max(cur, j.join);
    }
    if (cur < x1) {
      paths.add(([Offset(cur, cfg.trackY), Offset(x1, cfg.trackY)], true));
    }
    // gravel bed, dark sleepers and white rails with a dark edge: the track stands out on any sky
    final Paint edge = PaintKit.stroke(colors.ballastEdge, 32);
    final Paint bed = PaintKit.stroke(colors.ballast, 28);
    for (final Paint p in [edge, bed]) {
      for (final (List<Offset> pts, bool _) in paths) {
        canvas.drawPath(PaintKit.offsetPath(pts, 0), p);
      }
    }
    final Paint sleeper = PaintKit.fill(colors.rideSleeper);
    for (final (List<Offset> pts, bool _) in paths) {
      // a straight piece starts at the moving screen edge: its first sleeper snaps to the world grid
      final double start = pts.length == 2 && pts[0].dy == pts[1].dy ? (13 - pts[0].dx % 13) % 13 : 0;
      PaintKit.sleepers(canvas, pts, sleeper, 11, 4.4, 13, start);
    }
    for (final bool pass in [false, true]) {
      for (final (List<Offset> pts, bool on) in paths) {
        if (on == pass) {
          PaintKit.rails(canvas, pts, colors.railEdge, 6, 5);
          PaintKit.rails(canvas, pts, on ? colors.rail : colors.rideRailOff, 6, 3);
        }
      }
    }
  }

  void _stations(Canvas canvas) {
    for (final Junction j in game.junctions) {
      final double sx = j.split + j.length * cfg.stationAt;
      final double scale = j.arms > 2 ? 0.6 : 0.72;
      for (int a = 0; a < j.arms; a++) {
        final double y = game.armY(j, a, sx);
        final Color col = colors.train(j.stations[a]);
        final bool above = j.offsets[a] <= 0;
        final double py = above ? y - 22 : y + 14;
        canvas
          ..drawRRect(PaintKit.rr(sx - 52, py, 104, 8, 3), PaintKit.fill(colors.button))
          ..drawRect(Rect.fromLTWH(sx - 50, above ? py + 6 : py, 100, 2), PaintKit.fill(col));
        final double? t = served[j.index];
        final double flash = t != null && j.locked == a ? math.max(0, 1 - (now - t) / 0.8) : 0;
        paintStationHall(
          canvas,
          colors,
          Offset(sx, above ? py - 34 * scale : py + 8 + 14 * scale),
          col,
          scale,
          flash: flash,
        );
        // people waiting on the platform; they board when the station is served
        final bool gone = t != null && j.locked == a && j.cargo == a;
        final double? pulled = j.pulledAt;
        if (pulled != null && a != j.cargo) {
          // magnet: the people fly from their platform into the train
          final double k = (now - pulled) / 0.75;
          if (k < 1) {
            final TrackPoint tp = game.carPositions()[2];
            final double e = k * k * (3 - 2 * k);
            final Offset from = Offset(sx + 30, py);
            final Offset at = Offset(
              from.dx + (tp.x - from.dx) * e,
              from.dy + (tp.y - from.dy) * e - math.sin(k * math.pi) * 40,
            );
            canvas
              ..drawLine(from.translate(0, -8), Offset(tp.x, tp.y), PaintKit.stroke(colors.magnet, 2, 0.5 * (1 - k)))
              ..save()
              ..translate(at.dx, at.dy)
              ..scale(1 - k * 0.4);
            _people(canvas, Offset.zero, j.waiting[a], col, now);
            canvas.restore();
          }
        } else if (!gone) {
          _people(canvas, Offset(sx + 30, py), j.waiting[a], col, now + j.index * 0.7 + a);
        }
      }
    }
  }

  // Rivers: a band of water across the screen; every track over it gets a little bridge.
  void _rivers(Canvas canvas, double camX, double width) {
    for (final Junction j in game.junctions) {
      final double? rx = j.river;
      if (rx != null && rx > camX - 80 && rx < camX + width + 80) {
        _riverBand(canvas, rx);
        _deck(canvas, Offset(rx, cfg.trackY), 0);
      }
      if (j.drawbridge) {
        final double x = game.barrierX(j);
        if (x < camX - 80 || x > camX + width + 80) {
          continue;
        }
        _riverBand(canvas, x);
        for (int a = 0; a < j.arms; a++) {
          final double ang = math.atan2(game.armY(j, a, x + 0.5) - game.armY(j, a, x - 0.5), 1);
          _deck(canvas, Offset(x, game.armY(j, a, x)), ang);
        }
      }
    }
  }

  void _riverBand(Canvas canvas, double x) {
    final double w = cfg.riverWidth;
    const double h = 400;
    final Path p = Path()..moveTo(x - w / 2, 0);
    for (double y = 0; y <= h; y += 10) {
      p.lineTo(x - w / 2 + math.sin(y * 0.05 + x * 0.01) * 4, y);
    }
    for (double y = h; y >= 0; y -= 10) {
      p.lineTo(x + w / 2 + math.sin(y * 0.05 + x * 0.01 + 1.3) * 4, y);
    }
    p.close();
    canvas.drawPath(p, PaintKit.fill(colors.water));
    final Paint ripple = PaintKit.stroke(colors.waterLight, 1.6, 0.5);
    for (int k = 0; k < 7; k++) {
      final double y = (k * 61 + now * 26) % (h + 20) - 10;
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, y)
          ..quadraticBezierTo(x, y - 3, x + 6, y),
        ripple,
      );
    }
  }

  void _deck(Canvas canvas, Offset at, double ang) {
    final double w = cfg.riverWidth;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(ang)
      ..drawRect(Rect.fromLTWH(-w / 2 - 8, -15, w + 16, 30), PaintKit.fill(colors.bridgeDeck))
      ..drawRect(Rect.fromLTWH(-w / 2 - 8, -17, w + 16, 3), PaintKit.fill(colors.bridgeRailing))
      ..drawRect(Rect.fromLTWH(-w / 2 - 8, 14, w + 16, 3), PaintKit.fill(colors.bridgeRailing))
      ..restore();
  }

  // A raised drawbridge: water over the gap, the leaf folded up at the near bank, lamps and a boat.
  void _lift(Canvas canvas, Junction j, double k) {
    final double w = cfg.riverWidth;
    final double x = game.barrierX(j);
    final double y = game.armY(j, j.closed!, x);
    final double ang = math.atan2(game.armY(j, j.closed!, x + 0.5) - game.armY(j, j.closed!, x - 0.5), 1);
    final double len = (w + 8) * (1 - 0.7 * k);
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(x - w / 2 - 3, 0, w + 6, 400))
      ..translate(x, y)
      ..rotate(ang)
      ..drawRect(Rect.fromLTWH(-w, -18, w * 2, 36), PaintKit.fill(colors.water))
      ..drawRect(Rect.fromLTWH(-w / 2 - 6, -14, len, 28), PaintKit.fill(colors.bridgeDeck))
      ..drawRect(Rect.fromLTWH(-w / 2 - 6, -16, len, 3), PaintKit.fill(colors.bridgeRailing))
      ..drawRect(Rect.fromLTWH(-w / 2 - 6, 13, len, 3), PaintKit.fill(colors.bridgeRailing))
      ..drawRect(Rect.fromLTWH(-w / 2 - 6 + len - 5, -14, 5, 28), PaintKit.fill(colors.danger))
      ..restore();
    final double by = y + math.sin(now * 2) * 1.5;
    final double bx = x + 6;
    final Path hull = Path()
      ..moveTo(bx - 9, by - 2)
      ..lineTo(bx + 9, by - 2)
      ..lineTo(bx + 5, by + 5)
      ..lineTo(bx - 5, by + 5)
      ..close();
    final Path sail = Path()
      ..moveTo(bx, by - 3)
      ..lineTo(bx, by - 13)
      ..lineTo(bx + 7, by - 4)
      ..close();
    final Paint lamp = PaintKit.glow(colors.trainOrange, 4);
    canvas
      ..drawPath(hull, PaintKit.fill(colors.text))
      ..drawPath(sail, PaintKit.fill(colors.danger))
      ..drawCircle(Offset(x - w / 2 - 8, y - 20), 3, lamp)
      ..drawCircle(Offset(x - w / 2 - 8, y - 20), 3, PaintKit.fill(colors.trainOrange))
      ..drawCircle(Offset(x - w / 2 - 8, y + 20), 3, lamp)
      ..drawCircle(Offset(x - w / 2 - 8, y + 20), 3, PaintKit.fill(colors.trainOrange));
  }

  void _people(Canvas canvas, Offset at, int n, Color col, double t) {
    for (int k = 0; k < n; k++) {
      final double px = at.dx + k * 7.5;
      final double bob = math.max(0, math.sin(t * 3 + k * 1.9)) * 1.2;
      final RRect body = PaintKit.rr(px - 2.6, at.dy - 9 - bob, 5.2, 8, 2.4);
      canvas.drawRRect(body, PaintKit.fill(col));
      if (PaintKit.isDark(col)) {
        canvas.drawRRect(body, PaintKit.stroke(colors.outline, 1));
      }
      canvas.drawCircle(Offset(px, at.dy - 11.5 - bob), 2.4, PaintKit.fill(colors.skin));
    }
  }

  // Tunnel: a dark stone tube over the line with a portal at each end.
  void _tunnels(Canvas canvas, double camX, double width) {
    for (final Junction j in game.junctions) {
      final (double, double)? t = j.tunnel;
      if (t == null || t.$2 < camX - 40 || t.$1 > camX + width + 40) {
        continue;
      }
      final double y0 = cfg.trackY;
      final double w = t.$2 - t.$1;
      canvas
        ..drawRect(Rect.fromLTWH(t.$1, y0 - 24, w, 48), PaintKit.fill(colors.tunnel, 0.82))
        ..drawRect(Rect.fromLTWH(t.$1, y0 - 28, w, 5), PaintKit.fill(colors.tunnelWall))
        ..drawRect(Rect.fromLTWH(t.$1, y0 + 23, w, 5), PaintKit.fill(colors.tunnelWall));
      for (final double x in [t.$1, t.$2]) {
        final RRect portal = PaintKit.rr(x - 8, y0 - 36, 16, 72, 6);
        canvas
          ..drawRRect(portal, PaintKit.fill(colors.tunnelPortal))
          ..drawRRect(portal, PaintKit.stroke(colors.tunnelPortalRim, 2));
      }
    }
  }

  // Inside a tunnel it is dark: only the headlight shows the line ahead.
  void _darkness(Canvas canvas, Size size, double camX) {
    (double, double)? t;
    for (final Junction j in game.junctions) {
      final (double, double)? u = j.tunnel;
      if (u != null && game.headX > u.$1 - 10 && game.headX < u.$2 + 40) {
        t = u;
      }
    }
    if (t == null) {
      return;
    }
    final double a = [1.0, (game.headX - t.$1 + 10) / 50, (t.$2 + 40 - game.headX) / 50].reduce(math.min).clamp(0, 1);
    final Offset c = Offset(game.headX - camX + 40, cfg.trackY);
    final double r = cfg.tunnelLight + 30;
    final Paint p = Paint()
      ..shader = RadialGradient(
        colors: [
          colors.darkness.withValues(alpha: 0),
          colors.darkness.withValues(alpha: 0.5 * a),
          colors.darkness.withValues(alpha: 0.93 * a),
        ],
        stops: [18 / r, 0.7, 1],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawRect(
      Offset.zero.translate(-_overscan, -_overscan) & (size + const Offset(2 * _overscan, 2 * _overscan)),
      p,
    );
  }

  void _sign(Canvas canvas, Junction j, bool isActive) {
    final double x = j.split - j.signLead;
    const double bw = 50;
    final double rowH = game.signRowHeight(j.arms);
    final double bh = 10 + rowH * j.arms;
    final double by = cfg.trackY - 24 - bh;
    canvas
      ..drawRect(Rect.fromLTWH(x - 2, by + bh - 2, 4, cfg.trackY - 14 - (by + bh) + 2), PaintKit.fill(colors.textMuted))
      ..drawRRect(PaintKit.rr(x - bw / 2 + 2, by + 3, bw, bh, 9), PaintKit.fill(colors.shade, 0.3))
      ..drawRRect(PaintKit.rr(x - bw / 2, by, bw, bh, 9), PaintKit.fill(colors.panel))
      ..drawRRect(PaintKit.rr(x - bw / 2, by, bw, bh, 9), PaintKit.stroke(colors.line, 1.5));
    for (int a = 0; a < j.arms; a++) {
      final double ry = by + 5 + rowH * (a + 0.5);
      if (isActive && j.lever == a) {
        canvas.drawRRect(
          PaintKit.rr(x - bw / 2 + 4, ry - rowH / 2 + 1, bw - 8, rowH - 2, 7),
          PaintKit.stroke(colors.accent, 2),
        );
      }
      // a little track line showing which way this row goes
      final double dy = j.offsets[a] / 108 * 6;
      canvas.drawLine(Offset(x - 18, ry), Offset(x - 6, ry + dy), PaintKit.stroke(colors.text, 2.4));
      final Color col = colors.train(j.stations[a]);
      final double r = rowH > 22 ? 9 : 7.5;
      canvas.drawCircle(Offset(x + 9, ry), r, PaintKit.fill(col));
      if (PaintKit.isDark(col)) {
        canvas.drawCircle(Offset(x + 9, ry), r, PaintKit.stroke(colors.outline, 1.6));
      }
      if (j.revealed && j.closed == a) {
        canvas
          ..save()
          ..translate(x + 9, ry)
          ..rotate(-0.6)
          ..drawRRect(PaintKit.rr(-14, -4, 28, 8, 2), PaintKit.fill(colors.text))
          ..clipRect(const Rect.fromLTWH(-14, -4, 28, 8));
        for (int i = -3; i < 4; i++) {
          final Path s = Path()
            ..moveTo(i * 8.0, -5)
            ..lineTo(i * 8.0 + 4, -5)
            ..lineTo(i * 8.0 + 1, 5)
            ..lineTo(i * 8.0 - 3, 5)
            ..close();
          canvas.drawPath(s, PaintKit.fill(colors.danger));
        }
        canvas.restore();
      }
    }
  }

  void _barrier(Canvas canvas, Offset at, double k) {
    final double s = k < 1 ? 0.4 + 0.6 * (1 - math.pow(1 - k, 3)) + math.sin(k * math.pi) * 0.15 : 1;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(s, s)
      ..drawRRect(PaintKit.rr(-4, -19, 12, 40, 3), PaintKit.fill(colors.shade, 0.3))
      ..drawRRect(PaintKit.rr(-5, -21, 10, 42, 3), PaintKit.fill(colors.text))
      ..save()
      ..clipRect(const Rect.fromLTWH(-5, -21, 10, 42));
    for (int i = -4; i < 6; i++) {
      final Path p = Path()
        ..moveTo(-6, i * 9.0)
        ..lineTo(6, i * 9.0 - 6)
        ..lineTo(6, i * 9.0 - 1.5)
        ..lineTo(-6, i * 9.0 + 4.5)
        ..close();
      canvas.drawPath(p, PaintKit.fill(colors.danger));
    }
    canvas
      ..restore()
      ..drawCircle(const Offset(0, -24), 6, PaintKit.glow(colors.trainOrange, 4))
      ..drawCircle(const Offset(0, -24), 3, PaintKit.fill(colors.trainOrange))
      ..drawCircle(const Offset(0, 24), 6, PaintKit.glow(colors.trainOrange, 4))
      ..drawCircle(const Offset(0, 24), 3, PaintKit.fill(colors.trainOrange))
      ..restore();
  }

  void _train(Canvas canvas) {
    final List<TrackPoint> pos = game.carPositions();
    final double hurt = hurtAt == null ? 0 : math.max(0, 1 - (now - hurtAt!) / 1.2);
    final double blink = hurt > 0 ? 0.45 + 0.55 * math.cos(now * 12).abs() : 1;
    paintCouplers(canvas, colors, pos, 4, blink);
    for (int i = 0; i < pos.length; i++) {
      final bool loco = i == 0;
      final double? f = loco ? null : carFlash[i - 1];
      paintCar(
        canvas,
        colors,
        pos[i],
        loco ? colors.loco : colors.train(game.cars[i - 1]),
        loco ? CarKind.loco : CarKind.passenger,
        length: cfg.carLength,
        width: cfg.carWidth,
        alpha: blink,
        flash: f == null ? 0 : math.max(0, 1 - (now - f) / 0.6),
        stripe: loco ? colors.accent : null,
      );
    }
  }

  void _effects(Canvas canvas) {
    for (final ScoreEffect e in game.effects) {
      final double k = (game.time - e.time) / 1.2;
      switch (e.kind) {
        case ScoreEffectKind.points:
          paintFloatingText(
            canvas,
            colors,
            '+${e.points}',
            scoreStyle.copyWith(color: e.color == null ? colors.accent : colors.train(e.color!)),
            Offset(e.x, e.y),
            k,
          );
        case ScoreEffectKind.extraCar:
          paintFloatingText(
            canvas,
            colors,
            extraCarText,
            scoreStyle.copyWith(color: e.color == null ? colors.success : colors.train(e.color!)),
            Offset(e.x, e.y),
            k,
          );
        case ScoreEffectKind.carLeft:
          // the uncoupled extra car stays behind and fades away
          paintCar(
            canvas,
            colors,
            TrackPoint(e.x, e.y, e.angle),
            colors.train(e.color!),
            CarKind.passenger,
            length: cfg.carLength,
            width: cfg.carWidth,
            alpha: math.max(0, 1 - k),
          );
        case ScoreEffectKind.miss:
          paintFloatingText(canvas, colors, '✕', scoreStyle.copyWith(color: colors.danger), Offset(e.x, e.y), k);
        case ScoreEffectKind.poof:
          paintPoof(canvas, Offset(e.x, e.y), colors.accent, k);
        case ScoreEffectKind.extraLife:
          paintFloatingText(
            canvas,
            colors,
            extraLifeText,
            scoreStyle.copyWith(color: colors.danger),
            Offset(e.x, e.y),
            k,
          );
        case ScoreEffectKind.trap:
          paintFloatingText(canvas, colors, trapText, scoreStyle.copyWith(color: colors.danger), Offset(e.x, e.y), k);
        case ScoreEffectKind.shieldSaved:
          paintFloatingText(canvas, colors, shieldText, scoreStyle.copyWith(color: colors.shield), Offset(e.x, e.y), k);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RidePainter oldDelegate) => true;
}
