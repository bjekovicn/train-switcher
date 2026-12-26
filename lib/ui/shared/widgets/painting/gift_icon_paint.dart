import 'dart:math' as math;
import 'dart:ui';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// The icon of a gift, centred on the origin and about 22 units across, the same for every gift: on the gift on the
/// track, on the effect timer chip in the HUD, in the daily reward and the statistics.
void paintGiftIcon(Canvas canvas, AppColors colors, GiftKind kind, [double a = 1]) {
  canvas
    ..save()
    ..translate(-12, -12);
  switch (kind) {
    case GiftKind.life:
      _heart(canvas, colors, a);
    case GiftKind.rocket:
      _rocket(canvas, colors, a);
    case GiftKind.shield:
      _shield(canvas, colors, a);
    case GiftKind.slow:
      _stopwatch(canvas, colors, a);
    case GiftKind.magnet:
      _magnet(canvas, colors, a);
    case GiftKind.car:
      _car(canvas, colors, a);
  }
  canvas.restore();
}

// Every icon is drawn in a box of 24 × 24.
void _heart(Canvas canvas, AppColors colors, double a) {
  final Path heart = Path()
    ..moveTo(12, 21)
    ..cubicTo(12, 21, 2, 14.5, 2, 8.4)
    ..cubicTo(2, 5, 4.5, 3, 7.2, 3)
    ..cubicTo(9.2, 3, 11, 4.1, 12, 5.9)
    ..cubicTo(13, 4.1, 14.8, 3, 16.8, 3)
    ..cubicTo(19.5, 3, 22, 5, 22, 8.4)
    ..cubicTo(22, 14.5, 12, 21, 12, 21)
    ..close();
  final Path shine = Path()
    ..moveTo(5.5, 8.5)
    ..cubicTo(5.5, 6.7, 6.5, 5.6, 8, 5.5);
  canvas
    ..drawPath(heart, PaintKit.fill(colors.danger, a))
    ..drawPath(shine, PaintKit.stroke(colors.light, 2, a));
}

void _rocket(Canvas canvas, AppColors colors, double a) {
  final Path body = Path()
    ..moveTo(12, 1)
    ..cubicTo(16, 4, 17.5, 8, 17.5, 12)
    ..lineTo(17.5, 17)
    ..lineTo(6.5, 17)
    ..lineTo(6.5, 12)
    ..cubicTo(6.5, 8, 8, 4, 12, 1)
    ..close();
  final Path red = Path()
    ..moveTo(12, 1)
    ..cubicTo(13.8, 2.3, 15, 3.9, 15.9, 5.6)
    ..lineTo(8.1, 5.6)
    ..cubicTo(9, 3.9, 10.2, 2.3, 12, 1)
    ..close()
    ..addPolygon(const [Offset(6.5, 11), Offset(2.5, 16), Offset(2.5, 19.5), Offset(6.5, 17.5)], true)
    ..addPolygon(const [Offset(17.5, 11), Offset(21.5, 16), Offset(21.5, 19.5), Offset(17.5, 17.5)], true);
  canvas
    ..drawPath(body, PaintKit.fill(colors.light, a))
    ..drawPath(red, PaintKit.fill(colors.danger, a))
    ..drawCircle(const Offset(12, 10.5), 2.3, PaintKit.fill(colors.shield, a))
    ..drawPath(
      Path()..addPolygon(const [Offset(8.5, 18), Offset(15.5, 18), Offset(12, 24)], true),
      PaintKit.fill(colors.accent, a),
    );
}

void _shield(Canvas canvas, AppColors colors, double a) {
  Path side(double dir, double edge, double top, double bottom) => Path()
    ..moveTo(12, top)
    ..lineTo(12 + dir * edge, top + 2.6)
    ..cubicTo(12 + dir * edge, 12, 12 + dir * edge * 0.66, bottom - 4, 12, bottom)
    ..close();
  canvas
    ..drawPath(side(1, 9, 1.5, 23), PaintKit.fill(colors.light, a))
    ..drawPath(side(-1, 9, 1.5, 23), PaintKit.fill(colors.light, a))
    ..drawPath(side(1, 6.5, 4, 20), PaintKit.fill(colors.shield, a))
    ..drawPath(side(-1, 6.5, 4, 20), PaintKit.fill(colors.shieldLight, a));
}

void _stopwatch(Canvas canvas, AppColors colors, double a) {
  final Path hand = Path()
    ..moveTo(12, 8)
    ..lineTo(12, 13)
    ..lineTo(15.5, 15.2);
  canvas
    ..drawCircle(const Offset(12, 13), 9.5, PaintKit.fill(colors.light, a))
    ..drawCircle(const Offset(12, 13), 7, PaintKit.fill(colors.hourglass, a))
    ..drawPath(hand, PaintKit.stroke(colors.light, 2.2, a))
    ..drawRect(const Rect.fromLTWH(9, 1, 6, 2.6), PaintKit.fill(colors.accent, a));
}

void _magnet(Canvas canvas, AppColors colors, double a) {
  final Path shoe = Path()
    ..moveTo(6, 4)
    ..lineTo(6, 12)
    ..arcTo(Rect.fromCircle(center: const Offset(12, 12), radius: 6), math.pi, -math.pi, false)
    ..lineTo(18, 4);
  canvas
    ..drawPath(shoe, PaintKit.stroke(colors.danger, 6, a)..strokeCap = StrokeCap.butt)
    ..drawRect(const Rect.fromLTWH(3, 3, 6, 4.5), PaintKit.fill(colors.light, a))
    ..drawRect(const Rect.fromLTWH(15, 3, 6, 4.5), PaintKit.fill(colors.light, a));
}

void _car(Canvas canvas, AppColors colors, double a) {
  canvas.drawRRect(PaintKit.rr(2, 5, 20, 12, 3.5), PaintKit.fill(colors.success, a));
  for (final double x in const [5, 10.2, 15.5]) {
    canvas.drawRect(Rect.fromLTWH(x, 8, 3.5, 4), PaintKit.fill(colors.windowLight, a));
  }
  canvas
    ..drawCircle(const Offset(7, 18.5), 2.5, PaintKit.fill(colors.light, a))
    ..drawCircle(const Offset(17, 18.5), 2.5, PaintKit.fill(colors.light, a));
}
