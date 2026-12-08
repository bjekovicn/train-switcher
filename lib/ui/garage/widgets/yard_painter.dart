import 'package:material_ui/material_ui.dart';

import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// The depot yard under the garage stage: [rows] sidings seen from above, each coming in from the left (fading in)
/// and ending at a buffer stop on the right, with a numbered sign at its start. The siding of the locomotive on the
/// stage ([lit]) has brighter rails. [scale] is the locomotive scale, so the gauge matches the locomotives.
class YardPainter extends CustomPainter {
  const YardPainter({
    required this.colors,
    required this.rows,
    required this.scale,
    required this.lit,
    this.end = 0,
    this.margin = 0,
  });

  /// The band at the top and the bottom with yellow and black floor stripes.
  final double margin;

  final AppColors colors;
  final int rows;
  final double scale;
  final int lit;

  /// Where the sidings end (the buffer stops), from the right edge.
  final double end;

  @override
  void paint(Canvas canvas, Size size) {
    final double rowH = (size.height - 2 * margin) / rows;
    final double stop = size.width - end;
    final Rect all = Offset.zero & size;
    canvas.saveLayer(all, Paint());
    for (int i = 0; i < rows; i++) {
      final double y = margin + rowH * (i + 0.5);
      // ballast, sleepers, rails
      canvas.drawRRect(PaintKit.rr(0, y - 18 * scale, stop, 36 * scale, 4 * scale), PaintKit.fill(colors.ballast));
      final Paint sleeper = PaintKit.fill(colors.rideSleeper);
      for (double x = 2; x < stop - 6; x += 13 * scale) {
        canvas.drawRect(Rect.fromLTWH(x, y - 15 * scale, 5 * scale, 30 * scale), sleeper);
      }
      final Paint rail = PaintKit.fill(i == lit ? colors.rail : colors.railOff);
      for (final double side in [-9.5, 7.1]) {
        canvas.drawRect(Rect.fromLTWH(0, y + side * scale, stop - 4 * scale, 2.4 * scale), rail);
      }
      // the buffer stop: a red beam with a white stripe on two posts
      final double bx = stop - 7 * scale;
      canvas
        ..drawRRect(PaintKit.rr(bx, y - 15 * scale, 7 * scale, 30 * scale, 2 * scale), PaintKit.fill(colors.danger))
        ..drawRect(Rect.fromLTWH(bx + 2.5 * scale, y - 12 * scale, 2 * scale, 24 * scale), PaintKit.fill(colors.rail))
        ..drawCircle(Offset(bx + 3.5 * scale, y - 9.5 * scale), 2.2 * scale, PaintKit.fill(colors.couplerSteel))
        ..drawCircle(Offset(bx + 3.5 * scale, y + 8.3 * scale), 2.2 * scale, PaintKit.fill(colors.couplerSteel));
    }
    // yellow and black safety stripes on the depot floor, at the top and the bottom
    if (margin > 0) {
      for (final double top in [margin * 0.3, size.height - margin * 0.3 - 6]) {
        canvas
          ..save()
          ..clipRect(Rect.fromLTWH(0, top, size.width, 6));
        canvas.drawRect(Rect.fromLTWH(0, top, size.width, 6), PaintKit.fill(colors.shade, 0.6));
        final Paint stripe = PaintKit.fill(colors.accent, 0.8);
        for (double x = -8; x < size.width + 8; x += 14) {
          canvas.drawPath(
            Path()
              ..moveTo(x, top + 6)
              ..lineTo(x + 6, top)
              ..lineTo(x + 13, top)
              ..lineTo(x + 7, top + 6)
              ..close(),
            stripe,
          );
        }
        canvas.restore();
      }
    }
    // the sidings come in out of the dark on the left
    canvas
      ..drawRect(
        all,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = LinearGradient(
            colors: [colors.rail.withValues(alpha: 0), colors.rail],
            stops: [0, 40 / size.width],
          ).createShader(all),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(YardPainter old) =>
      old.colors != colors ||
      old.rows != rows ||
      old.scale != scale ||
      old.lit != lit ||
      old.end != end ||
      old.margin != margin;
}
