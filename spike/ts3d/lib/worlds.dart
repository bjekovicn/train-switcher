import 'dart:math' as math;

import 'package:vector_math/vector_math.dart';

/// '#RRGGBB' as a linear colour, the space the shaders work in.
Vector3 linear(int rgb) {
  double c(int v) {
    final double s = v / 255;
    return s <= 0.04045 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return Vector3(c((rgb >> 16) & 255), c((rgb >> 8) & 255), c(rgb & 255));
}

/// One row of scenery: tries per 10 units of line, distance from the line, size.
class PropRow {
  const PropRow(this.model, this.tries, this.x0, this.x1, this.s0, this.s1, [this.tint]);

  final String model;
  final double tries;
  final double x0;
  final double x1;
  final double s0;
  final double s1;
  final int? tint;
}

class World {
  World({
    required int top,
    required int mid,
    required int hor,
    required int sun,
    required this.sunAt,
    required int g1,
    required int g2,
    required int g3,
    required int hemiSky,
    required int hemiGround,
    required this.hemi,
    required int light,
    required this.lightPower,
    required int s1,
    required int s2,
    required this.amp,
    required this.stars,
    required this.aurora,
    required this.city,
    required this.cloud,
    required int halo,
    required this.props,
    this.snow = 0,
  }) : top = linear(top),
       mid = linear(mid),
       hor = linear(hor),
       sun = linear(sun),
       g1 = linear(g1),
       g2 = linear(g2),
       g3 = linear(g3),
       hemiSky = linear(hemiSky),
       hemiGround = linear(hemiGround),
       light = linear(light),
       s1 = linear(s1),
       s2 = linear(s2),
       halo = linear(halo);

  final Vector3 top, mid, hor, sun, g1, g2, g3, hemiSky, hemiGround, light, s1, s2, halo;
  final Vector2 sunAt;
  final double hemi, lightPower, amp, stars, aurora, city, cloud, snow;
  final List<PropRow> props;
}

final List<World> worlds = [
  World(
    top: 0x0A1B52, mid: 0x2C62C9, hor: 0x8CC8F5, sun: 0xFFF1C4, sunAt: Vector2(0.42, 0.3),
    g1: 0x3DB07A, g2: 0x2F9C6C, g3: 0x6B7A5A,
    hemiSky: 0xB4D2FF, hemiGround: 0x3A7274, hemi: 1.85, light: 0xFFE3B0, lightPower: 2.3,
    s1: 0x4F86CF, s2: 0x2B5FA8, amp: 1, stars: 0.5, aurora: 0, city: 0, cloud: 0.25, halo: 0xFFC766,
    props: const [
      PropRow('pine', 7, 7, 60, 0.8, 1.5), PropRow('pine', 2, 5.6, 9, 0.6, 0.9), PropRow('bush', 3, 4.4, 30, 0.6, 1.2),
      PropRow('rock', 1.4, 4.6, 34, 0.6, 1.6), PropRow('flower', 5, 3.4, 16, 0.8, 1.3), PropRow('cabin', 0.3, 15, 24, 1, 1.3),
      PropRow('mount', 0.5, 58, 90, 1.2, 2.2),
    ],
  ),
  World(
    top: 0x7A2F9A, mid: 0xFF7A5C, hor: 0xFFD592, sun: 0xFFF6CF, sunAt: Vector2(0.3, 0.16),
    g1: 0xEFA35C, g2: 0xE58F4A, g3: 0xC97843,
    hemiSky: 0xFFC9A8, hemiGround: 0xA8553F, hemi: 1.5, light: 0xFFE0A0, lightPower: 2.3,
    s1: 0xE9805C, s2: 0xC2583F, amp: 1.25, stars: 0, aurora: 0, city: 0, cloud: 0.5, halo: 0xFFD27A,
    props: const [
      PropRow('mesa', 0.8, 26, 74, 0.9, 2.2), PropRow('butte', 1.1, 15, 46, 0.8, 1.7), PropRow('cactus', 2.4, 5.2, 34, 0.7, 1.25),
      PropRow('rock', 2, 4.6, 30, 0.6, 1.5, 0xFFB08A),
    ],
  ),
  World(
    top: 0x070B33, mid: 0x1C2F86, hor: 0x7FA6EC, sun: 0xF4F8FF, sunAt: Vector2(-0.35, 0.33),
    g1: 0xE3EEFF, g2: 0xCFE0FA, g3: 0xA9BEE4,
    hemiSky: 0xA9C6FF, hemiGround: 0x6A7FC4, hemi: 1.6, light: 0xE6EEFF, lightPower: 1.5,
    s1: 0x5F86D6, s2: 0x3A5BB4, amp: 1, stars: 1, aurora: 1, city: 0, cloud: 0, halo: 0xFFC766, snow: 1,
    props: const [
      PropRow('snowpine', 6, 7, 60, 0.8, 1.6), PropRow('snowpine', 1.5, 5.6, 9, 0.5, 0.8), PropRow('crystal', 1, 5, 26, 0.6, 1.4),
      PropRow('igloo', 0.4, 13, 26, 0.9, 1.3), PropRow('rock', 0.8, 4.8, 30, 0.6, 1.3), PropRow('mount', 0.5, 58, 90, 1.2, 2.2),
    ],
  ),
  World(
    top: 0x1277DB, mid: 0x4DBCF5, hor: 0xD8F6F4, sun: 0xFFFFFF, sunAt: Vector2(0.4, 0.38),
    g1: 0x5CD08A, g2: 0x48C07C, g3: 0xF2D79A,
    hemiSky: 0xD8F3FF, hemiGround: 0x5DAA8E, hemi: 1.75, light: 0xFFF3CF, lightPower: 2.5,
    s1: 0x8FD6E6, s2: 0x5DBBD0, amp: -1, stars: 0, aurora: 0, city: 0, cloud: 1, halo: 0xFFFFFF,
    props: const [
      PropRow('palm', 3.4, 5.2, 16, 0.85, 1.3), PropRow('bush', 2, 4.4, 15, 0.6, 1.1), PropRow('flower', 5, 3.4, 13, 0.8, 1.3),
      PropRow('hut', 0.4, 12.5, 15, 0.9, 1.1), PropRow('isle', 0.6, 44, 90, 0.8, 1.8), PropRow('boat', 0.7, 27, 60, 0.9, 1.6),
    ],
  ),
  World(
    top: 0x120A3A, mid: 0x4A1E9E, hor: 0xFF5FA8, sun: 0xFFD9F0, sunAt: Vector2(-0.3, 0.2),
    g1: 0x2A2170, g2: 0x251C66, g3: 0x3B2F8F,
    hemiSky: 0xA99BFF, hemiGround: 0x5A2F9E, hemi: 1.6, light: 0xFFC6F0, lightPower: 1.7,
    s1: 0x7A3FC4, s2: 0x46259A, amp: 0, stars: 0.6, aurora: 0, city: 1, cloud: 0, halo: 0x6FE9FF,
    props: const [
      PropRow('tower', 1.5, 20, 56, 0.7, 1.7), PropRow('block', 1.5, 18, 48, 0.8, 1.5), PropRow('neon', 1, 5, 14, 0.8, 1.1),
    ],
  ),
];
