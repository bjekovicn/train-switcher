import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart' show Colors;

/// A small drawing pen with the same calls as the prototype's canvas (a current path, a fill and a stroke style,
/// a soft shadow and an alpha), so the locomotive looks are drawn line for line the same as in the test app.
class Sketch {
  Sketch(this.canvas, {this.alpha = 1});

  final Canvas canvas;
  Path _path = Path();
  Color _fill = Colors.transparent;
  Shader? _shader;
  Color _stroke = Colors.transparent;
  double lineWidth = 1;
  Color? _shadow;
  double _blur = 0;

  /// Multiplies every colour drawn (the canvas's globalAlpha).
  double alpha;
  final List<(Color, Shader?, Color, double, Color?, double, double)> _saved = [];

  set fillStyle(Color c) {
    _fill = c;
    _shader = null;
  }

  set strokeStyle(Color c) => _stroke = c;

  /// A soft glow of [color] around what is filled next ([blur] as in the canvas: about twice the blur radius).
  void shadow(Color color, double blur) {
    _shadow = color;
    _blur = blur;
  }

  void noShadow() => _blur = 0;

  /// A top-to-bottom gradient fill between [y0] and [y1].
  void fillGradient(double x0, double y0, double x1, double y1, List<Color> colors, List<double> stops) {
    _shader = Gradient.linear(Offset(x0, y0), Offset(x1, y1), [
      for (final Color c in colors) c.withValues(alpha: c.a * alpha),
    ], stops);
  }

  void save() {
    _saved.add((_fill, _shader, _stroke, lineWidth, _shadow, _blur, alpha));
    canvas.save();
  }

  void restore() {
    canvas.restore();
    if (_saved.isNotEmpty) {
      final (Color f, Shader? sh, Color st, double lw, Color? sc, double b, double a) = _saved.removeLast();
      _fill = f;
      _shader = sh;
      _stroke = st;
      lineWidth = lw;
      _shadow = sc;
      _blur = b;
      alpha = a;
    }
  }

  void translate(double x, double y) => canvas.translate(x, y);

  void beginPath() => _path = Path();

  void moveTo(double x, double y) => _path.moveTo(x, y);

  void lineTo(double x, double y) => _path.lineTo(x, y);

  void quadraticCurveTo(double cx, double cy, double x, double y) => _path.quadraticBezierTo(cx, cy, x, y);

  void bezierCurveTo(double c1x, double c1y, double c2x, double c2y, double x, double y) =>
      _path.cubicTo(c1x, c1y, c2x, c2y, x, y);

  void closePath() => _path.close();

  void rect(double x, double y, double w, double h) => _path.addRect(Rect.fromLTWH(x, y, w, h));

  /// A whole circle, or a part from [start] to [end] (clockwise).
  void arc(double x, double y, double r, [double start = 0, double end = 7]) {
    final Rect box = Rect.fromCircle(center: Offset(x, y), radius: r);
    double sweep = end - start;
    if (sweep >= 2 * math.pi) {
      _path.addOval(box);
      return;
    }
    if (sweep < 0) {
      sweep += 2 * math.pi;
    }
    _path.arcTo(box, start, sweep, false);
  }

  void ellipse(double x, double y, double rx, double ry) =>
      _path.addOval(Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2));

  /// A rounded box (the prototype's `rr`): starts a new path.
  void roundRect(double x, double y, double w, double h, double r) {
    _path = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(math.min(r, math.min(w, h) / 2))));
  }

  Paint _fillPaint() {
    final Paint p = Paint()..isAntiAlias = true;
    if (_shader != null) {
      p.shader = _shader;
    } else {
      p.color = _fill.withValues(alpha: _fill.a * alpha);
    }
    return p;
  }

  Paint _strokePaint() => Paint()
    ..color = _stroke.withValues(alpha: _stroke.a * alpha)
    ..style = PaintingStyle.stroke
    ..strokeWidth = lineWidth
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _glow(Path path) {
    final Color? s = _shadow;
    if (_blur > 0 && s != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = s.withValues(alpha: s.a * alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, _blur / 2),
      );
    }
  }

  void fill() {
    _glow(_path);
    canvas.drawPath(_path, _fillPaint());
  }

  void stroke() {
    if (_blur > 0 && _shadow != null) {
      canvas.drawPath(
        _path,
        _strokePaint()
          ..color = _shadow!.withValues(alpha: _shadow!.a * alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, _blur / 2),
      );
    }
    canvas.drawPath(_path, _strokePaint());
  }

  void clip() => canvas.clipPath(_path);

  void fillRect(double x, double y, double w, double h) {
    final Path p = Path()..addRect(Rect.fromLTWH(x, y, w, h));
    _glow(p);
    canvas.drawPath(p, _fillPaint());
  }

  void strokeRect(double x, double y, double w, double h) => canvas.drawRect(Rect.fromLTWH(x, y, w, h), _strokePaint());

  void line(double x0, double y0, double x1, double y1) {
    beginPath();
    moveTo(x0, y0);
    lineTo(x1, y1);
    stroke();
  }
}
