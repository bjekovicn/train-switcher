import 'dart:math' as math;
import 'dart:ui';

/// A number that looks random but is always the same for the same [n] (0..1).
double noise(num n) {
  final double s = math.sin(n * 127.1 + 11.7) * 43758.5453;
  return s - s.floorToDouble();
}

/// Vertical gradient from [y0] to [y1].
Shader verticalShade(double y0, double y1, List<Color> colors) => Gradient.linear(
  Offset(0, y0),
  Offset(0, y1),
  colors,
  [for (int i = 0; i < colors.length; i++) i / (colors.length - 1)],
);

Path polygon(List<(double, double)> points) =>
    Path()..addPolygon([for (final (double x, double y) in points) Offset(x, y)], true);

RRect rounded(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

Path roundedPath(double x, double y, double w, double h, double r) => Path()..addRRect(rounded(x, y, w, h, r));

/// Drawing in the game's sticker style: flat fills with one dark outline round them.
extension SideKit on Canvas {
  /// [path] filled with [fill], with an outline [line] of [width] round it (outside the fill).
  void inked(Path path, Color fill, Color line, [double width = 1.5]) {
    drawPath(path, pen(line, width * 2));
    drawPath(path, Paint()..color = fill);
  }

  void fillPath(Path path, Color color) => drawPath(path, Paint()..color = color);

  void box(double x, double y, double w, double h, Color color, [double r = 0]) => r == 0
      ? drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color)
      : drawRRect(rounded(x, y, w, h, r), Paint()..color = color);

  void disc(double x, double y, double r, Color color) => drawCircle(Offset(x, y), r, Paint()..color = color);

  void inkedDisc(double x, double y, double r, Color fill, Color line, [double width = 1.5]) {
    disc(x, y, r + width, line);
    disc(x, y, r, fill);
  }

  void line(double x0, double y0, double x1, double y1, Color color, double width) =>
      drawLine(Offset(x0, y0), Offset(x1, y1), pen(color, width));
}

Paint pen(Color color, double width, {StrokeCap cap = StrokeCap.round}) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = cap
  ..strokeJoin = StrokeJoin.round
  ..color = color;
