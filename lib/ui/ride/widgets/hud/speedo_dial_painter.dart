import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// The dial of the speedometer: a half circle from 0 to the top speed, ticks and a needle.
class SpeedoDialPainter extends CustomPainter {
  SpeedoDialPainter({required this.fraction, required this.colors});

  final double fraction;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 118;
    canvas.scale(s);
    const Offset c = Offset(59, 56);
    const double r = 44;
    final Rect arc = Rect.fromCircle(center: c, radius: r);
    final double f = fraction.clamp(0.0, 1.0);
    canvas
      ..drawArc(arc, math.pi, math.pi, false, PaintKit.stroke(colors.line, 6))
      ..drawArc(arc, math.pi, math.pi * f, false, PaintKit.stroke(f >= 1 ? colors.danger : colors.accent, 6));
    for (int k = 0; k <= 8; k++) {
      final double a = math.pi * (1 - k / 8);
      final bool big = k.isEven;
      final double r1 = r - (big ? 9 : 5);
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * r1, c.dy - math.sin(a) * r1),
        Offset(c.dx + math.cos(a) * r, c.dy - math.sin(a) * r),
        PaintKit.stroke(k == 8 ? colors.danger : colors.textMuted, big ? 2.4 : 1.4),
      );
    }
    final double na = math.pi * (1 - f);
    canvas
      ..drawLine(
        c,
        Offset(c.dx + math.cos(na) * (r - 6), c.dy - math.sin(na) * (r - 6)),
        PaintKit.stroke(colors.text, 2.6),
      )
      ..drawCircle(c, 4.5, PaintKit.fill(colors.text));
  }

  @override
  bool shouldRepaint(SpeedoDialPainter old) => old.fraction != fraction;
}
