import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/vec.dart';
import '/ui/shared/widgets/painting/board/board_car_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// A little junction, as in the web prototype's menu: the line splits in two and joins again, the switch is set and
/// a plain train (not a garage locomotive, Nick 8.12.) with three cars rushes through. Each pass takes the other
/// track (the set one has white rails, the other grey). Drawn in a world of [world] units, scaled to fit; [t] is the
/// time in seconds.
class JunctionLoaderPainter extends CustomPainter {
  JunctionLoaderPainter({required this.t, required this.colors});

  static const Size world = Size(312, 120);

  /// World units a second.
  static const double speed = 210;

  /// One pass: from the locomotive coming in on the left to the last car gone on the right, so the track is never
  /// empty for long.
  static const double lap = 400;

  final double t;
  final ArtPalette colors;

  static const List<TrainColor> _cars = [TrainColor.red, TrainColor.blue, TrainColor.yellow];

  /// The height of track [branch] (0 upper, 1 lower) at [x]: straight, a smooth split, apart, a smooth join.
  static double y(double x, int branch) {
    double s(double u) => u * u * (3 - 2 * u);
    final double d = x - 90;
    final double k = d <= 0 || d >= 140
        ? 0
        : d < 45
        ? s(d / 45)
        : d > 95
        ? s((140 - d) / 45)
        : 1;
    return 60 + (branch == 1 ? 1 : -1) * 26 * k;
  }

  static TrackPoint _at(double x, int branch) =>
      TrackPoint(x, y(x, branch), math.atan2(y(x + 1, branch) - y(x - 1, branch), 2));

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = math.min(size.width / world.width, size.height / world.height);
    canvas
      ..save()
      ..translate((size.width - world.width * scale) / 2, (size.height - world.height * scale) / 2)
      ..scale(scale);
    // the train and the track fade out at both ends
    final Rect r = Offset.zero & world;
    canvas.saveLayer(r, Paint());

    final double run = t * speed;
    final int pass = (run / lap).floor();
    final int branch = pass % 2;
    final double head = run % lap;

    for (final int b in [1 - branch, branch]) {
      final Path rails = Path();
      for (final double side in [-4.5, 4.5]) {
        rails.moveTo(0, y(0, b) + side);
        for (double x = 4; x <= world.width; x += 4) {
          rails.lineTo(x, y(x, b) + side);
        }
      }
      if (b == branch) {
        canvas.drawPath(rails, pen(colors.ink, 4.6));
      }
      canvas.drawPath(rails, pen(b == branch ? colors.app.rail : colors.app.railOff, 2.6));
    }

    // the cars behind the locomotive, 25 units apart
    for (int i = _cars.length; i >= 0; i--) {
      final TrackPoint at = _at(head - i * 25, branch);
      canvas
        ..save()
        ..translate(at.x, at.y)
        ..rotate(at.angle);
      if (i > 0) {
        canvas.box(10, -1.6, 6, 3.2, colors.ink);
      }
      paintBoardCar(
        canvas,
        colors,
        i > 0 ? _cars[i - 1] : TrainColor.orange,
        i > 0 ? BoardCar.passenger : BoardCar.loco,
      );
      canvas.restore();
    }

    final Paint fade = Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = LinearGradient(
        colors: [colors.white.withValues(alpha: 0), colors.white, colors.white, colors.white.withValues(alpha: 0)],
        stops: const [0, 0.14, 0.86, 1],
      ).createShader(r);
    canvas
      ..drawRect(r, fade)
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(JunctionLoaderPainter old) => old.t != t || old.colors != colors;
}
