import 'dart:math' as math;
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
  Color? trim,
  List<Color>? trimBands,
}) {
  final double hl = length / 2;
  final double hw = width / 2;
  final double r = width * 0.36;
  canvas
    ..save()
    ..translate(p.x, p.y)
    ..rotate(p.angle);
  // a car that changes colour swells a little and glows in its own colour (never white)
  if (flash > 0) {
    final double pop = 1 + 0.09 * math.sin(flash * math.pi);
    canvas.scale(pop, pop);
  }
  canvas.drawRRect(PaintKit.rr(-hl + 1, -hw + 2, length, width, r), PaintKit.fill(colors.shade, 0.28 * alpha));
  final bool loco = kind == CarKind.loco || kind == CarKind.fastLoco;
  if (loco) {
    final bool sharp = kind == CarKind.fastLoco;
    final double nose = hl + (sharp ? 4 : 2);
    final double bend = nose - (sharp ? 20 : 15) * length / 42;
    final Path body = Path()
      ..moveTo(-hl + 3, -hw)
      ..lineTo(bend, -hw)
      ..cubicTo(nose - 5, -hw, nose, -hw * 0.5, nose, 0)
      ..cubicTo(nose, hw * 0.5, nose - 5, hw, bend, hw)
      ..lineTo(-hl + 3, hw)
      ..quadraticBezierTo(-hl, hw, -hl, hw - 3)
      ..lineTo(-hl, -hw + 3)
      ..quadraticBezierTo(-hl, -hw, -hl + 3, -hw)
      ..close();
    final Color dark = PaintKit.shade(colors, base, -0.35);
    final Color roof = PaintKit.shade(colors, base, 0.05);
    // buffers at the back, then the body with a thin dark edge
    final Paint buffer = PaintKit.fill(dark, alpha);
    canvas
      ..drawRRect(PaintKit.rr(-hl - 2.2, -hw * 0.62 - 2, 3.4, 4, 1.2), buffer)
      ..drawRRect(PaintKit.rr(-hl - 2.2, hw * 0.62 - 2, 3.4, 4, 1.2), buffer)
      ..drawPath(body, PaintKit.fill(PaintKit.shade(colors, base, -0.2), alpha))
      ..drawPath(body, PaintKit.stroke(PaintKit.shade(colors, base, -0.55), 1, 0.7 * alpha));
    // lighter roof and the two side stripes (the engine hood)
    final double roofEnd = length * 0.34;
    canvas.drawRRect(
      PaintKit.rr(-hl + 2.5, -hw + 3, roofEnd + hl - 2.5, width - 6, width * 0.2),
      PaintKit.fill(roof, alpha),
    );
    if (stripe != null) {
      final Paint s = PaintKit.fill(stripe, alpha);
      canvas
        ..drawRect(Rect.fromLTWH(-hl + 3, -hw + 1.2, bend + hl - 3, 1.6), s)
        ..drawRect(Rect.fromLTWH(-hl + 3, hw - 2.8, bend + hl - 3, 1.6), s);
    }
    // two cooling fans on the hood
    for (final double fx in [-length * 0.29, -length * 0.06]) {
      final double fr = width * 0.15;
      canvas
        ..drawCircle(Offset(fx, 0), fr, PaintKit.fill(dark, alpha))
        ..drawCircle(Offset(fx, 0), fr * 0.72, PaintKit.fill(PaintKit.shade(colors, base, -0.12), alpha))
        ..drawLine(Offset(fx - fr * 0.6, 0), Offset(fx + fr * 0.6, 0), PaintKit.stroke(dark, 1, alpha))
        ..drawLine(Offset(fx, -fr * 0.6), Offset(fx, fr * 0.6), PaintKit.stroke(dark, 1, alpha));
    }
    // the cab: dark side windows and a wide windscreen towards the nose
    final double cabFront = length * 0.34;
    canvas
      ..drawRRect(
        PaintKit.rr(length * 0.1, -hw + 2.2, cabFront - length * 0.1, width - 4.4, 3),
        PaintKit.fill(PaintKit.shade(colors, base, 0.05), alpha),
      )
      ..drawRRect(PaintKit.rr(length * 0.14, -hw + 3.4, length * 0.1, 3.4, 1.2), PaintKit.fill(dark, alpha))
      ..drawRRect(PaintKit.rr(length * 0.14, hw - 6.8, length * 0.1, 3.4, 1.2), PaintKit.fill(dark, alpha))
      ..drawRRect(
        PaintKit.rr(cabFront - length * 0.09, -hw + 3.6, length * 0.1, width - 7.2, 2.4),
        PaintKit.fill(colors.glass, alpha),
      );
    // two headlights on the nose
    final double lamp = (length / 18) > 1.4 ? 1.4 : length / 18;
    for (final double ly in [-hw * 0.4, hw * 0.4]) {
      canvas
        ..drawCircle(
          Offset(nose - 2.5, ly),
          3.2 * lamp,
          PaintKit.glow(colors.headlightGlow.withValues(alpha: 0.75 * alpha), 3.5),
        )
        ..drawCircle(Offset(nose - 2.5, ly), 1.7 * lamp, PaintKit.fill(colors.headlight, alpha));
    }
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
        PaintKit.glow(base.withValues(alpha: 0.75 * flash), 7),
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
      canvas.drawRRect(
        PaintKit.rr(-hl, -hw, length, width, r),
        PaintKit.fill(PaintKit.shade(colors, base, 0.3), flash * 0.3),
      );
    }
    // a thin trim in the style of the garage locomotive; the car keeps its passenger colour
    if (trimBands != null) {
      // a border of several bands from the outside in (Soko: red, blue, white like the flag), with a dark seam
      // inside, so it shows on a car of any colour
      const double band = 1.6;
      for (int k = 0; k < trimBands.length; k++) {
        final double inset = 0.4 + band * (k + 0.5);
        canvas.drawRRect(
          PaintKit.rr(-hl + inset, -hw + inset, length - 2 * inset, width - 2 * inset, math.max(1, r - inset)),
          PaintKit.stroke(trimBands[k], band, alpha),
        );
      }
      final double seam = 0.4 + band * trimBands.length + 0.4;
      canvas.drawRRect(
        PaintKit.rr(-hl + seam, -hw + seam, length - 2 * seam, width - 2 * seam, math.max(1, r - seam)),
        PaintKit.stroke(colors.shade, 0.8, 0.45 * alpha),
      );
    } else if (trim != null && !PaintKit.isDark(base)) {
      canvas.drawRRect(
        PaintKit.rr(-hl + 0.7, -hw + 0.7, length - 1.4, width - 1.4, r - 0.5),
        PaintKit.stroke(trim, 1.4, alpha),
      );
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
