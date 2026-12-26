import 'dart:math' as math;
import 'dart:ui';

import '/core/theme/scene_colors.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/plant_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The pictures of the worlds: plants, the three repeating layers of hills, and the earth.
abstract final class WorldArt {
  /// Size of a layer of hills; it repeats sideways.
  static const double layerWidth = 1200;
  static const double layerHeight = 210;

  /// Size of the piece of earth under the line; it repeats sideways too.
  static const double earthWidth = 960;
  static const double earthHeight = 300;

  static Sprite plant(ArtPalette c, World world, int kind) {
    final Size size = plantSize(world, kind);
    return SpriteCache.shared.get((world, 'plant', kind), size.width, size.height, (canvas, _) {
      canvas.translate(size.width / 2, size.height - 1);
      paintPlant(canvas, c, world, kind);
    });
  }

  static double _wave(double x, int seed, List<(int, double)> parts) {
    double sum = 0;
    for (int i = 0; i < parts.length; i++) {
      final (int k, double a) = parts[i];
      sum += math.sin(x / layerWidth * math.pi * 2 * k + noise(seed + i) * math.pi * 2) * a;
    }
    return sum;
  }

  // Height of the hills above the bottom of layer [depth] (0 far, 2 near).
  static double _ridge(World world, int depth, double x) {
    if (depth == 2) {
      return 34 + _wave(x, 27, const [(2, 11), (3, 5)]);
    }
    if (world == World.summer) {
      return depth == 1 ? 50 : 50 + math.max(0, _wave(x, 5, const [(2, 30), (3, 12)]));
    }
    if (world == World.desert) {
      return depth == 1
          ? 58 + _wave(x, 8, const [(2, 13), (3, 7)])
          : 64 + 58 * (_wave(x, 3, const [(2, 5), (5, 4)]) - 0.5).clamp(0.0, 1.0);
    }
    return depth == 1 ? 66 + _wave(x, 17, const [(2, 15), (3, 8)]) : 98 + _wave(x, 10, const [(2, 20), (3, 14)]);
  }

  static Sprite layer(ArtPalette c, World world, int depth) => SpriteCache.shared.get(
    (world, 'layer', depth),
    layerWidth,
    layerHeight,
    resolution: depth == 2 ? 2 : 1.4,
    (canvas, marks) {
      if (world == World.city && depth < 2) {
        _skyline(canvas, marks, c, depth);
      } else if (world == World.winter && depth == 0) {
        _snowPeaks(canvas, c);
      } else {
        _hills(canvas, marks, c, world, depth);
      }
    },
  );

  static void _hills(Canvas canvas, SpriteMarks marks, ArtPalette c, World world, int depth) {
    final Color base = world.colors(c).layers[depth];
    final Path hills = Path()..moveTo(0, layerHeight);
    for (double x = 0; x <= layerWidth; x += 4) {
      hills.lineTo(x, layerHeight - _ridge(world, depth, x));
    }
    hills
      ..lineTo(layerWidth, layerHeight)
      ..close();
    canvas.drawPath(
      hills,
      Paint()..shader = verticalShade(layerHeight - 130, layerHeight, [c.lighter(base, 0.14), base]),
    );
    if (world == World.summer && depth == 1) {
      _sea(canvas, c);
    }
    if (depth == 2) {
      _village(canvas, marks, c, world);
    }
  }

  // Waves and two sailing boats.
  static void _sea(Canvas canvas, ArtPalette c) {
    for (int i = 0; i < 26; i++) {
      canvas.box(
        noise(i) * layerWidth,
        layerHeight - 44 + noise(i * 3) * 30,
        16 + noise(i * 5) * 20,
        1.6,
        c.white.withValues(alpha: 0.5),
        0.8,
      );
    }
    for (final double x in const [260, 830]) {
      canvas
        ..fillPath(polygon([(x, layerHeight - 88), (x + 20, layerHeight - 54), (x, layerHeight - 54)]), c.white)
        ..fillPath(
          polygon([
            (x - 14, layerHeight - 51),
            (x + 20, layerHeight - 51),
            (x + 13, layerHeight - 43),
            (x - 8, layerHeight - 43),
          ]),
          c.loco.steam.main,
        );
    }
  }

  // Plain blocks, a few with a pointed top; the windows of the nearer ones light up one by one.
  static void _skyline(Canvas canvas, SpriteMarks marks, ArtPalette c, int depth) {
    final Color base = World.city.colors(c).layers[depth];
    double x = 0;
    for (int i = 0; x < layerWidth - 10; i++) {
      final double w = math.min(layerWidth - x, 44 + noise(i * 3 + depth) * 34);
      final double h = depth == 1 ? 62 + noise(i * 7 + 5) * 62 : 104 + noise(i * 7) * 74;
      final Color color = i.isOdd ? base : c.lighter(base, 0.12);
      canvas.box(x, layerHeight - h, w + 1, h, color);
      if (noise(i * 11 + depth) > 0.8) {
        canvas.fillPath(
          polygon([(x + w * 0.3, layerHeight - h), (x + w / 2, layerHeight - h - 22), (x + w * 0.7, layerHeight - h)]),
          color,
        );
      }
      if (depth == 1) {
        for (int k = 0; k < 12; k++) {
          final Rect window = Rect.fromLTWH(x + w * (0.2 + (k % 3) * 0.26), layerHeight - h + 12 + (k ~/ 3) * 15, 5, 7);
          canvas.drawRect(window, Paint()..color = c.scene.windowDark.withValues(alpha: 0.55));
          marks.windows.add(window);
        }
      }
      x += w;
    }
  }

  static void _snowPeaks(Canvas canvas, ArtPalette c) {
    final Color base = World.winter.colors(c).layers[0];
    for (final (double at, double h, double half) in const [
      (90.0, 128.0, 150.0),
      (290.0, 170.0, 190.0),
      (520.0, 120.0, 150.0),
      (720.0, 178.0, 200.0),
      (930.0, 138.0, 165.0),
      (1110.0, 165.0, 185.0),
    ]) {
      for (final double shift in const [-layerWidth, 0, layerWidth]) {
        final double x = at + shift;
        final double top = layerHeight - h;
        canvas
          ..fillPath(polygon([(x - half, layerHeight), (x, top), (x + half, layerHeight)]), base)
          ..fillPath(
            polygon([
              (x, top),
              (x + half * 0.3, layerHeight - h * 0.7),
              (x + half * 0.08, layerHeight - h * 0.62),
              (x - half * 0.12, layerHeight - h * 0.72),
              (x - half * 0.3, layerHeight - h * 0.7),
            ]),
            c.white,
          );
      }
    }
  }

  // The nearest hills: small trees and a few houses whose windows light up.
  static void _village(Canvas canvas, SpriteMarks marks, ArtPalette c, World world) {
    final int count = switch (world) {
      World.spring => 12,
      World.summer || World.desert => 7,
      World.autumn => 15,
      World.winter => 14,
      World.city => 10,
    };
    final List<double> houses = world == World.desert ? const [] : const [150, 188, 640, 682, 1010];
    final bool oneKind = world == World.summer || world == World.desert || world == World.city;
    double ground(double x) => layerHeight - _ridge(world, 2, x) + 2;
    for (int i = 0; i < count; i++) {
      final double x = (i + 0.3 + noise(i * 3 + world.index) * 0.4) * layerWidth / count;
      if (houses.any((h) => (h - x).abs() < 30)) {
        continue;
      }
      canvas
        ..save()
        ..translate(x, ground(x))
        ..scale(0.56);
      paintPlant(canvas, c, world, oneKind ? 0 : i % 2);
      canvas.restore();
    }
    for (int i = 0; i < houses.length; i++) {
      final double x = houses[i];
      final double y = ground(x);
      final Color roof = world == World.winter ? c.white : c.scene.houseRoofs[i % 2];
      canvas
        ..box(x - 10, y - 13, 20, 15, c.scene.wall)
        ..fillPath(polygon([(x - 13, y - 12), (x - 5, y - 22), (x + 5, y - 22), (x + 13, y - 12)]), roof);
      marks.windows
        ..add(Rect.fromLTWH(x - 6, y - 9, 4, 4.5))
        ..add(Rect.fromLTWH(x + 2, y - 9, 4, 4.5));
    }
  }

  /// Plain earth with two soft bands and the surface of the world on top.
  static Sprite earth(ArtPalette c, World world) =>
      SpriteCache.shared.get((world, 'earth'), earthWidth, earthHeight, resolution: 2, (canvas, _) {
        final WorldColors w = world.colors(c);
        canvas
          ..translate(0, 8)
          ..drawRect(
            const Rect.fromLTWH(0, 0, earthWidth, earthHeight),
            Paint()..shader = verticalShade(0, 230, w.earth),
          );
        double sway(double x, int k, double phase) => math.sin(x / earthWidth * math.pi * 2 * k + phase);
        for (final (double y, double a) in const [(62.0, 0.08), (128.0, 0.1)]) {
          final Path band = Path()..moveTo(0, earthHeight);
          for (double x = 0; x <= earthWidth; x += 12) {
            band.lineTo(x, y + sway(x, 2, y) * 7);
          }
          band
            ..lineTo(earthWidth, earthHeight)
            ..close();
          canvas.fillPath(band, c.ink.withValues(alpha: a));
        }
        final Path grass = Path()..moveTo(0, -1);
        for (double x = 0; x <= earthWidth; x += 12) {
          grass.lineTo(x, 8 + sway(x, 8, 0) * 2.2);
        }
        grass
          ..lineTo(earthWidth, -1)
          ..close();
        canvas
          ..fillPath(grass, w.top)
          ..box(0, -1, earthWidth, 2.2, c.white.withValues(alpha: 0.28));
      });

  /// The bottom colour of the earth, for what lies deeper than its picture.
  static Color deepEarth(ArtPalette c, World world) =>
      Color.alphaBlend(c.ink.withValues(alpha: 0.18), world.colors(c).earth[1]);

  /// Everything of a world, one picture per call, so it can be made ahead of time without a stutter.
  static List<void Function()> all(ArtPalette c, World world) => [
    () => earth(c, world),
    for (int d = 0; d < 3; d++) () => layer(c, world, d),
    for (int k = 0; k < 2; k++) () => plant(c, world, k),
  ];
}
