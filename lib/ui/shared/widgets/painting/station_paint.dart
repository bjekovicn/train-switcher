import 'dart:math' as math;
import 'dart:ui';

import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// Station hall with a clock and an arched entrance. [at] is the hall centre (top of the walls).
void paintStationHall(
  Canvas canvas,
  AppColors colors,
  Offset at,
  Color color,
  double scale, {
  double flash = 0,
  double alpha = 1,
}) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(scale, scale);
  if (flash > 0) {
    canvas.drawCircle(const Offset(0, 10), 34 + (1 - flash) * 14, PaintKit.fill(color, alpha * flash * 0.35));
  }
  final bool dark = PaintKit.isDark(color);
  final Paint outline = PaintKit.stroke(colors.outline, 2, alpha);
  canvas.drawRRect(PaintKit.rr(-24, -6, 48, 40, 6), PaintKit.fill(color, alpha));
  if (dark) {
    canvas.drawRRect(PaintKit.rr(-24, -6, 48, 40, 6), outline);
  }
  final Paint win = PaintKit.fill(colors.windowLight, alpha);
  canvas
    ..drawRRect(PaintKit.rr(-19, 6, 6, 9, 2), win)
    ..drawRRect(PaintKit.rr(13, 6, 6, 9, 2), win);
  final Path arch = Path()
    ..moveTo(-10, 34)
    ..lineTo(-10, 10)
    ..arcTo(const Rect.fromLTWH(-10, 0, 20, 20), math.pi, math.pi, false)
    ..lineTo(10, 34)
    ..close();
  canvas.drawPath(arch, PaintKit.fill(dark ? colors.darkHall : PaintKit.shade(colors, color, -0.6), alpha));
  canvas.drawRRect(
    PaintKit.rr(-28, -13, 56, 10, 4),
    PaintKit.fill(dark ? colors.darkRoof : PaintKit.shade(colors, color, -0.3), alpha),
  );
  if (dark) {
    canvas.drawRRect(PaintKit.rr(-28, -13, 56, 10, 4), outline);
  }
  canvas.drawCircle(const Offset(0, -8), 6.5, PaintKit.fill(colors.text, alpha));
  final Paint hand = PaintKit.stroke(PaintKit.shade(colors, color, -0.6), 1.4, alpha);
  canvas
    ..drawLine(const Offset(0, -8), const Offset(0, -12), hand)
    ..drawLine(const Offset(0, -8), const Offset(3, -7), hand)
    ..restore();
}
