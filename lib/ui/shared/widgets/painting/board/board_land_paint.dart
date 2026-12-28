import 'dart:math' as math;
import 'dart:ui';

import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/railway/domain/logic/vec.dart';
import '/core/theme/scene_colors.dart';
import '/ui/shared/widgets/painting/board/board_switch_paint.dart';
import '/ui/shared/widgets/painting/land/land.dart';
import '/ui/shared/widgets/painting/land/land_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// The board is painted this far past the stage, on phones wider or higher than it.
const double boardOverscan = 220;

/// The land a map lies in (Nick, 28.12.: levels in different lands), in the evening: darker than on the map of the
/// levels, so the rails, the trains and the stations are what shines. Plants and buildings stand only where there is no
/// track, station, lever or text.
void paintBoardLand(Canvas canvas, ArtPalette c, Land land, TrackMap map, Size size) {
  final Rect all = (Offset.zero & size).inflate(boardOverscan);
  final LandColors colors = land.colors(c);
  paintLandGround(canvas, c, land, all, land.index * 100);
  final (List<Offset> houses, List<(Offset, int)> plants) = _places(map, size, land.index);
  final List<(double, void Function())> things = [
    for (final (int i, Offset at) in houses.indexed) (at.dy, () => paintLandBuilding(canvas, c, land, at, i)),
    for (final (Offset at, int kind) in plants) (at.dy, () => paintLandPlant(canvas, c, land, at, kind)),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  for (final (_, void Function() paint) in things) {
    paint();
  }
  // the evening: the colours of the board over everything, thinner in the middle
  canvas.drawRect(
    all,
    Paint()
      ..shader = Gradient.radial(
        Offset(size.width / 2, size.height * 0.5),
        size.width * 0.66,
        [colors.board.first.withValues(alpha: 0.66), colors.board.last.withValues(alpha: 0.86)],
        const [0.1, 1],
      ),
  );
}

(List<Offset>, List<(Offset, int)>) _places(TrackMap map, Size size, int seed) {
  final List<Rect> taken = [
    // the texts at the top
    Rect.fromLTRB(-20, -boardOverscan, size.width + 20, 72),
    for (final TrackNode n in map.nodes.values)
      switch (n.type) {
        NodeType.station => Rect.fromLTRB(n.x - 14, n.y - 34, n.x + 70, n.y + 34),
        NodeType.switchNode => Rect.fromLTRB(n.x + boardLever.dx - 20, n.y - 24, n.x + 24, n.y + boardLever.dy + 18),
        NodeType.tunnel => Rect.fromLTRB(n.x - 54, n.y - 42, n.x + 12, n.y + 42),
        NodeType.merge => Rect.fromLTRB(n.x - 16, n.y - 16, n.x + 16, n.y + 16),
      },
  ];
  final List<Vec> line = [
    for (final TrackEdge e in map.edges.values)
      for (int i = 0; i < e.pts.length; i += 2) e.pts[i],
  ];
  bool free(Rect r) => !taken.any(r.overlaps) && !line.any((p) => r.inflate(17).contains(Offset(p.x, p.y)));
  final List<Offset> houses = [];
  final List<(Offset, int)> plants = [];
  for (int i = 0; i < 260; i++) {
    final double n = seed * 1000 + i + 0.5;
    final Offset at = Offset(-110 + noise(n) * (size.width + 220), 60 + noise(n + 0.21) * (size.height - 20));
    final bool house = houses.length < 5;
    final Rect r = house
        ? Rect.fromLTRB(at.dx - 30, at.dy - 50, at.dx + 31, at.dy + 4)
        : Rect.fromLTRB(at.dx - 14, at.dy - 42, at.dx + 14, at.dy + 3);
    if (!free(r)) {
      continue;
    }
    taken.add(house ? r.inflate(math.min(46, size.width)) : r.inflate(5));
    if (house) {
      houses.add(at);
    } else if (noise(n + 0.77) < 0.8) {
      plants.add((at, noise(n + 0.4) < 0.6 ? 0 : 1));
    }
    if (plants.length >= 46) {
      break;
    }
  }
  return (houses, plants);
}
