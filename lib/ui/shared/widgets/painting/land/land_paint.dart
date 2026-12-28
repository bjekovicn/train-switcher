import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/land/land.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/plant_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// The ground of [land] inside [area], with large soft patches.
void paintLandGround(Canvas canvas, ArtPalette c, Land land, Rect area, int seed) {
  final Color ground = land.colors(c).ground;
  canvas
    ..save()
    ..clipRect(area)
    ..drawRect(area, Paint()..color = ground);
  final Paint light = Paint()..color = c.lighter(ground, 0.1);
  final Paint dark = Paint()..color = c.darker(ground, 0.07);
  // the same number of patches on the same piece of land, however large it is
  final int count = (area.width * area.height / 60000).ceil().clamp(8, 40);
  for (int i = 0; i < count; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          area.left + noise(seed + i * 3) * area.width,
          area.top + (i + noise(seed + i * 5)) * area.height / count,
        ),
        width: 150 + noise(seed + i * 7) * 130,
        height: 50 + noise(seed + i * 11) * 50,
      ),
      i.isEven ? light : dark,
    );
  }
  canvas.restore();
}

/// One of the two [kind]s of things that grow (or stand) in a land, small, with its shadow; [at] is its foot.
void paintLandPlant(Canvas canvas, ArtPalette c, Land land, Offset at, int kind) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(0.72)
    ..drawOval(
      Rect.fromCenter(center: const Offset(2, 1), width: 30, height: 9),
      Paint()..color = c.ink.withValues(alpha: 0.16),
    );
  final (Color main, Color light) = land.colors(c).plants[kind];
  switch (land) {
    case Land.jungle:
      kind == 0 ? _jungleTree(canvas, c, main, light) : _fern(canvas, main, light);
    case Land.blossom:
      paintRoundTree(canvas, c, main, light);
    case Land.volcano:
      kind == 0 ? _burntTree(canvas, main) : _lavaRock(canvas, main, light);
    case Land.aurora:
      kind == 0 ? paintPine(canvas, c, main, light) : _crystals(canvas, c, main, light);
    case _:
      paintPlant(canvas, c, land.world!, kind);
  }
  canvas.restore();
}

/// What stands in a land: houses, crates and containers of a freight yard in autumn, pyramids, towers in the city,
/// huts, pagodas, small volcanoes, igloos. [at] is the middle of its foot.
void paintLandBuilding(Canvas canvas, ArtPalette c, Land land, Offset at, int i) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(0.88)
    ..box(-24, -3, 50, 7, c.ink.withValues(alpha: 0.16), 3.5);
  switch (land) {
    case Land.spring || Land.summer || Land.winter:
      _house(canvas, c, i, land == Land.winter);
    case Land.desert:
      _pyramid(canvas, c, land);
    case Land.autumn:
      _containers(canvas, c, i);
    case Land.city:
      _towers(canvas, c, i);
    case Land.jungle:
      _hut(canvas, c, land);
    case Land.blossom:
      _pagoda(canvas, c);
    case Land.volcano:
      _volcano(canvas, c, land);
    case Land.aurora:
      _igloo(canvas, c);
  }
  canvas.restore();
}

void _jungleTree(Canvas canvas, ArtPalette c, Color leaf, Color light) => canvas
  ..box(-3, -34, 6, 34, c.scene.trunk, 2)
  ..disc(-12, -36, 12, leaf)
  ..disc(12, -38, 12, leaf)
  ..disc(0, -47, 15, leaf)
  ..disc(-5, -50, 8, light)
  ..disc(11, -41, 5.5, light);

void _fern(Canvas canvas, Color leaf, Color light) {
  for (final (double x, double y, Color color) in [
    (-18.0, -9.0, leaf),
    (18.0, -9.0, leaf),
    (-11.0, -20.0, light),
    (11.0, -20.0, light),
    (0.0, -25.0, leaf),
  ]) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(x * 0.35, y * 1.35, x, y),
      pen(color, 5),
    );
  }
}

void _burntTree(Canvas canvas, Color wood) => canvas
  ..line(0, 0, 0, -36, wood, 5)
  ..line(0, -16, -11, -28, wood, 3.4)
  ..line(0, -23, 10, -37, wood, 3.4)
  ..line(0, -34, -6, -46, wood, 3);

void _lavaRock(Canvas canvas, Color rock, Color lava) => canvas
  ..fillPath(polygon(const [(-18, 0), (-13, -13), (-2, -19), (11, -14), (18, 0)]), rock)
  ..drawPath(
    Path()
      ..moveTo(-3, -18)
      ..lineTo(1, -11)
      ..lineTo(-5, -6)
      ..lineTo(-2, 0)
      ..moveTo(1, -11)
      ..lineTo(9, -6),
    pen(lava, 2.4),
  );

void _crystals(Canvas canvas, ArtPalette c, Color ice, Color light) => canvas
  ..inked(polygon(const [(-13, 0), (-16, -16), (-10, -24), (-4, -15), (-5, 0)]), ice, c.ink, 1)
  ..inked(polygon(const [(5, 0), (4, -13), (10, -21), (16, -12), (14, 0)]), ice, c.ink, 1)
  ..inked(polygon(const [(-7, 0), (-8, -26), (0, -39), (8, -26), (7, 0)]), light, c.ink, 1)
  ..fillPath(polygon(const [(0, -39), (8, -26), (7, 0), (0, 0)]), ice);

void _house(Canvas canvas, ArtPalette c, int i, bool snow) => canvas
  ..inked(Path()..addRect(const Rect.fromLTWH(-17, -20, 34, 20)), c.scene.wall, c.ink, 1.3)
  ..inked(
    polygon(const [(-22, -19), (-12, -34), (12, -34), (22, -19)]),
    snow ? c.white : c.scene.houseRoofs[i % 2],
    c.ink,
    1.3,
  )
  ..box(-12, -14, 7, 8, c.scene.window, 1)
  ..box(5, -14, 7, 8, c.scene.window, 1)
  ..box(-3, -13, 6, 13, c.scene.trunk, 1);

void _pyramid(Canvas canvas, ArtPalette c, Land land) {
  final Color stone = land.colors(c).stone;
  canvas
    ..inked(polygon(const [(-26, 0), (-5, -34), (16, 0)]), stone, c.ink, 1.3)
    ..fillPath(polygon(const [(-5, -34), (16, 0), (1, 0)]), c.darker(stone, 0.28))
    ..inked(polygon(const [(5, 0), (15, -17), (26, 0)]), stone, c.ink, 1.3)
    ..fillPath(polygon(const [(15, -17), (26, 0), (18, 0)]), c.darker(stone, 0.28));
}

void _containers(Canvas canvas, ArtPalette c, int i) {
  const List<TrainColor> colors = [TrainColor.red, TrainColor.blue, TrainColor.green, TrainColor.yellow];
  void container(double x, double y, TrainColor color) {
    canvas.inked(roundedPath(x, y, 28, 13, 1.5), c.car(color), c.ink, 1.3);
    for (double k = x + 5; k < x + 26; k += 4.5) {
      canvas.line(k, y + 2.5, k, y + 10.5, c.darker(c.car(color), 0.25), 1.3);
    }
  }

  container(-28, -13, colors[i % 4]);
  container(2, -13, colors[(i + 1) % 4]);
  container(-15, -27, colors[(i + 2) % 4]);
}

void _towers(Canvas canvas, ArtPalette c, int i) {
  final List<Color> walls = [c.scene.wall, c.scene.pale, c.scene.wallShade];
  for (final (int k, (double x, double w, double h)) in const [
    (-24.0, 16.0, 34.0),
    (-7.0, 17.0, 50.0),
    (11.0, 15.0, 27.0),
  ].indexed) {
    canvas.inked(Path()..addRect(Rect.fromLTWH(x, -h, w, h)), walls[(i + k) % 3], c.ink, 1.3);
    for (double y = -h + 5; y < -7; y += 8) {
      canvas
        ..box(x + 3, y, 3.6, 4.4, c.scene.windowDark)
        ..box(x + w - 6.6, y, 3.6, 4.4, noise(y + i + k) > 0.5 ? c.scene.window : c.scene.windowDark);
    }
  }
}

// On stilts, under a roof of leaves.
void _hut(Canvas canvas, ArtPalette c, Land land) {
  canvas
    ..line(-12, 0, -12, -10, c.scene.trunk, 3)
    ..line(12, 0, 12, -10, c.scene.trunk, 3)
    ..inked(Path()..addRect(const Rect.fromLTWH(-16, -24, 32, 16)), c.scene.palm, c.ink, 1.3)
    ..box(-4, -20, 8, 12, c.scene.windowDark, 1)
    ..inked(polygon(const [(-25, -21), (0, -43), (25, -21)]), c.scene.straw, c.ink, 1.3);
  for (final double x in const [-15.0, -5.0, 5.0, 15.0]) {
    canvas.line(x * 0.4, -37, x, -23, c.scene.leather, 1.2);
  }
}

void _pagoda(Canvas canvas, ArtPalette c) {
  Path roof(double y, double w) => Path()
    ..moveTo(-w, y)
    ..quadraticBezierTo(-w * 0.55, y - 2, -w * 0.45, y - 9)
    ..lineTo(w * 0.45, y - 9)
    ..quadraticBezierTo(w * 0.55, y - 2, w, y)
    ..close();
  final Color red = c.scene.houseRoofs.first;
  canvas
    ..line(0, -56, 0, -46, c.scene.gold, 2.4)
    ..inked(Path()..addRect(const Rect.fromLTWH(-14, -14, 28, 14)), c.scene.wall, c.ink, 1.3)
    ..box(-4, -11, 8, 11, c.scene.trunk, 1)
    ..inked(roof(-13, 24), red, c.ink, 1.3)
    ..inked(Path()..addRect(const Rect.fromLTWH(-9, -31, 18, 10)), c.scene.wall, c.ink, 1.3)
    ..box(-4, -29, 3, 6, c.scene.window)
    ..box(1, -29, 3, 6, c.scene.window)
    ..inked(roof(-30, 18), red, c.ink, 1.3)
    ..inked(roof(-39, 12), red, c.ink, 1.3);
}

void _volcano(Canvas canvas, ArtPalette c, Land land) {
  final (Color rock, Color lava) = land.colors(c).plants[1];
  canvas
    ..inked(polygon(const [(-26, 0), (-9, -36), (9, -36), (26, 0)]), rock, c.ink, 1.3)
    ..fillPath(
      polygon(const [(-9, -36), (9, -36), (12, -29), (8, -22), (4, -28), (0, -12), (-4, -27), (-9, -23), (-12, -29)]),
      lava,
    )
    ..disc(-2, -44, 5, c.scene.smoke.withValues(alpha: 0.75))
    ..disc(5, -52, 6.5, c.scene.smoke.withValues(alpha: 0.5));
}

void _igloo(Canvas canvas, ArtPalette c) {
  final Path dome = Path()
    ..moveTo(-22, 0)
    ..arcToPoint(const Offset(22, 0), radius: const Radius.circular(22))
    ..close();
  canvas
    ..inked(dome, c.white, c.ink, 1.3)
    ..save()
    ..clipPath(dome);
  for (final double y in const [-7.0, -14.0]) {
    canvas.line(-22, y, 22, y, c.scene.snowShade, 1.3);
  }
  for (final (double x, double y) in const [(-14.0, 0.0), (13.0, 0.0), (-7.0, -7.0), (6.0, -7.0), (0.0, -14.0)]) {
    canvas.line(x, y, x, y - 7, c.scene.snowShade, 1.3);
  }
  canvas
    ..restore()
    ..inked(
      Path()
        ..moveTo(-8, 0)
        ..arcToPoint(const Offset(8, 0), radius: const Radius.circular(8))
        ..close(),
      c.scene.warm,
      c.ink,
      1.3,
    );
}
