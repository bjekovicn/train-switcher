import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// The dial of the speedometer: an arc over the top from 0 to the top speed, ticks and a needle.
class SpeedoDialPainter extends CustomPainter {
  SpeedoDialPainter({required this.fraction, required this.colors});

  final double fraction;
  final AppColors colors;

  static const double _from = math.pi * 0.92;
  static const double _sweep = math.pi * 1.16;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 82);
    const Offset c = Offset(41, 41);
    final Rect arc = Rect.fromCircle(center: c, radius: 33);
    final double f = fraction.clamp(0.0, 1.0);
    canvas
      ..drawArc(arc, _from, _sweep, false, PaintKit.stroke(colors.line, 6))
      ..drawArc(arc, _from, _sweep * f, false, PaintKit.stroke(f >= 1 ? colors.danger : colors.accent, 6));
    for (int k = 0; k <= 8; k++) {
      final double a = _from + _sweep * k / 8;
      final Offset d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * 24, c + d * 27, PaintKit.stroke(k == 8 ? colors.danger : colors.textMuted, 1.6));
    }
    final double a = _from + _sweep * f;
    final Offset d = Offset(math.cos(a), math.sin(a));
    canvas
      ..drawLine(c + d * 7, c + d * 25, PaintKit.stroke(colors.danger, 3))
      ..drawCircle(c, 4, PaintKit.fill(colors.rim));
  }

  @override
  bool shouldRepaint(SpeedoDialPainter old) => old.fraction != fraction;
}
