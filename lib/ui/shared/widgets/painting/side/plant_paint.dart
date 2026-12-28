import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// Size of a plant's picture.
Size plantSize(World world, int kind) => switch (world) {
  World.summer => kind == 0 ? const Size(60, 66) : const Size(30, 14),
  World.desert => kind == 0 ? const Size(36, 52) : const Size(40, 18),
  World.winter => const Size(38, 62),
  World.city when kind == 1 => const Size(22, 58),
  _ => const Size(44, 58),
};

/// One of the two [kind]s of things that grow (or stand) in a world; (0, 0) is its foot.
void paintPlant(Canvas canvas, ArtPalette c, World world, int kind) {
  final (Color leaf, Color light) = world.colors(c).plants[kind];
  switch (world) {
    case World.summer:
      kind == 0 ? _palm(canvas, c, leaf) : _rock(canvas, leaf, 12, 9);
    case World.desert:
      kind == 0 ? _cactus(canvas, leaf) : _rock(canvas, leaf, 16, 13);
    case World.winter:
      paintPine(canvas, c, leaf, light);
    case World.city when kind == 1:
      canvas
        ..line(0, 0, 0, -46, c.scene.post, 3)
        ..disc(0, -49, 5, leaf);
    case World.spring || World.autumn || World.city:
      paintRoundTree(canvas, c, leaf, light);
  }
}

/// A tree with a round crown; (0, 0) is its foot.
void paintRoundTree(Canvas canvas, ArtPalette c, Color leaf, Color light) => canvas
  ..box(-2.5, -24, 5, 24, c.scene.trunk, 1)
  ..disc(0, -36, 17, leaf)
  ..disc(-4, -40, 10, light);

void _palm(Canvas canvas, ArtPalette c, Color leaf) {
  canvas.drawPath(
    Path()
      ..moveTo(-4, 0)
      ..quadraticBezierTo(-5, -26, 4, -44),
    pen(c.scene.palm, 5),
  );
  for (final (double x, double y, double bend) in const [
    (-20.0, -36.0, -56.0),
    (-14.0, -56.0, -60.0),
    (24.0, -38.0, -58.0),
    (22.0, -56.0, -62.0),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(4, -45)
        ..quadraticBezierTo((x + 4) / 2, bend, x, y),
      pen(leaf, 5.5),
    );
  }
}

void _rock(Canvas canvas, Color color, double w, double h) => canvas.fillPath(
  Path()
    ..moveTo(-w, 0)
    ..arcTo(Rect.fromCenter(center: Offset.zero, width: w * 2, height: h * 2), math.pi, math.pi, false)
    ..close(),
  color,
);

void _cactus(Canvas canvas, Color color) => canvas
  ..line(0, -3, 0, -42, color, 8.5)
  ..drawPath(
    Path()
      ..moveTo(0, -17)
      ..lineTo(-11, -17)
      ..lineTo(-11, -29)
      ..moveTo(0, -23)
      ..lineTo(11, -23)
      ..lineTo(11, -35),
    pen(color, 6),
  );

void paintPine(Canvas canvas, ArtPalette c, Color leaf, Color snow) => canvas
  ..box(-2.5, -9, 5, 9, c.scene.trunk)
  ..fillPath(polygon(const [(-15, -7), (0, -40), (15, -7)]), leaf)
  ..fillPath(polygon(const [(-11, -26), (0, -57), (11, -26)]), leaf)
  ..fillPath(polygon(const [(-5.5, -41), (0, -57), (5.5, -41), (0, -44)]), snow);
