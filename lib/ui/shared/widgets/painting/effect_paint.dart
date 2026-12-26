import 'dart:math' as math;

import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';

import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// Text floating up and fading out (points, "Detour").
void paintFloatingText(Canvas canvas, AppColors colors, String text, TextStyle style, Offset at, double k) {
  final TextDirection direction = Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;
  final double a = math.max(0, 1 - k);
  final TextPainter outline = TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(foreground: PaintKit.stroke(colors.background, 4, 0.8 * a)),
    ),
    textDirection: direction,
  )..layout();
  final TextPainter fill = TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(color: style.color!.withValues(alpha: a)),
    ),
    textDirection: direction,
  )..layout();
  final Offset o = Offset(at.dx - fill.width / 2, at.dy - k * 26 - fill.height);
  outline.paint(canvas, o);
  fill.paint(canvas, o);
}

/// A star-shaped puff after a mistake.
void paintPoof(Canvas canvas, Offset at, Color color, double k) {
  final double s = 1 + k * 1.6;
  final Path p = Path();
  for (int i = 0; i < 16; i++) {
    final double r = (i.isOdd ? 9 : 22) * s;
    final double ang = i / 16 * math.pi * 2;
    final Offset q = Offset(at.dx + math.cos(ang) * r, at.dy + math.sin(ang) * r);
    if (i == 0) {
      p.moveTo(q.dx, q.dy);
    } else {
      p.lineTo(q.dx, q.dy);
    }
  }
  p.close();
  canvas.drawPath(p, PaintKit.fill(color, math.max(0, 1 - k)));
}
