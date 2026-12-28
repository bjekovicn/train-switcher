import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/junction/widgets/menu/map/land/map_layout.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/plant_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The map is painted this far past its sides, on screens wider than the menus.
const double mapOverscan = 400;

const double _gauge = 5;

/// The land of [world] over [height]: flat, with a few large soft patches.
void paintMapLand(Canvas canvas, ArtPalette c, World world, double height, int seed) {
  final Color land = mapLand(c, world);
  final Rect all = Rect.fromLTRB(-mapOverscan, 0, MapLayout.width + mapOverscan, height + 1);
  canvas
    ..save()
    ..clipRect(all)
    ..drawRect(all, Paint()..color = land);
  final Paint light = Paint()..color = c.lighter(land, 0.1);
  final Paint dark = Paint()..color = c.darker(land, 0.07);
  for (int i = 0; i < 12; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(noise(seed + i * 3) * 520 - 60, (i + noise(seed + i * 5)) * height / 12),
        width: 150 + noise(seed + i * 7) * 130,
        height: 50 + noise(seed + i * 11) * 50,
      ),
      i.isEven ? light : dark,
    );
  }
  canvas.restore();
}

/// The colour of the land seen from above; the city stands on pavement.
Color mapLand(ArtPalette c, World world) => switch (world) {
  World.city => world.colors(c).layers[1],
  World.winter => world.colors(c).layers[2],
  _ => world.colors(c).top,
};

void paintMapPlants(Canvas canvas, ArtPalette c, World world, List<(Offset, int)> plants) {
  for (final (Offset at, int kind) in plants) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(0.72)
      ..drawOval(
        Rect.fromCenter(center: const Offset(2, 1), width: 30, height: 9),
        Paint()..color = c.ink.withValues(alpha: 0.16),
      );
    paintPlant(canvas, c, world, kind);
    canvas.restore();
  }
}

/// What people built in a world: houses, crates and containers of a freight yard in autumn, towers in the city.
void paintMapBuildings(Canvas canvas, ArtPalette c, World world) {
  for (final (int i, Offset at) in MapLayout.houses.indexed) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(0.88)
      ..box(-24, -3, 50, 7, c.ink.withValues(alpha: 0.16), 3.5);
    switch (world) {
      case World.city:
        _towers(canvas, c, i);
      case World.autumn:
        _containers(canvas, c, i);
      case World.desert:
        break;
      case World.spring || World.summer || World.winter:
        _house(canvas, c, i, world == World.winter);
    }
    canvas.restore();
  }
}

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

/// The whole line of a section; the first [done] legs have white rails, like the set way on a Junction board.
void paintMapLine(Canvas canvas, ArtPalette c, List<List<Offset>> legs, int done) {
  final Path line = PaintKit.offsetPath([for (final List<Offset> l in legs) ...l], 0);
  canvas
    ..drawPath(line, pen(c.scene.boardBed, 29))
    ..drawPath(line, pen(c.scene.boardBallast, 25));
  final Paint sleeper = Paint()..color = c.app.sleeper;
  for (final (int i, List<Offset> l) in legs.indexed) {
    PaintKit.sleepers(canvas, l, sleeper, 9.5, 3.8, 11, 5);
    for (final double side in const [-_gauge, _gauge]) {
      final Path rail = PaintKit.offsetPath(l, side);
      if (i < done) {
        canvas
          ..drawPath(rail, pen(c.ink, 5))
          ..drawPath(rail, pen(c.app.rail, 3.1));
      } else {
        canvas.drawPath(rail, pen(c.app.railOff, 2.4, cap: StrokeCap.butt));
      }
    }
  }
}

/// The mountains between two sections, their foot at [foot]. The line of the section below runs into the tunnel; the
/// next one comes out behind the peaks.
void paintMapMountains(Canvas canvas, ArtPalette c, double foot) {
  canvas
    ..save()
    ..translate(0, foot)
    ..box(-mapOverscan, -4, MapLayout.width + mapOverscan * 2, 9, c.ink.withValues(alpha: 0.18));
  final Color near = c.scene.mountainTop;
  final Color far = c.scene.mountain;
  for (double x = -mapOverscan; x < MapLayout.width + mapOverscan; x += 74) {
    final double h = 74 + noise(x) * 18;
    _peak(canvas, c, x + 37, h, 58, far);
  }
  for (double x = -mapOverscan - 14; x < MapLayout.width + mapOverscan; x += 74) {
    // the one with the tunnel is wide enough for it
    final bool gate = (x + 14) % 74 == -mapOverscan % 74 && (x - MapLayout.gateX).abs() < 37;
    _peak(canvas, c, gate ? MapLayout.gateX : x, gate ? 78 : 50 + noise(x + 3) * 20, gate ? 62 : 50, near);
  }
  Path arch(double d) => Path()
    ..moveTo(-21 - d, 2)
    ..lineTo(-21 - d, -22)
    ..arcToPoint(Offset(21 + d, -22), radius: Radius.circular(21 + d))
    ..lineTo(21 + d, 2)
    ..close();
  canvas
    ..translate(MapLayout.gateX, 0)
    ..inked(arch(6), World.spring.colors(c).stone.first, c.ink, 1.7)
    ..fillPath(arch(0), c.app.tunnel)
    ..restore();
}

void _peak(Canvas canvas, ArtPalette c, double x, double h, double half, Color color) {
  canvas
    ..inked(polygon([(x - half, 0), (x, -h), (x + half, 0)]), color, c.ink, 1.4)
    ..fillPath(
      polygon([
        (x, -h),
        (x + half * 0.3, -h * 0.7),
        (x + half * 0.1, -h * 0.62),
        (x - half * 0.1, -h * 0.72),
        (x - half * 0.3, -h * 0.7),
      ]),
      c.white,
    );
}
