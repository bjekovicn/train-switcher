import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/loco_side_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// A locomotive (and a few cars behind it) from the side, centred: the garage stage, its thumbnails and the Garage
/// button. When [run] the wheels turn, the sleepers slide back and smoke blows back, as if the train was moving (the
/// train itself stays in place).
class LocoViewPainter extends CustomPainter {
  LocoViewPainter({
    required this.loco,
    required this.colors,
    required this.time,
    required this.scale,
    this.cars = 0,
    this.run = false,
    this.bare = false,
  }) : super(repaint: time);

  final Locomotive loco;
  final ArtPalette colors;
  final ValueListenable<double> time;
  final double scale;
  final int cars;
  final bool run;

  /// No track, only the train.
  final bool bare;

  static const double _spacing = 44;
  static const double _firstCar = 44;

  /// How far the middle of a locomotive is ahead of its place on the track.
  static const double _ahead = 9;
  static const List<TrainColor> _cars = [TrainColor.red, TrainColor.blue, TrainColor.green];

  /// How fast the train seems to roll (units a second).
  static const double _speed = 70;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = time.value;
    final double rolled = run ? t * _speed : 0;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(0, bare ? 17 : 15);
    if (!bare) {
      final double half = size.width / scale / 2;
      canvas
        ..box(-half, 0, half * 2, 1.8, colors.scene.trackTop)
        ..box(-half, 1.8, half * 2, 1.4, colors.scene.trackSide);
      for (double x = -half - rolled % 11; x < half; x += 11) {
        canvas.box(x, 3.2, 5.5, 2.4, colors.app.sleeper, 0.8);
      }
    }
    // the whole train is centred
    canvas.translate(cars == 0 ? -_ahead : (_firstCar + (cars - 1) * _spacing) / 2, 0);
    final double bob = run ? math.sin(t * 13) * 0.3 : 0;
    if (run && loco.smokes) {
      final Offset chimney = locoChimney(loco);
      for (int k = 0; k < 7; k++) {
        final double a = (t / 1.5 + k / 7) % 1;
        canvas.disc(
          chimney.dx - a * 74,
          chimney.dy - a * 15 - noise(k) * 4,
          2.4 + a * 7,
          colors.scene.smoke.withValues(alpha: 0.5 * (1 - a)),
        );
      }
    }
    for (int i = cars; i >= 1; i--) {
      final double x = -_firstCar - (i - 1) * _spacing;
      paintCoupling(
        canvas,
        colors,
        Offset(x + _spacing - couplerReach, -couplerHeight),
        Offset(x + couplerReach, -couplerHeight),
      );
      canvas
        ..save()
        ..translate(x, 0);
      paintSideCar(canvas, colors, _cars[(i - 1) % 3], x: rolled, bob: run ? math.sin(t * 13 + i * 2) * 0.3 : 0);
      canvas.restore();
    }
    paintSideLoco(canvas, colors, loco, x: rolled, bob: bob);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LocoViewPainter old) =>
      old.loco != loco || old.run != run || old.cars != cars || old.scale != scale || old.colors != colors;
}
