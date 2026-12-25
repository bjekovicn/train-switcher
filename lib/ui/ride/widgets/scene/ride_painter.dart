import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/railway/domain/logic/score_effect.dart';
import '/app/railway/domain/logic/vec.dart';
import '/app/ride/domain/logic/ride_config.dart';
import '/app/ride/domain/logic/ride_game.dart';
import '/core/theme/app_colors.dart';
import '/core/theme/loco_colors.dart';
import '/ui/ride/widgets/scene/smoke_trail.dart';
import '/ui/shared/extensions/train_color_values.dart';
import '/ui/shared/widgets/painting/effect_paint.dart';
import '/ui/shared/widgets/painting/gift_icon_paint.dart';
import '/ui/shared/widgets/painting/lever_paint.dart';
import '/ui/shared/widgets/painting/loco_paint.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/station_paint.dart';
import '/ui/shared/widgets/painting/train_paint.dart';

/// Draws the ride mode: the camera follows your train, the hills move slower than the track.
class RidePainter extends CustomPainter {
  RidePainter({
    required this.game,
    required this.colors,
    required this.locoColors,
    required this.loco,
    required this.smoke,
    required this.scoreStyle,
    required this.extraCarText,
    required this.extraLifeText,
    required this.trapText,
    required this.shieldText,
    required this.lastFlip,
    required this.carFlash,
    required this.served,
    required this.hurtAt,
    required super.repaint,
  });

  final RideGame game;
  final AppColors colors;
  final LocoColors locoColors;

  /// The garage locomotive that pulls the train, and its smoke.
  final Locomotive loco;
  final SmokeTrail smoke;
  final TextStyle scoreStyle;
  final String extraCarText;
  final String extraLifeText;
  final String trapText;
  final String shieldText;

  /// Game time used for every animation here, read when the frame is painted. It must never be a value passed in
  /// when the painter was built: the painter lives until the next state change while the game runs on, so a stored
  /// time lagged behind (seconds at a time), and an animation started after it ran backwards. A roadworks barrier
  /// that appeared then was scaled by a huge negative factor and covered half the screen with red and white.
  double get now => game.time;

  /// Junction index, game time and lever position before the last tap.
  final (int, double, int)? Function() lastFlip;
  final Map<int, double> carFlash;
  final Map<int, double> served;
  final double? Function() hurtAt;

  RideConfig get cfg => game.cfg;

  /// Colour of the near hills and the plain this frame (set by the background, used by the rivers).
  late Color _nearHill;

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
          _lift(canvas, j, ((now - j.revealT!) / 0.6).clamp(0.0, 1.0));
        } else {
          _barrier(canvas, Offset(bx, game.armY(j, j.closed!, bx)), ((now - j.revealT!) / 0.35).clamp(0.0, 1.0));
        }
      }
    }
    _gifts(canvas);
    _tunnels(canvas, camX - _overscan, size.width + 2 * _overscan);
    _rocketGlow(canvas);
    _magnetFx(canvas);
    _shieldBubble(canvas); // under the train, so the cars stay sharp inside the field
    _train(canvas);
    _extraCarRing(canvas);
    if (act != null && !inTunnel) {
      final (int, double, int)? flip = lastFlip();
      final (int, double, int)? f = flip != null && flip.$1 == act.index ? flip : null;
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

  // Shield: an energy capsule that hugs the train along the curve, with a bright rim, a faint
  // honeycomb, a light sweep from the back to the front and a brighter bow at the locomotive. It
  // swells a little when taken and flickers in its last second, then it is gone.
  void _shieldBubble(Canvas canvas) {
    final double fade = _fade(game.shield, game.shieldLeft, game.shieldFrom, 0.3);
    if (fade <= 0) {
      return;
    }
    final double a = fade * (game.shieldLeft < 1.2 ? 0.4 + 0.6 * math.cos(now * 10).abs() : 1);
    final double grow = math.min(1, (game.time - game.shieldFrom) / 0.35);
    final double r = 24 * (1 + 0.25 * (1 - grow) * (1 - grow));
    final List<TrackPoint> pos = game.carPositions();
    final double hl = cfg.carLength / 2 + 9;
    final TrackPoint h = pos.first;
    final TrackPoint t = pos.last;
    final List<Offset> pts = [
      Offset(h.x + math.cos(h.angle) * hl, h.y + math.sin(h.angle) * hl),
      for (final TrackPoint p in pos) Offset(p.x, p.y),
      Offset(t.x - math.cos(t.angle) * hl, t.y - math.sin(t.angle) * hl),
    ];
    final Path line = Path()..addPolygon(pts, false);
    final Rect box = line.getBounds().inflate(r + 6);
    Paint band(Color c, double width, [double alpha = 1]) => PaintKit.stroke(c, width, alpha);
    canvas
      ..drawPath(
        line,
        PaintKit.glow(colors.shield.withValues(alpha: 0.7 * a), 7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * r + 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..saveLayer(box, Paint()..color = colors.light.withValues(alpha: a))
      // the rim, then the inside over it
      ..drawPath(line, band(colors.shieldLight, 2 * r + 3, 0.95))
      ..drawPath(line, band(colors.shield, 2 * r - 1, 0.32)..blendMode = BlendMode.src);
    // honeycomb and the light sweep stay inside the capsule
    const double hs = 7;
    final double hw = hs * math.sqrt(3);
    final double off = (game.time * 18) % hw;
    final Path hex = Path();
    int row = 0;
    for (double y = box.top - hs; y < box.bottom + hs; y += hs * 1.5, row++) {
      for (double x = box.left - hw - off + (row.isOdd ? hw / 2 : 0); x < box.right + hw; x += hw) {
        hex.addPolygon([
          for (int k = 0; k < 6; k++)
            Offset(x + hs * math.cos(math.pi / 6 + k * math.pi / 3), y + hs * math.sin(math.pi / 6 + k * math.pi / 3)),
        ], true);
      }
    }
    canvas.drawPath(hex, PaintKit.stroke(colors.shieldLight, 1.2, 0.5)..blendMode = BlendMode.srcATop);
    final double sx = box.left + ((game.time * 1.1) % 1.6) * box.width - 0.3 * box.width;
    canvas
      ..drawRect(
        box,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = LinearGradient(
            colors: [
              colors.light.withValues(alpha: 0),
              colors.light.withValues(alpha: 0.45),
              colors.light.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTRB(sx - 40, box.top, sx + 40, box.bottom)),
      )
      ..drawCircle(
        pts.first,
        r + 6,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = RadialGradient(
            colors: [colors.shieldLight.withValues(alpha: 0.55), colors.shieldLight.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: pts.first, radius: r + 6)),
      )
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
      final double k = g.taken ? math.max(0.0, (now - g.takenT!) / 0.4) : 0;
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
      paintGiftIcon(canvas, colors, g.kind, a);
      canvas.restore();
    }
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
    _nearHill = nearHill;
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
    final Paint edge = PaintKit.stroke(colors.ballastEdge, 37);
    final Paint bed = PaintKit.stroke(colors.ballast, 33);
    for (final Paint p in [edge, bed]) {
      for (final (List<Offset> pts, bool _) in paths) {
        canvas.drawPath(PaintKit.offsetPath(pts, 0), p);
      }
    }
    final Paint sleeper = PaintKit.fill(colors.rideSleeper);
    for (final (List<Offset> pts, bool _) in paths) {
      // a straight piece starts at the moving screen edge: its first sleeper snaps to the world grid
      final double start = pts.length == 2 && pts[0].dy == pts[1].dy ? (15 - pts[0].dx % 15) % 15 : 0;
      PaintKit.sleepers(canvas, pts, sleeper, 13, 5, 15, start);
    }
    for (final bool pass in [false, true]) {
      for (final (List<Offset> pts, bool on) in paths) {
        if (on == pass) {
          PaintKit.rails(canvas, pts, colors.railEdge, 7, 6);
          PaintKit.rails(canvas, pts, on ? colors.rail : colors.rideRailOff, 7, 3.6);
        }
      }
    }
  }

  void _stations(Canvas canvas) {
    for (final Junction j in game.junctions) {
      final double sx = j.split + j.length * cfg.stationAt;
      final double scale = switch (j.arms) {
        2 => 0.95,
        3 => 0.8,
        _ => 0.68,
      };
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
            final Offset from = Offset(sx + 36, py);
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
          _people(canvas, Offset(sx + 36, py), j.waiting[a], col, now + j.index * 0.7 + a);
        }
      }
    }
  }

  // Rivers: a band of water across the screen; every track over it gets a little bridge.
  void _rivers(Canvas canvas, double camX, double width) {
    for (final Junction j in game.junctions) {
      final double? rx = j.river;
      if (rx != null && rx > camX - 110 && rx < camX + width + 110) {
        _riverBand(canvas, rx, cfg.trackY - 22, cfg.trackY + 22);
        _deck(canvas, Offset(rx, cfg.trackY), 0);
      }
      if (j.drawbridge) {
        final double x = game.barrierX(j);
        if (x < camX - 110 || x > camX + width + 110) {
          continue;
        }
        final List<double> ys = [for (int a = 0; a < j.arms; a++) game.armY(j, a, x)];
        _riverBand(canvas, x, ys.reduce(math.min) - 22, ys.reduce(math.max) + 22);
        for (int a = 0; a < j.arms; a++) {
          final double ang = math.atan2(game.armY(j, a, x + 0.5) - game.armY(j, a, x - 0.5), 1);
          _deck(canvas, Offset(x, ys[a]), ang);
        }
      }
    }
  }

  static double _smooth01(double v) {
    final double c = v.clamp(0.0, 1.0);
    return c * c * (3 - 2 * c);
  }

  // Centre x and width of a river at height y: it winds above and below the tracks and runs straight
  // between [yTop] and [yBot], under the bridges. Narrow at the spring [ys], a little wider downstream.
  (double, double) _riverAt(double x, double yTop, double yBot, double ys, double y) {
    final double w = cfg.riverWidth;
    final double seed = _hash(x.roundToDouble());
    double m = 0;
    double ww = w;
    if (y < yTop) {
      final double d = yTop - y;
      m = (10 + 8 * seed) * math.sin(d * 0.06) * _smooth01(d / 30) * (seed < 0.5 ? 1 : -1);
      ww = w * (0.45 + 0.55 * _smooth01((y - ys) / 60));
    } else if (y > yBot) {
      final double d = y - yBot;
      m = (16 + 12 * seed) * math.sin(d * 0.035 + 0.4) * _smooth01(d / 30) * (seed < 0.5 ? -1 : 1);
      ww = w * (1 + 0.25 * _smooth01(d / 120));
    }
    return (x + m, ww);
  }

  // A river (Nick, 3.12.): it springs from a little hill at the foot of the slope (drawn with the
  // track, so it never slides against the background), winds down, runs straight under every track it
  // crosses and flows off the bottom of the screen.
  void _riverBand(Canvas canvas, double x, double yTop, double yBot) {
    final double w = cfg.riverWidth;
    final double ys = (yTop - 46).clamp(132.0, 176.0);
    const double bottom = 400 + _overscan;
    final List<Offset> left = [];
    final List<Offset> right = [];
    for (double y = ys; y <= bottom; y += 6) {
      final (double cx, double ww) = _riverAt(x, yTop, yBot, ys, y);
      left.add(Offset(cx - ww / 2 + math.sin(y * 0.05 + x * 0.01) * 2.5, y));
      right.add(Offset(cx + ww / 2 + math.sin(y * 0.05 + x * 0.01 + 1.3) * 2.5, y));
    }
    Path band(double grow) => Path()
      ..addPolygon([
        for (final Offset p in left) p.translate(-grow, 0),
        for (final Offset p in right.reversed) p.translate(grow, 0),
      ], true);
    // the hill it comes out of: lighter on top, melting into the plain below
    final Path hill = Path()
      ..moveTo(x - 100, ys + 24)
      ..cubicTo(x - 55, ys - 38, x + 45, ys - 44, x + 105, ys + 24)
      ..close();
    canvas
      ..drawPath(
        hill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [PaintKit.shade(colors, _nearHill, 0.08), _nearHill],
          ).createShader(Rect.fromLTRB(x - 100, ys - 34, x + 105, ys + 24)),
      )
      // banks a shade darker, then the water
      ..drawPath(band(3), PaintKit.fill(PaintKit.shade(colors, _nearHill, -0.25)))
      ..drawPath(band(0), PaintKit.fill(colors.water))
      // the spring: a dark mouth with rocks
      ..drawArc(
        Rect.fromCenter(center: Offset(x, ys + 2), width: w * 0.68, height: 14),
        math.pi,
        math.pi,
        true,
        PaintKit.fill(PaintKit.shade(colors, _nearHill, -0.45)),
      );
    for (final (double dx, double dy, double r) in [
      (-w * 0.36, 4.0, 4.5),
      (w * 0.38, 5.0, 4.0),
      (-w * 0.22, 9.0, 3.0),
      (w * 0.26, 10.0, 3.2),
    ]) {
      canvas.drawCircle(Offset(x + dx, ys + dy), r, PaintKit.fill(colors.rock));
    }
    // ripples drift downstream along the bends
    final Paint ripple = PaintKit.stroke(colors.waterLight, 1.6, 0.5);
    final double span = bottom - ys;
    for (int k = 0; k < 9; k++) {
      final double y = ys + 14 + (k * 61 + now * 26) % span;
      final double c = _riverAt(x, yTop, yBot, ys, y).$1;
      canvas.drawPath(
        Path()
          ..moveTo(c - 6, y)
          ..quadraticBezierTo(c, y - 3, c + 6, y),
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
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(1.3)
      ..translate(-at.dx, -at.dy);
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
    canvas.restore();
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
    // it gets dark and light again over a fifth of a second at any speed (at least 50 units)
    final double fade = math.max(50, game.speed * 0.2);
    final double a = [
      1.0,
      (game.headX - t.$1 + 10) / fade,
      (t.$2 + 40 - game.headX) / fade,
    ].reduce(math.min).clamp(0, 1);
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
    final double? hurtTime = hurtAt();
    final double hurt = hurtTime == null ? 0 : math.max(0, 1 - (now - hurtTime) / 1.2);
    final double blink = hurt > 0 ? 0.45 + 0.55 * math.cos(now * 12).abs() : 1;
    // the night express's windows light up at night and in tunnels
    final double lights = math.max(
      (1 - (game.dayPhase - 0.5).abs() / 0.22).clamp(0.0, 1.0),
      game.tunnelAt(game.headX) != null ? 1.0 : 0.0,
    );
    final Color? trim = locoTrim(locoColors, loco);
    _couplings(canvas, pos, blink);
    for (int i = 0; i < pos.length; i++) {
      final bool head = i == 0;
      _buffers(canvas, pos[i], front: i > 0, rear: i < pos.length - 1, alpha: blink);
      if (head && loco != Locomotive.classic) {
        final TrackPoint p = pos[i];
        canvas
          ..save()
          ..translate(p.x, p.y)
          ..rotate(p.angle);
        paintLocoShadow(
          canvas,
          colors,
          locoColors,
          length: cfg.carLength + locoExtra,
          width: cfg.carWidth,
          alpha: blink,
        );
        canvas.translate(locoExtra / 2, 0);
        paintLoco(
          canvas,
          colors,
          locoColors,
          loco,
          length: cfg.carLength + locoExtra,
          width: cfg.carWidth,
          t: now,
          lights: lights,
          alpha: blink,
        );
        canvas.restore();
        continue;
      }
      final double? f = head ? null : carFlash[i - 1];
      paintCar(
        canvas,
        colors,
        pos[i],
        head ? colors.loco : colors.train(game.cars[i - 1]),
        head ? CarKind.loco : CarKind.passenger,
        length: cfg.carLength,
        width: cfg.carWidth,
        alpha: blink,
        flash: f == null ? 0 : math.max(0, 1 - (now - f) / 0.6),
        stripe: head ? colors.accent : null,
        trim: head ? null : trim,
      );
    }
    // smoke over the cars it blows back onto
    smoke
      ..step(loco, now, pos.first.x, pos.first.y, pos.first.angle)
      ..paint(canvas, locoColors, now);
  }

  // Couplings: a steel drawbar with a hook pin in the middle joins every car to the one in front.
  void _couplings(Canvas canvas, List<TrackPoint> pos, double alpha) {
    final double reach = cfg.carLength / 2 - 4;
    for (int i = 1; i < pos.length; i++) {
      final TrackPoint f = pos[i - 1];
      final TrackPoint r = pos[i];
      final Offset a = Offset(f.x - math.cos(f.angle) * reach, f.y - math.sin(f.angle) * reach);
      final Offset b = Offset(r.x + math.cos(r.angle) * reach, r.y + math.sin(r.angle) * reach);
      final Offset mid = (a + b) / 2;
      canvas
        ..drawLine(a, b, PaintKit.stroke(colors.coupler, 6, alpha))
        ..drawLine(a, b, PaintKit.stroke(colors.couplerSteel, 3, alpha))
        ..drawCircle(mid, 3.4, PaintKit.fill(colors.coupler, alpha))
        ..drawCircle(mid, 1.9, PaintKit.fill(colors.couplerPin, alpha));
    }
  }

  // Buffers: two round steel pads at each coupled end of a car, peeking out of the body (drawn under it).
  void _buffers(Canvas canvas, TrackPoint p, {required bool front, required bool rear, required double alpha}) {
    final double hl = cfg.carLength / 2;
    final double y = cfg.carWidth / 2 * 0.52;
    canvas
      ..save()
      ..translate(p.x, p.y)
      ..rotate(p.angle);
    for (final (bool on, double e) in [(front, hl), (rear, -hl)]) {
      if (!on) {
        continue;
      }
      for (final double side in const [-1, 1]) {
        canvas
          ..drawRRect(
            PaintKit.rr(e > 0 ? e - 3 : e - 2.5, side * y - 3, 5.5, 6, 2),
            PaintKit.fill(colors.coupler, alpha),
          )
          ..drawRRect(
            PaintKit.rr(e > 0 ? e - 1 : e - 1.5, side * y - 2, 2.5, 4, 1),
            PaintKit.fill(colors.couplerSteel, alpha),
          );
      }
    }
    canvas.restore();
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
