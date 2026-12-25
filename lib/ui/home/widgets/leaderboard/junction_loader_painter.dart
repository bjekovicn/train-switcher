import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/railway/domain/logic/vec.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/train_paint.dart';

/// A little junction, as in the web prototype's menu: the line splits in two and joins again, the switch is set and
/// a plain train (not a garage locomotive, Nick 8.12.) with three cars rushes through. Each pass takes the other
/// track (the set one has white rails, the other grey). Drawn in a world of [world] units, scaled to fit; [t] is the
/// time in seconds.
class JunctionLoaderPainter extends CustomPainter {
  JunctionLoaderPainter({required this.t, required this.colors});

  static const Size world = Size(312, 120);

  /// World units a second.
  static const double speed = 120;

  /// One pass, from far left to far right.
  static const double lap = 520;

  final double t;
  final AppColors colors;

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
    final double head = run % lap - 100;

    for (final int b in [1 - branch, branch]) {
      final Paint p = PaintKit.stroke(b == branch ? colors.rail : colors.railOff, 2.4);
      for (final double side in [-4.5, 4.5]) {
        final Path path = Path()..moveTo(0, y(0, b) + side);
        for (double x = 4; x <= world.width; x += 4) {
          path.lineTo(x, y(x, b) + side);
        }
        canvas.drawPath(path, p);
      }
    }

    // the cars behind the locomotive, 22 units apart, each the game's car at 0.45
    const double s = 0.45;
    final List<Color> cars = [colors.trainRed, colors.trainBlue, colors.trainYellow];
    for (int i = cars.length; i >= 0; i--) {
      final TrackPoint at = _at(head - i * 22, branch);
      canvas
        ..save()
        ..translate(at.x, at.y)
        ..rotate(at.angle)
        ..scale(s);
      if (i > 0) {
        canvas.drawRect(const Rect.fromLTWH(20, -1.5, 8, 3), PaintKit.fill(colors.couplerSteel));
        paintCar(canvas, colors, const TrackPoint(0, 0, 0), cars[i - 1], CarKind.passenger, length: 42, width: 28);
      } else {
        paintCar(
          canvas,
          colors,
          const TrackPoint(0, 0, 0),
          colors.loco,
          CarKind.loco,
          length: 42,
          width: 28,
          stripe: colors.accent,
        );
      }
      canvas.restore();
    }

    final Paint fade = Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = LinearGradient(
        colors: [colors.rail.withValues(alpha: 0), colors.rail, colors.rail, colors.rail.withValues(alpha: 0)],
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
