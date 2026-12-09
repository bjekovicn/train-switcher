import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '/app/common/domain/vec.dart';
import '/app/garage/domain/locomotive.dart';
import '/core/theme/app_colors.dart';
import '/core/theme/loco_colors.dart';
import '/ui/shared/widgets/painting/loco_paint.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/train_paint.dart';

/// A locomotive (and a few cars behind it) on a short straight track, centred: the garage stage, its thumbnails,
/// the Garage button and the loading indicator. When [run] the sleepers slide back and smoke blows back, as if the
/// train was moving (the train itself stays in place).
class LocoViewPainter extends CustomPainter {
  LocoViewPainter({
    required this.loco,
    required this.colors,
    required this.locoColors,
    required this.time,
    required this.scale,
    this.cars = 0,
    this.run = false,
    this.lights,
    this.bare = false,
  }) : super(repaint: time);

  final Locomotive loco;
  final AppColors colors;
  final LocoColors locoColors;
  final ValueListenable<double> time;
  final double scale;
  final int cars;
  final bool run;

  /// Night lights (0..1); null = they slowly come and go.
  final double? lights;

  /// No track, only the train.
  final bool bare;

  static const double _l = 42;
  static const double _w = 28;
  static const double _sp = 48;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = time.value;
    final LocoColors livery = locoColors;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale);
    final double span = size.width / scale;
    if (!bare) {
      canvas.drawRect(Rect.fromLTWH(-span / 2, -18, span, 36), PaintKit.fill(colors.ballast));
      final double off = run ? (t * 60) % 14 : 0;
      final Paint sleeper = PaintKit.fill(colors.rideSleeper);
      for (double x = -span / 2 - 14 - off; x < span / 2 + 14; x += 14) {
        canvas.drawRect(Rect.fromLTWH(x, -15, 5, 30), sleeper);
      }
      final Paint rail = PaintKit.fill(colors.rail);
      canvas
        ..drawRect(Rect.fromLTWH(-span / 2, -9.5, span, 2.4), rail)
        ..drawRect(Rect.fromLTWH(-span / 2, 7.1, span, 2.4), rail);
    }
    // the whole train is centred
    canvas.translate(cars * _sp / 2, 0);
    // Soko's red, blue, white borders go on cars of other colours, so each one shows
    final List<Color> cols = loco == Locomotive.soko
        ? [colors.trainBlue, colors.trainGreen, colors.trainRed]
        : [colors.trainRed, colors.trainBlue, colors.trainGreen];
    for (int i = cars; i >= 1; i--) {
      final double x = -i * _sp;
      canvas.drawRect(Rect.fromLTWH(x + _l / 2 - 1, -1.5, _sp - _l + 2, 3), PaintKit.fill(colors.couplerSteel));
      paintCar(
        canvas,
        colors,
        TrackPoint(x, 0, 0),
        cols[(i - 1) % 3],
        CarKind.passenger,
        length: _l,
        width: _w,
        trim: locoTrim(locoColors, loco, i - 1),
        boldTrim: locoBoldTrim(loco),
      );
    }
    if (loco == Locomotive.classic) {
      paintCar(
        canvas,
        colors,
        const TrackPoint(0, 0, 0),
        colors.loco,
        CarKind.loco,
        length: _l,
        width: _w,
        stripe: colors.accent,
      );
    } else {
      paintLocoShadow(canvas, colors, locoColors, length: _l + locoExtra, width: _w);
      canvas
        ..save()
        ..translate(locoExtra / 2, 0);
      paintLoco(
        canvas,
        colors,
        locoColors,
        loco,
        length: _l + locoExtra,
        width: _w,
        t: t,
        lights: lights ?? 0.5 + 0.5 * math.sin(t * 0.6),
      );
      canvas.restore();
    }
    if (run && loco.smokes) {
      // puffs blow back as if the train was moving
      final bool dark = loco == Locomotive.diesel || loco == Locomotive.usa;
      final double x0 = switch (loco) {
        Locomotive.steam => 16,
        Locomotive.diesel => 10,
        Locomotive.streamliner => 14,
        _ => 13,
      };
      for (int k = 0; k < 8; k++) {
        final double a = ((t / 1.4) + k / 8) % 1;
        final double wob = math.sin(k * 12.9898) * 3;
        final Color col = dark
            ? livery.smokeDark.withValues(alpha: 0.45 * (1 - a))
            : livery.smokeLight.withValues(alpha: 0.6 * (1 - a));
        canvas.drawCircle(Offset(x0 - a * 70, wob * a - (5 + k % 3 * 2) * a * 2), 3 + a * 9, Paint()..color = col);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LocoViewPainter old) =>
      old.loco != loco || old.run != run || old.cars != cars || old.scale != scale || old.lights != lights;
}
