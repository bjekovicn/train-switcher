import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// The points of a roof from its back to its front, along the upper edge of the body.
typedef RoofLine = List<(double, double)>;

/// A blanket of fresh snow on [roof]: soft bumps on top, a wavy edge that hangs a little over the side.
void paintRoofSnow(Canvas canvas, ArtPalette c, RoofLine roof) {
  final double from = roof.first.$1;
  final double length = roof.last.$1 - from;
  final int steps = math.max(6, length.round());
  final List<(double, double)> top = [];
  final List<(double, double)> edge = [];
  for (int i = 0; i <= steps; i++) {
    final double along = length * i / steps;
    final double x = from + along;
    final double y = roofHeight(roof, x);
    // thin at both ends, full a few units further in
    final double full = math.sqrt((math.min(along, length - along) / 3.5).clamp(0.0, 1.0));
    top.add((x, y - 1 - (2.3 + 0.5 * math.sin(x * 0.46) + 0.3 * math.sin(x * 0.97 + 2)) * full));
    edge.add((x, y - 0.4 + (1.5 + 0.9 * math.sin(x * 0.7 + 1)) * full));
  }
  final Path snow = polygon([...top, ...edge.reversed]);
  canvas
    ..inked(snow, c.white, c.ink, 0.9)
    ..save()
    ..clipPath(snow)
    // the shade along the hanging edge
    ..drawPath(
      Path.combine(PathOperation.difference, snow, snow.shift(const Offset(0, -1.1))),
      Paint()..color = c.scene.snowShade,
    )
    ..restore();
}

/// How high [roof] is at [x].
double roofHeight(RoofLine roof, double x) {
  for (int i = 1; i < roof.length; i++) {
    final (double x0, double y0) = roof[i - 1];
    final (double x1, double y1) = roof[i];
    if (x <= x1) {
      return y0 + (y1 - y0) * ((x - x0) / (x1 - x0)).clamp(0.0, 1.0);
    }
  }
  return roof.last.$2;
}
