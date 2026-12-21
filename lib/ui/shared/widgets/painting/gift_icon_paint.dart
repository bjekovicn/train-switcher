import 'dart:math' as math;
import 'dart:ui';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// How each icon is drawn on its own (centre and size of what it actually covers, measured), so that every icon can be
/// centred and scaled to the same 20-unit box.
const Map<GiftKind, ({double cx, double cy, double size})> _measured = {
  GiftKind.life: (cx: 0, cy: -0.375, size: 12),
  GiftKind.rocket: (cx: -1.25, cy: 1.25, size: 14.5),
  GiftKind.shield: (cx: 0, cy: 0.5, size: 19),
  GiftKind.slow: (cx: 0, cy: 0, size: 20),
  GiftKind.magnet: (cx: 0, cy: -1.75, size: 22),
  GiftKind.car: (cx: 0.125, cy: -1.375, size: 27.25),
};

/// The icon of a gift, centred on the origin and 20 units across at its widest or tallest side, the same for every
/// gift: on the gift box on the track, on the effect timer chip in the HUD, in the daily reward and the statistics.
void paintGiftIcon(Canvas canvas, AppColors colors, GiftKind kind, [double a = 1]) {
  final ({double cx, double cy, double size}) m = _measured[kind]!;
  canvas
    ..save()
    ..scale(20 / m.size)
    ..translate(-m.cx, -m.cy);
  _paintRawGiftIcon(canvas, colors, kind, a);
  canvas.restore();
}

void _paintRawGiftIcon(Canvas canvas, AppColors colors, GiftKind kind, double a) {
  switch (kind) {
    case GiftKind.life:
      final Path heart = Path()
        ..moveTo(0, 5.2)
        ..cubicTo(-9.4, -1, -6.3, -9.4, 0, -4.2)
        ..cubicTo(6.3, -9.4, 9.4, -1, 0, 5.2);
      canvas.drawPath(heart, PaintKit.fill(colors.danger, a));
    case GiftKind.rocket:
      _rocketIcon(canvas, colors, a);
    case GiftKind.shield:
      _shieldIcon(canvas, colors, a);
    case GiftKind.slow:
      _hourglassIcon(canvas, colors, a);
    case GiftKind.magnet:
      _magnetIcon(canvas, colors, a);
    case GiftKind.car:
      _carIcon(canvas, colors, a);
  }
}

void _rocketIcon(Canvas canvas, AppColors colors, double a) {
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

void _shieldIcon(Canvas canvas, AppColors colors, double a) {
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

void _hourglassIcon(Canvas canvas, AppColors colors, double a) {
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
// A passenger car from the side (body, three windows, wheels on a rail, drawbars at both ends) with a "+" badge.
void _carIcon(Canvas canvas, AppColors colors, double a) {
  canvas
    ..drawLine(const Offset(-12.5, 1), const Offset(-9.5, 1), PaintKit.stroke(colors.text, 1.8, a))
    ..drawLine(const Offset(9.5, 1), const Offset(12.5, 1), PaintKit.stroke(colors.text, 1.8, a))
    ..drawRRect(PaintKit.rr(-9.5, -5, 19, 11, 2.5), PaintKit.fill(colors.success, a))
    ..drawRRect(PaintKit.rr(-7.5, -3, 4, 3.6, 1), PaintKit.fill(colors.text, a))
    ..drawRRect(PaintKit.rr(-2, -3, 4, 3.6, 1), PaintKit.fill(colors.text, a))
    ..drawRRect(PaintKit.rr(3.5, -3, 4, 3.6, 1), PaintKit.fill(colors.text, a))
    ..drawLine(const Offset(-8, 3.4), const Offset(8, 3.4), PaintKit.stroke(colors.text, 1, a * 0.55))
    ..drawLine(const Offset(-11, 9.2), const Offset(11, 9.2), PaintKit.stroke(colors.text, 1.3, a * 0.7))
    ..drawCircle(const Offset(-5.5, 7), 2.3, PaintKit.fill(colors.text, a))
    ..drawCircle(const Offset(5.5, 7), 2.3, PaintKit.fill(colors.text, a))
    ..drawCircle(const Offset(9, -8), 4.6, PaintKit.fill(colors.accent, a))
    ..drawLine(
      const Offset(6.8, -8),
      const Offset(11.2, -8),
      PaintKit.stroke(colors.background, 1.8, a)..strokeCap = StrokeCap.round,
    )
    ..drawLine(
      const Offset(9, -10.2),
      const Offset(9, -5.8),
      PaintKit.stroke(colors.background, 1.8, a)..strokeCap = StrokeCap.round,
    );
}

void _magnetIcon(Canvas canvas, AppColors colors, double a) {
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
