import 'dart:math' as math;
import 'dart:ui';

import '/app/garage/domain/entities/locomotive.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// The turning wheels of a locomotive. They are drawn every frame, everything else is one picture.
class LocoGear {
  const LocoGear(this.wheels, {this.rods = const [], this.front = false});

  /// Place and radius of every wheel.
  final List<(double, double)> wheels;

  /// Coupling rods: the first and the last wheel each of them joins.
  final List<(double, double)> rods;

  /// In front of the body (steam engines) or half hidden behind it.
  final bool front;

  static const LocoGear _bogies = LocoGear([(-19, 3.9), (-10.5, 3.9), (9, 3.9), (17.5, 3.9)]);
  static const LocoGear _heavy = LocoGear([(-21, 3.7), (-13.5, 3.7), (-6, 3.7), (6, 3.7), (13.5, 3.7), (21, 3.7)]);

  static LocoGear of(Locomotive l) => switch (l) {
    Locomotive.steam => const LocoGear([(-14, 7.4), (2, 7.4), (14.5, 3.6), (22, 3.6)], rods: [(-14, 2)], front: true),
    Locomotive.gold => const LocoGear(
      [(-20.5, 3.8), (-9, 6), (3, 6), (15, 6), (25, 3.2)],
      rods: [(-9, 15)],
      front: true,
    ),
    Locomotive.streamliner => const LocoGear(
      [(-21, 3.8), (-10, 6), (2, 6), (14, 6), (24, 3.4)],
      rods: [(-10, 14)],
      front: true,
    ),
    Locomotive.usa => const LocoGear(
      [(-19, 4.4), (-10, 4.4), (-1, 4.4), (9, 4.4), (18, 4.4), (26, 2.8)],
      rods: [(-19, -1), (9, 18)],
      front: true,
    ),
    Locomotive.swiss => const LocoGear(
      [(-23, 4.2), (-14.5, 4.2), (-6, 4.2), (7, 4.2), (15.5, 4.2), (24, 4.2)],
      rods: [(-23, -6), (7, 24)],
      front: true,
    ),
    Locomotive.shunter => const LocoGear([(-14, 5.2), (1, 5.2), (16, 5.2)], rods: [(-14, 16)], front: true),
    Locomotive.caravan => const LocoGear([(-20, 4.4), (-8, 5.6), (4, 5.6), (16, 5.6)], rods: [(-8, 16)], front: true),
    Locomotive.hauler || Locomotive.german => _heavy,
    Locomotive.titan => const LocoGear(
      [(-22, 5), (-11.5, 5), (0.5, 5), (11, 5), (21, 3)],
      rods: [(-22, -11.5), (0.5, 11)],
      front: true,
    ),
    Locomotive.manhattan => const LocoGear(
      [(-20.5, 3.8), (-9, 6), (3, 6), (15, 6), (25, 3.2)],
      rods: [(-9, 15)],
      front: true,
    ),
    Locomotive.pioneer => const LocoGear([(-24.5, 4.2), (-16.5, 4.2), (-4, 4.8), (13, 9)], front: true),
    Locomotive.zeppelin => const LocoGear([(-14, 4.2), (16, 4.2)]),
    Locomotive.himalaya => const LocoGear([(-12, 5.6), (2, 5.6), (16, 5.6)], rods: [(-12, 16)], front: true),
    Locomotive.fjord => const LocoGear(
      [(-23.5, 3.4), (-14.5, 5), (-4, 5), (6.5, 5), (17, 5)],
      rods: [(-14.5, 17)],
      front: true,
    ),
    Locomotive.maglev => const LocoGear([]),
    _ => _bogies,
  };

  void paint(Canvas canvas, ArtPalette c, double rolled, Color? color) {
    for (final (double x, double r) in wheels) {
      if (r > 8) {
        _spokes(canvas, c, x, r, rolled / r, color ?? c.loco.wheel);
        continue;
      }
      paintWheel(canvas, c, x, -r, r, rolled / r, r > 4 ? color : null);
    }
    for (final (double from, double to) in rods) {
      final double r = wheels.firstWhere((w) => w.$1 == from).$2;
      final double dx = math.cos(rolled / r) * r * 0.36;
      final double y = math.sin(rolled / r) * r * 0.36 - r;
      canvas
        ..line(from + dx, y, to + dx, y, c.ink, 3.2)
        ..line(from + dx, y, to + dx, y, c.loco.frameLight, 1.6);
    }
  }

  // A wheel so big that its spokes show.
  void _spokes(Canvas canvas, ArtPalette c, double x, double r, double angle, Color color) {
    canvas
      ..disc(x, -r, r, c.ink)
      ..disc(x, -r, r * 0.86, color)
      ..disc(x, -r, r * 0.66, c.ink);
    for (int i = 0; i < 5; i++) {
      final double a = angle + i * math.pi / 5;
      final double dx = math.cos(a) * r * 0.7;
      final double dy = math.sin(a) * r * 0.7;
      canvas.line(x - dx, -r - dy, x + dx, -r + dy, color, 1.3);
    }
    canvas
      ..disc(x, -r, r * 0.24, color)
      ..disc(x, -r, r * 0.1, c.ink);
  }
}
