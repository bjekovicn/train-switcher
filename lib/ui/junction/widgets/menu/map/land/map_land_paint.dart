import 'dart:ui';

import '/ui/junction/widgets/menu/map/land/map_layout.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/land/land.dart';
import '/ui/shared/widgets/painting/land/land_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The map is painted this far past its sides, on screens wider than the menus.
const double mapOverscan = 400;

const double _gauge = 5;

/// The land under one section of the map over [height], also past its sides.
void paintMapLand(Canvas canvas, ArtPalette c, Land land, double height, int seed) =>
    paintLandGround(canvas, c, land, Rect.fromLTRB(-mapOverscan, 0, MapLayout.width + mapOverscan, height + 1), seed);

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
