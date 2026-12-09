import 'dart:math' as math;
import 'dart:ui';

import '/core/theme/app_colors.dart';

/// Small drawing helpers shared by both game modes (same look as the prototype).
abstract final class PaintKit {
  /// Mixes [c] towards dark (f < 0) or light (f > 0).
  static Color shade(AppColors colors, Color c, double f) =>
      Color.lerp(c, f < 0 ? colors.shade : colors.light, f.abs())!;

  /// Very dark colours (black) get a light outline so they stand out on the dark background.
  static bool isDark(Color c) => (c.r * 255 * 0.3 + c.g * 255 * 0.59 + c.b * 255 * 0.11) < 50;

  static RRect rr(double x, double y, double w, double h, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

  static Paint fill(Color c, [double alpha = 1]) => Paint()..color = c.withValues(alpha: c.a * alpha);

  static Paint stroke(Color c, double width, [double alpha = 1]) => Paint()
    ..color = c.withValues(alpha: c.a * alpha)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static Paint glow(Color c, double sigma) => Paint()
    ..color = c
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

  /// Polyline offset sideways by [off] (one rail of a track).
  static Path offsetPath(List<Offset> pts, double off) {
    final Path p = Path();
    for (int i = 0; i < pts.length; i++) {
      final Offset a = pts[math.max(0, i - 1)];
      final Offset b = pts[math.min(pts.length - 1, i + 1)];
      final Offset d = b - a;
      final double l = d.distance == 0 ? 1 : d.distance;
      final Offset q = Offset(pts[i].dx - d.dy / l * off, pts[i].dy + d.dx / l * off);
      if (i == 0) {
        p.moveTo(q.dx, q.dy);
      } else {
        p.lineTo(q.dx, q.dy);
      }
    }
    return p;
  }

  /// Sleepers every [step] along a polyline, drawn as one path: one draw call instead of five canvas calls per
  /// sleeper (a ride screen has about 200 of them, which made them most of the work of every frame).
  static void sleepers(
    Canvas canvas,
    List<Offset> pts,
    Paint paint,
    double half,
    double width,
    double step, [
    double start = 0,
  ]) {
    final Path path = Path();
    double acc = start;
    for (int i = 1; i < pts.length; i++) {
      final Offset a = pts[i - 1];
      final Offset b = pts[i];
      final double l = (b - a).distance;
      if (l == 0) {
        continue;
      }
      // along the track (u) and across it (v), scaled to half the sleeper's width and length
      final Offset u = (b - a) / l * (width / 2);
      final Offset v = Offset(-u.dy, u.dx) / (width / 2) * half;
      while (acc < l) {
        final Offset c = Offset.lerp(a, b, acc / l)!;
        path.addPolygon([c - u - v, c + u - v, c + u + v, c - u + v], true);
        acc += step;
      }
      acc -= l;
    }
    canvas.drawPath(path, paint);
  }

  /// Two rails, inactive ones dim.
  static void rails(Canvas canvas, List<Offset> pts, Color color, double gauge, double width, [double alpha = 1]) {
    final Paint p = stroke(color, width, alpha);
    canvas
      ..drawPath(offsetPath(pts, -gauge), p)
      ..drawPath(offsetPath(pts, gauge), p);
  }
}
