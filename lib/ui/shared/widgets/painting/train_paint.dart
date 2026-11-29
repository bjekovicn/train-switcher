import 'dart:ui';

import '/app/common/domain/vec.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

enum CarKind { loco, fastLoco, passenger, fastPassenger, freight }

/// Couplers between cars, drawn first so cars sit on top of them.
void paintCouplers(Canvas canvas, AppColors colors, List<TrackPoint> pos, double width, double alpha) {
  final Paint p = PaintKit.stroke(colors.coupler, width, alpha);
  for (int i = 1; i < pos.length; i++) {
    canvas.drawLine(Offset(pos[i - 1].x, pos[i - 1].y), Offset(pos[i].x, pos[i].y), p);
  }
}

/// One car seen from above (same look as the prototype): locomotive with a rounded nose, darker cab,
/// windscreen and headlight; passenger cars with a lighter roof and vents; open freight wagons.
void paintCar(
  Canvas canvas,
  AppColors colors,
  TrackPoint p,
  Color base,
  CarKind kind, {
  required double length,
  required double width,
  double alpha = 1,
  double flash = 0,
  Color? stripe,
}) {
  final double hl = length / 2;
  final double hw = width / 2;
  final double r = width * 0.36;
  canvas
    ..save()
    ..translate(p.x, p.y)
    ..rotate(p.angle)
    ..drawRRect(PaintKit.rr(-hl + 1, -hw + 2, length, width, r), PaintKit.fill(colors.shade, 0.28 * alpha));
  final bool loco = kind == CarKind.loco || kind == CarKind.fastLoco;
  if (loco) {
    final bool sharp = kind == CarKind.fastLoco;
    final double nose = hl + (sharp ? 3 : 1);
    final double back = hl - (sharp ? 8 : 5) * length / 18;
    final Path body = Path()
      ..moveTo(-hl + 3, -hw)
      ..lineTo(back, -hw)
      ..quadraticBezierTo(nose, -hw, nose, 0)
      ..quadraticBezierTo(nose, hw, back, hw)
      ..lineTo(-hl + 3, hw)
      ..quadraticBezierTo(-hl, hw, -hl, hw - 3)
      ..lineTo(-hl, -hw + 3)
      ..quadraticBezierTo(-hl, -hw, -hl + 3, -hw)
      ..close();
    final double k = length / 18;
    canvas
      ..drawPath(body, PaintKit.fill(PaintKit.shade(colors, base, -0.08), alpha))
      ..drawRRect(
        PaintKit.rr(-hl + 2 * k, -hw + 2.5, 8 * k, width - 5, 2.5),
        PaintKit.fill(PaintKit.shade(colors, base, -0.35), alpha),
      )
      ..drawRRect(PaintKit.rr(-hl + 10 * k, -hw + 3, 2.6 * k, width - 6, 1.2), PaintKit.fill(colors.glass, alpha));
    if (sharp) {
      canvas.drawRect(Rect.fromLTWH(-hl + 2, -1, length - 2, 2), PaintKit.fill(colors.light, 0.9 * alpha));
    }
    if (stripe != null) {
      canvas.drawRect(Rect.fromLTWH(-hl + 13 * k, -1, length - 17 * k, 2), PaintKit.fill(stripe, alpha));
    }
    final double lamp = k > 1.4 ? 1.4 : k;
    canvas
      ..drawCircle(Offset(hl - 1, 0), 4 * lamp, PaintKit.glow(colors.headlightGlow.withValues(alpha: 0.8 * alpha), 4))
      ..drawCircle(Offset(hl - 1, 0), 2.4 * lamp, PaintKit.fill(colors.headlight, alpha));
  } else if (kind == CarKind.freight) {
    canvas
      ..drawRRect(PaintKit.rr(-hl, -hw, length, width, 3), PaintKit.fill(PaintKit.shade(colors, base, -0.15), alpha))
      ..drawRRect(
        PaintKit.rr(-hl + 2, -hw + 2, length - 4, width - 4, 2),
        PaintKit.fill(PaintKit.shade(colors, base, -0.5), alpha),
      );
    final Paint cargo = PaintKit.fill(PaintKit.shade(colors, base, 0.15), alpha);
    for (final Offset o in const [Offset(-4, -2), Offset(1, 2), Offset(4, -2.5), Offset(-2, 2.5)]) {
      canvas.drawCircle(o, 2.6, cargo);
    }
  } else {
    if (flash > 0) {
      canvas.drawRRect(
        PaintKit.rr(-hl - 3, -hw - 3, length + 6, width + 6, r + 3),
        PaintKit.glow(colors.light.withValues(alpha: flash), 6),
      );
    }
    canvas
      ..drawRRect(PaintKit.rr(-hl, -hw, length, width, r), PaintKit.fill(base, alpha))
      ..drawRRect(
        PaintKit.rr(-hl + 2, -hw + 2.5, length - 4, width - 5, r * 0.7),
        PaintKit.fill(PaintKit.shade(colors, base, 0.22), alpha),
      );
    final Paint vent = PaintKit.fill(PaintKit.shade(colors, base, -0.25), alpha);
    canvas.drawRect(Rect.fromLTWH(-hl + 3, -0.6, length - 6, 1.2), vent);
    final int n = length > 20 ? 4 : 3;
    // windows grow with the car, so bigger cars keep the same look
    final double ww = length > 29 ? length * 0.09 : 2.6;
    final double wh = length > 29 ? width * 0.13 : 2;
    for (int i = 0; i < n; i++) {
      final double x = -length * 0.25 + length * 0.5 * i / (n - 1);
      canvas
        ..drawRRect(PaintKit.rr(x - ww / 2, -width * 0.26, ww, wh, 0.8), vent)
        ..drawRRect(PaintKit.rr(x - ww / 2, width * 0.26 - wh, ww, wh, 0.8), vent);
    }
    if (kind == CarKind.fastPassenger) {
      final Paint s = PaintKit.fill(colors.light, 0.85 * alpha);
      canvas
        ..drawRect(Rect.fromLTWH(-hl + 1, -hw + 1, length - 2, 1.4), s)
        ..drawRect(Rect.fromLTWH(-hl + 1, hw - 2.4, length - 2, 1.4), s);
    }
    if (flash > 0) {
      canvas.drawRRect(PaintKit.rr(-hl, -hw, length, width, r), PaintKit.fill(colors.light, flash * 0.6));
    }
  }
  if (PaintKit.isDark(base)) {
    canvas.drawRRect(
      PaintKit.rr(-hl, -hw, length + (loco ? 1 : 0), width, r),
      PaintKit.stroke(colors.outline, 1.4, alpha),
    );
  }
  canvas.restore();
}
