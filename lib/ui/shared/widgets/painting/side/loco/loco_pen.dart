import 'dart:ui';

import '/core/theme/loco_colors.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Draws the body of one locomotive in its livery: what all of them share (outline, light from above, glass, lamps).
/// (0, 0) is the rail under its middle, the floor is at [floor], the nose points right.
class LocoPen {
  const LocoPen(this.canvas, this.c, this.livery);

  static const double floor = -6;
  static const double outline = 1.5;

  final Canvas canvas;
  final ArtPalette c;
  final LocoLivery livery;

  Color get main => livery.main;
  Color get second => livery.second;
  Color get accent => livery.accent;
  Color get trim => livery.trim;
  Color get ink => c.ink;
  Color get mask => c.loco.windowFrame;

  /// The dark frame between the wheels.
  void chassis([double left = -23, double right = 23]) => canvas.box(left, -7.5, right - left, 4.5, ink, 1);

  /// A part with the dark outline round it; [detail] is painted inside it only, under the light from above and the
  /// shade along the lower edge.
  void part(Path path, Color fill, {void Function()? detail, double line = outline, bool lit = true}) {
    canvas
      ..inked(path, fill, ink, line)
      ..save()
      ..clipPath(path);
    detail?.call();
    if (lit) {
      final Rect r = path.getBounds();
      final double h = r.height;
      // what the shape shifted down does not cover is its upper edge, and the other way round
      canvas
        ..drawPath(
          Path.combine(PathOperation.difference, path, path.shift(Offset(0, h * 0.09))),
          Paint()..color = c.white.withValues(alpha: 0.42),
        )
        ..drawPath(
          Path.combine(PathOperation.difference, path, path.shift(Offset(0, -h * 0.15))),
          Paint()..color = ink.withValues(alpha: 0.24),
        );
    }
    canvas.restore();
  }

  void box(double x, double y, double w, double h, Color color, [double r = 0]) => canvas.box(x, y, w, h, color, r);

  /// A small outlined box (roof boxes, domes, buffers).
  void block(double x, double y, double w, double h, Color color, [double r = 1.5]) =>
      canvas.inked(roundedPath(x, y, w, h, r), color, ink, 1.1);

  /// The windscreen: dark glass with a light reflection across it.
  void glass(Path path, {double shine = 0.35}) {
    final Rect r = path.getBounds();
    canvas
      ..inked(path, c.loco.glass, mask, 1.1)
      ..save()
      ..clipPath(path)
      ..fillPath(
        polygon([
          (r.left + r.width * shine, r.bottom + 1),
          (r.left + r.width * (shine + 0.25), r.bottom + 1),
          (r.left + r.width * (shine + 0.6), r.top - 1),
          (r.left + r.width * (shine + 0.35), r.top - 1),
        ]),
        c.white.withValues(alpha: 0.75),
      )
      ..restore();
  }

  /// [count] lit windows in a dark band from [x].
  void windows(double x, double y, int count, {double w = 5, double h = 4, double gap = 1.8}) {
    box(x - 1.5, y - 1.3, count * (w + gap) - gap + 3, h + 2.6, mask, 2);
    for (int i = 0; i < count; i++) {
      box(x + i * (w + gap), y, w, h, c.loco.window, 1.1);
    }
  }

  void porthole(double x, double y, double r) => canvas
    ..disc(x, y, r + 1.2, trim)
    ..disc(x, y, r, mask)
    ..disc(x, y, r - 0.7, c.loco.window);

  void lamp(double x, double y, [double r = 1.9]) => canvas.inkedDisc(x, y, r, c.loco.lamp, ink, 0.9);

  /// Air grilles: [count] dark slats.
  void slats(double x, double y, int count, {double h = 7, double step = 3}) {
    for (int i = 0; i < count; i++) {
      box(x + i * step, y, 1.5, h, ink.withValues(alpha: 0.5), 0.7);
    }
  }

  /// The arm that takes power from the wire, [top] high.
  void pantograph(double x, double roof, {double top = -38.5}) {
    final double mid = (roof + top) / 2;
    canvas
      ..box(x - 5, roof - 1.6, 10, 2.4, ink, 1)
      ..drawPath(
        Path()
          ..moveTo(x - 3, roof - 1)
          ..lineTo(x + 4, mid)
          ..lineTo(x - 2, top),
        pen(ink, 1.6),
      )
      ..line(x - 7, top, x + 4, top, ink, 1.8);
  }

  /// The cowcatcher in front of the wheels, from [x] to [end].
  void pilot(double x, double end, Color color) {
    part(polygon([(x, -9.5), (end - 3, -9.5), (end, -2), (x - 1, -2)]), color, lit: false, line: 1.2);
    for (double k = 0.25; k < 1; k += 0.25) {
      canvas.line(x + (end - 3 - x) * k, -8.8, x - 1 + (end - x + 1) * k, -2.4, ink.withValues(alpha: 0.6), 0.9);
    }
  }

  /// A band along the body that follows no edge: from [left] to [right], sheared forward by [lean].
  void slant(double left, double right, double top, double bottom, Color color, {double lean = 4}) =>
      canvas.fillPath(polygon([(left + lean, top), (right + lean, top), (right, bottom), (left, bottom)]), color);
}
