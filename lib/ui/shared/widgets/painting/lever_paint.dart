import 'dart:math' as math;
import 'dart:ui';

import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// Lever angle for position [pos] of [count] (0 = top way), swinging over after a tap.
double leverAngle(int pos, int count, double? flipAge, int? fromPos) {
  double angleOf(int p) => count <= 1 ? 0 : -0.55 + 1.1 * p / (count - 1);
  final double target = angleOf(pos);
  if (flipAge == null || fromPos == null) {
    return target;
  }
  final double k = math.min(1, flipAge / 0.14);
  final double from = angleOf(fromPos);
  return from + (target - from) * (k * (2 - k));
}

/// Lever next to a switch: base, half-ring pivot, rod with a yellow knob. Tilted back for the
/// upper way and forward for the lower way. [at] is the centre of its base plate.
void paintLever(Canvas canvas, AppColors colors, Offset at, double angle) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..drawRRect(PaintKit.rr(-17, -19, 34, 32, 9), PaintKit.fill(colors.panel, 0.92))
    ..drawRRect(PaintKit.rr(-17, -19, 34, 32, 9), PaintKit.stroke(colors.line, 1.5))
    ..save()
    ..translate(0, 4)
    ..rotate(angle)
    ..drawLine(Offset.zero, const Offset(0, -14), PaintKit.stroke(colors.leverRod, 2.6))
    ..drawRRect(PaintKit.rr(-3.2, -21, 6.4, 9, 3.2), PaintKit.fill(colors.accent))
    ..restore();
  final Path ring = Path()
    ..moveTo(-6, 5)
    ..arcTo(const Rect.fromLTWH(-6, -1, 12, 12), math.pi, math.pi, false)
    ..close();
  final Path hole = Path()
    ..moveTo(-2.6, 5)
    ..arcTo(const Rect.fromLTWH(-2.6, 2.4, 5.2, 5.2), math.pi, math.pi, false)
    ..close();
  canvas
    ..drawPath(ring, PaintKit.fill(colors.leverBase))
    ..drawPath(hole, PaintKit.fill(colors.panel))
    ..drawRRect(PaintKit.rr(-8, 5, 16, 3.4, 1.5), PaintKit.fill(colors.leverBase))
    ..drawRRect(PaintKit.rr(-11, 8.6, 22, 3.4, 1.5), PaintKit.fill(colors.leverBase))
    ..restore();
}

/// White disc with an arrow on a switch, pointing the way trains will go.
void paintSwitchDisc(
  Canvas canvas,
  AppColors colors,
  Offset at,
  double angle,
  double pulse, {
  double radius = 17,
  double alpha = 1,
}) {
  canvas
    ..save()
    ..translate(at.dx, at.dy);
  if (pulse > 0) {
    canvas.drawCircle(Offset.zero, radius + 4 + (1 - pulse) * 10, PaintKit.stroke(colors.accent, 3, pulse));
  }
  canvas
    ..drawCircle(const Offset(0, 2), radius, PaintKit.glow(colors.shade.withValues(alpha: 0.35 * alpha), 3))
    ..drawCircle(Offset.zero, radius, PaintKit.fill(colors.text, alpha))
    ..rotate(angle);
  final double s = radius / 17;
  canvas.drawLine(Offset(-8 * s, 0), Offset(5 * s, 0), PaintKit.stroke(colors.ink, 3.2 * s, alpha));
  final Path head = Path()
    ..moveTo(10 * s, 0)
    ..lineTo(2 * s, -6.5 * s)
    ..lineTo(2 * s, 6.5 * s)
    ..close();
  canvas
    ..drawPath(head, PaintKit.fill(colors.ink, alpha))
    ..restore();
}
