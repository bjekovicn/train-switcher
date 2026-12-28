import 'dart:math' as math;
import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/app/ride/domain/logic/ride_game.dart';
import '/core/theme/scene_colors.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/decor/roof_cover.dart';
import '/ui/shared/widgets/painting/side/decor/snow_paint.dart';
import '/ui/shared/widgets/painting/side/decor/station_decor.dart';
import '/ui/shared/widgets/painting/side/decor/window_light.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The pictures of the line: plain track, stations, and a whole junction with its arches and its cave.
abstract final class TrackArt {
  /// A junction's picture starts this far left of and above the split.
  static const double marginX = 14;
  static const double marginTop = 170;
  static const double _marginBottom = 172;

  static const double straightWidth = 600;

  static void paintTrack(Canvas canvas, ArtPalette c, List<Offset> points) {
    final Path path = Path()..addPolygon(points, false);
    final Path bed = path.shift(const Offset(0, 4.5));
    canvas
      ..drawPath(bed, pen(c.ink, 10, cap: StrokeCap.butt))
      ..drawPath(bed, pen(c.scene.trackSide, 7, cap: StrokeCap.butt))
      ..drawPath(path.shift(const Offset(0, 1.5)), pen(c.scene.trackTop, 2.6, cap: StrokeCap.butt));
  }

  static Sprite _straight(ArtPalette c) => SpriteCache.shared.get(
    'straight',
    straightWidth,
    14,
    (canvas, _) => paintTrack(canvas, c, const [Offset(0, 2), Offset(straightWidth, 2)]),
  );

  /// Plain track at height [y] from [from] to [to].
  static void straight(Canvas canvas, ArtPalette c, double from, double to, double y) {
    if (to <= from) {
      return;
    }
    final Sprite s = _straight(c);
    final Paint paint = Paint()..filterQuality = FilterQuality.low;
    // the picture is the same everywhere, so one piece is stretched over the whole stretch
    canvas.drawImageRect(
      s.image,
      Rect.fromLTWH(10, 0, 40, s.image.height.toDouble()),
      Rect.fromLTRB(from, y - 2, to, y + 12),
      paint,
    );
  }

  /// A station: one small house; its colour is the roof and the platform. (74, 54) of the picture is its foot. On its
  /// roof lies what falls in [world]; on holidays ([festive]) it has fairy lights.
  static Sprite station(ArtPalette c, World world, TrainColor color, {required bool festive}) =>
      SpriteCache.shared.get((world, 'station', (color, festive)), 148, 66, (canvas, _) {
        canvas.translate(74, 54);
        final Color base = c.car(color);
        final bool black = color == TrainColor.black;
        final Color line = c.line(color);
        canvas
          ..inked(roundedPath(-66, -3, 132, 9, 4.5), base, line)
          ..inked(roundedPath(-23, -31, 46, 28, 2), c.scene.wall, c.ink)
          ..box(-22.5, -7, 45, 4, c.scene.wallShade)
          ..drawRRect(stationWindows.first, Paint()..color = c.scene.window)
          ..drawRRect(stationWindows.last, Paint()..color = c.scene.window)
          ..drawRRect(
            RRect.fromLTRBAndCorners(
              -5,
              -21,
              5,
              -3,
              topLeft: const Radius.circular(5),
              topRight: const Radius.circular(5),
            ),
            Paint()..color = black ? c.scene.darkRoof : c.darker(base, 0.3),
          )
          ..inked(polygon(const [(-31, -29), (-20, -46), (20, -46), (31, -29)]), base, line)
          ..fillPath(
            polygon(const [(-20.6, -45), (20.6, -45), (22.5, -42), (-22.5, -42)]),
            c.lighter(base, black ? 0.28 : 0.4),
          );
        // only along the top: the colour of the roof is the colour of the station
        RoofCover.of(world)?.paint(canvas, c, const [(-25, -38.3), (-20, -46), (20, -46), (25, -38.3)]);
        if (world == World.winter) {
          paintIcicles(canvas, c);
        }
        if (festive) {
          paintFairyLights(canvas, c);
        }
        canvas
          ..inkedDisc(0, -36.5, 5.8, c.white, c.ink, 1)
          ..line(0, -40, 0, -36.5, c.ink, 1.3)
          ..line(0, -36.5, 2.6, -35.5, c.ink, 1.3);
      });

  /// The snow on top of a sign starts this far left of and above its panel.
  static const double signSnowMargin = 8;

  /// Snow along the upper edge of a sign; it never reaches the rows.
  static Sprite signSnow(ArtPalette c) {
    const double w = RideGame.signWidth / RideGame.signScale;
    return SpriteCache.shared.get('sign snow', w + signSnowMargin * 2, 20, (canvas, _) {
      canvas.translate(signSnowMargin, signSnowMargin);
      paintRoofSnow(canvas, c, const [(-2.5, 4), (0.5, -0.5), (6, -2.2), (w - 6, -2.2), (w - 0.5, -0.5), (w + 2.5, 4)]);
    });
  }

  /// A whole junction: the highest track on arches, the lowest in an open cave, all tracks. [offsets] are the heights
  /// of the tracks, [shape] goes 0 → 1 → 0 along a track.
  static Sprite junction(
    ArtPalette c,
    World world, {
    required List<double> offsets,
    required double length,
    required double Function(double x) shape,
  }) => SpriteCache.shared.get(
    (world, 'junction', offsets.length),
    length + marginX * 2,
    marginTop + _marginBottom,
    resolution: 2.2,
    (canvas, marks) {
      canvas.translate(marginX, marginTop);
      List<Offset> track(int arm, [double dy = 0]) => [
        for (double x = 0; x < length; x += 4) Offset(x, offsets[arm] * shape(x) + dy),
        Offset(length, dy),
      ];
      const double ground = 9;
      final WorldColors w = world.colors(c);
      final double highest = offsets.reduce(math.min);
      final double lowest = offsets.reduce(math.max);
      final double through = offsets.where((y) => y < lowest).reduce(math.max);
      if (highest < -20) {
        _arches(canvas, c, w, track(offsets.indexOf(highest), 6), highest, length, ground, shape);
      }
      if (lowest > 20) {
        _cave(canvas, marks, c, w, track(offsets.indexOf(lowest), 9), lowest, length, ground, through);
      }
      final List<int> order = [for (int a = 0; a < offsets.length; a++) a]
        ..sort((a, b) => offsets[b].abs().compareTo(offsets[a].abs()));
      for (final int a in order) {
        paintTrack(canvas, c, track(a));
      }
    },
  );

  // Only the highest track stands on arches; a lower one runs in front of them.
  static void _arches(
    Canvas canvas,
    ArtPalette c,
    WorldColors w,
    List<Offset> top,
    double height,
    double length,
    double ground,
    double Function(double x) shape,
  ) {
    const double bay = 78;
    final Path wall = Path()
      ..fillType = PathFillType.evenOdd
      ..addPolygon([...top, Offset(length, ground), Offset(0, ground)], true);
    for (double x = (length % bay) / 2; x < length - 10; x += bay) {
      final double left = x + 6;
      final double right = x + bay - 6;
      final double y = height * math.min(shape(left), shape(right)) + 15;
      if (y > ground - 14) {
        continue;
      }
      final double rise = math.min((right - left) / 2, ground - y - 1);
      wall
        ..moveTo(left, ground)
        ..lineTo(left, y + rise)
        ..arcTo(Rect.fromLTRB(left, y, right, y + rise * 2), math.pi, math.pi, false)
        ..lineTo(right, ground)
        ..close();
    }
    canvas
      ..drawPath(wall, pen(c.ink, 3))
      ..drawPath(wall, Paint()..shader = verticalShade(height, ground, w.stone));
  }

  static void _cave(
    Canvas canvas,
    SpriteMarks marks,
    ArtPalette c,
    WorldColors w,
    List<Offset> floor,
    double depth,
    double length,
    double ground,
    double through,
  ) {
    final Path cave = Path()..addPolygon(floor, true);
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(-marginX, ground, length + marginX, 400))
      ..drawPath(cave, pen(c.ink, 3))
      ..drawPath(cave, Paint()..shader = verticalShade(ground, depth, [c.lighter(w.cave, 0.1), w.cave]))
      ..restore()
      ..box(6, ground, length - 12, 7.5, c.ink)
      ..box(6, ground, length - 12, 5.5, w.top);
    // on both sides of the lowest station, over the roofs of its trains; with four tracks they hang from the track above
    final double middle = length / 2;
    marks.lamps.addAll(
      through > 20
          ? [Offset(middle - 50, through + 8), Offset(middle + 50, through + 8)]
          : [Offset(middle - 62, ground + 7), Offset(middle + 62, ground + 7)],
    );
  }
}
