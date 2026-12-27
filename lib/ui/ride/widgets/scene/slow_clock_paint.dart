import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Slow motion: a small clock at the top of the [stage], between the score and the speedometer, in front of the whole
/// scene, so nothing ever covers it (Nick, 27.12.). Its hand is the time that is left ([left] 1..0), [open] 0..1.
void paintSlowClock(Canvas canvas, Size stage, ArtPalette c, {required double open, required double left}) {
  if (open < 0.02) {
    return;
  }
  const double r = 24;
  final Rect rim = Rect.fromCircle(center: Offset.zero, radius: r);
  Color white(double a) => c.white.withValues(alpha: a * open);
  void hand(double angle, double length, double width) =>
      canvas.line(0, 0, math.sin(angle) * length, -math.cos(angle) * length, white(1), width);
  final Path ticks = Path();
  for (int i = 0; i < 12; i++) {
    final double a = i * math.pi / 6;
    final Offset d = Offset(math.sin(a), -math.cos(a));
    final Offset from = d * (r - 4);
    final Offset to = d * (r - (i % 3 == 0 ? 8 : 6));
    ticks
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  canvas
    ..save()
    ..translate(stage.width * 0.745, 40)
    ..scale(0.7 + 0.3 * open)
    ..disc(0, 0, r + 3.5, c.ink.withValues(alpha: open))
    ..disc(0, 0, r, c.app.hourglass.withValues(alpha: open))
    ..drawCircle(Offset.zero, r, pen(white(0.35), 3))
    ..drawArc(rim, -math.pi / 2, math.pi * 2 * left, false, pen(white(1), 3))
    ..drawPath(ticks, pen(white(0.9), 1.5, cap: StrokeCap.butt));
  hand(math.pi * 2 * left, r * 0.62, 2.4);
  hand(math.pi * 2 * left / 12 + 2, r * 0.4, 3);
  canvas
    ..disc(0, 0, 2.8, c.scene.gold.withValues(alpha: open))
    ..restore();
}
