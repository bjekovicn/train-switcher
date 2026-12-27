import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/decor/snow_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Fallen leaves on [roof]: small heaps with bare roof between them, so its colour stays easy to see.
void paintRoofLeaves(Canvas canvas, ArtPalette c, RoofLine roof) {
  final List<Color> colors = c.scene.fallenLeaves;
  _scatter(roof, 1.7, (i, x, y) {
    canvas
      ..save()
      ..translate(x, y - 0.9 - noise(i * 5) * 1.5)
      ..rotate((noise(i * 7) - 0.5) * 2.4)
      ..inked(_leaf(1.9 + noise(i * 11) * 0.6), colors[i % colors.length], c.ink, 0.45)
      ..restore();
  });
}

/// Petals on [roof]: small white blossoms, each with a golden middle, and a few loose petals between them.
void paintRoofPetals(Canvas canvas, ArtPalette c, RoofLine roof) => _scatter(roof, 2.1, (i, x, y) {
  final double top = y - 0.7 - noise(i * 5);
  if (i % 3 != 0) {
    canvas
      ..save()
      ..translate(x, top)
      ..rotate((noise(i * 7) - 0.5) * 1.6)
      ..inked(Path()..addOval(const Rect.fromLTRB(-1.3, -0.75, 1.3, 0.75)), c.scene.petal, c.ink, 0.4)
      ..restore();
    return;
  }
  final Path petals = Path();
  for (int k = 0; k < 5; k++) {
    final double a = k * math.pi * 2 / 5 + i;
    petals.addOval(
      Rect.fromCircle(center: Offset(x + math.cos(a) * 1.15, top - 0.6 + math.sin(a) * 1.15), radius: 0.95),
    );
  }
  canvas
    ..inked(petals, c.scene.petal, c.ink, 0.45)
    ..disc(x, top - 0.6, 0.75, c.scene.gold);
});

// A pointed leaf round (0, 0), [r] long to each side.
Path _leaf(double r) => Path()
  ..moveTo(-r, 0)
  ..quadraticBezierTo(0, -r * 0.95, r, 0)
  ..quadraticBezierTo(0, r * 0.95, -r, 0)
  ..close();

// Calls [draw] for every thing that lies on [roof], about [step] apart, in heaps with gaps between them.
void _scatter(RoofLine roof, double step, void Function(int i, double x, double y) draw) {
  final double from = roof.first.$1 + 1.5;
  final double to = roof.last.$1 - 1.5;
  for (int i = 0; from + i * step <= to; i++) {
    final double x = from + i * step;
    if (math.sin(x * 0.42 + roof.length) > -0.35) {
      draw(i, x, roofHeight(roof, x));
    }
  }
}
