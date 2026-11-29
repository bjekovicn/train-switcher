import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/common/domain/score_effect.dart';
import '/app/common/domain/vec.dart';
import '/app/ride/domain/ride_config.dart';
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
    required this.detourText,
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
  final String detourText;

  /// Game time used for every animation here.
  final double now;

  /// Junction index, game time and lever position before the last tap.
  final (int, double, int)? lastFlip;
  final Map<int, double> carFlash;
  final Map<int, double> served;
  final double? hurtAt;

  RideConfig get cfg => game.cfg;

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
    _tracks(canvas, camX, size.width);
    _stations(canvas);
    final Junction? act = game.active;
    for (final Junction j in game.junctions) {
      final double sx = j.split - cfg.signLead;
      if (sx > camX - 60 && sx < camX + size.width + 60) {
        _sign(canvas, j, j == act);
      }
      if (j.revealed && j.closed != null && !j.hit) {
        final double bx = j.split + cfg.barrierAt;
        _barrier(canvas, Offset(bx, game.armY(j, j.closed!, bx)), math.min(1, (now - j.revealT!) / 0.35));
      }
    }
    _train(canvas);
    if (act != null) {
      final (int, double, int)? f = lastFlip != null && lastFlip!.$1 == act.index ? lastFlip : null;
      final double? age = f == null ? null : now - f.$2;
      final double pulse = age == null ? 0 : math.max(0, 1 - age / 0.35);
      paintLever(canvas, colors, Offset(act.split - 34, cfg.trackY + 40), leverAngle(act.lever, act.arms, age, f?.$3));
      final double off = act.offsets[act.lever];
      paintSwitchDisc(canvas, colors, Offset(act.split, cfg.trackY), math.atan2(off, 110) * 0.9, pulse, radius: 15);
    }
    _effects(canvas);
    canvas.restore();
  }

  void _background(Canvas canvas, Size size, double camX) {
    canvas.drawRect(Offset.zero & size, PaintKit.fill(colors.background));
    void layer(double k, double base, double a1, double f1, double a2, double f2, Color c) {
      final Path p = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width + 8; x += 8) {
        final double wx = x + camX * k;
        p.lineTo(x, base + a1 * math.sin(wx * f1) + a2 * math.sin(wx * f2 + 1.7));
      }
      p
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(p, PaintKit.fill(c));
    }

    layer(0.15, 112, 16, 0.009, 9, 0.023, colors.hillFar);
    layer(0.4, 146, 12, 0.013, 7, 0.031, colors.hillNear);
    // trees at track speed, outside the track area and away from stations
    const double cell = 46;
    final int k0 = ((camX - 40) / cell).floor();
    final int k1 = ((camX + size.width + 40) / cell).ceil();
    for (int k = k0; k <= k1; k++) {
      if (_hash(k.toDouble()) > 0.6) {
        continue;
      }
      final double wx = k * cell + _hash(k + 0.5) * 30;
      final bool top = _hash(k + 0.25) < 0.5;
      final bool nearJunction = game.junctions.any((j) => wx > j.split - 40 && wx < j.join + 40);
      if (nearJunction) {
        continue;
      }
      final double y = top ? cfg.trackY - 98 - _hash(k + 0.75) * 22 : cfg.trackY + 142 + _hash(k + 0.75) * 14;
      final double r = 7 + _hash(k + 0.9) * 5;
      final double x = wx - camX;
      canvas
        ..drawOval(
          Rect.fromCenter(center: Offset(x + 3, y + r * 0.9), width: r * 2.2, height: r * 0.8),
          PaintKit.fill(colors.shade, 0.25),
        )
        ..drawRect(Rect.fromLTWH(x - 1.5, y, 3, r * 0.9), PaintKit.fill(colors.trunk))
        ..drawCircle(Offset(x - r * 0.45, y - r * 0.1), r * 0.7, PaintKit.fill(colors.tree))
        ..drawCircle(Offset(x + r * 0.45, y - r * 0.1), r * 0.7, PaintKit.fill(colors.tree))
        ..drawCircle(Offset(x, y - r * 0.55), r * 0.8, PaintKit.fill(colors.tree))
        ..drawCircle(Offset(x - r * 0.25, y - r * 0.8), r * 0.35, PaintKit.fill(colors.treeLight));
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
    final Paint sleeper = PaintKit.fill(colors.sleeper);
    for (final (List<Offset> pts, bool _) in paths) {
      PaintKit.sleepers(canvas, pts, sleeper, 11, 3.6, 13);
    }
    for (final bool pass in [false, true]) {
      for (final (List<Offset> pts, bool on) in paths) {
        if (on == pass) {
          PaintKit.rails(canvas, pts, on ? colors.rail : colors.railOff, 6, 2.6);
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
      }
    }
  }

  void _sign(Canvas canvas, Junction j, bool isActive) {
    final double x = j.split - cfg.signLead;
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
            scoreStyle.copyWith(color: colors.train(e.color!)),
            Offset(e.x, e.y),
            k,
          );
        case ScoreEffectKind.detour:
          paintFloatingText(
            canvas,
            colors,
            detourText,
            scoreStyle.copyWith(color: colors.textMuted),
            Offset(e.x, e.y),
            k,
          );
        case ScoreEffectKind.miss:
          paintFloatingText(canvas, colors, '✕', scoreStyle.copyWith(color: colors.danger), Offset(e.x, e.y), k);
        case ScoreEffectKind.poof:
          paintPoof(canvas, Offset(e.x, e.y), colors.accent, k);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RidePainter oldDelegate) => true;
}
