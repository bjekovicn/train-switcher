import 'dart:math' as math;
import 'dart:ui';

import '/app/junction/domain/logic/junction_levels.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Where everything lies on one section of the Junction map (10 levels, [width] × [height], y down): the line comes
/// out of the mountains at the bottom left, winds up through the levels and leaves into a tunnel at the top left, so
/// every section fits on the one before.
abstract final class MapLayout {
  static const double width = 400;
  static const double height = 770;

  /// The top of the map, over the last section.
  static const double endHeight = 330;

  /// Where the line enters and leaves a section.
  static const double gateX = 60;

  /// The foot of the mountains at the top of a section; their peaks stand in the next one.
  static const double mountainFoot = 40;

  static const Rect sign = Rect.fromLTWH(112, 674, 276, 52);
  static const Rect goal = Rect.fromLTWH(112, 50, 276, 58);

  /// The middle of each of the 10 levels.
  static const List<Offset> stops = [
    Offset(98, 590),
    Offset(200, 598),
    Offset(316, 582),
    Offset(256, 448),
    Offset(120, 462),
    Offset(104, 318),
    Offset(204, 332),
    Offset(318, 308),
    Offset(258, 176),
    Offset(126, 188),
  ];

  // The line through the stops, with the bends between the rows; a stop is a point that is in [stops].
  static const List<Offset> _through = [
    Offset(gateX, height + 40),
    Offset(gateX, 700),
    Offset(46, 634),
    Offset(98, 590),
    Offset(200, 598),
    Offset(316, 582),
    Offset(364, 520),
    Offset(332, 456),
    Offset(256, 448),
    Offset(120, 462),
    Offset(46, 436),
    Offset(36, 366),
    Offset(104, 318),
    Offset(204, 332),
    Offset(318, 308),
    Offset(364, 248),
    Offset(334, 186),
    Offset(258, 176),
    Offset(126, 188),
    Offset(66, 150),
    Offset(gateX, 90),
    Offset(gateX, mountainFoot - 8),
  ];

  /// The line in 11 legs: leg i ends at stop i, the last one runs into the tunnel.
  static final List<List<Offset>> legs = _legs();

  static List<List<Offset>> _legs() {
    final List<List<Offset>> all = [];
    List<Offset> leg = [_through.first];
    for (int i = 0; i < _through.length - 1; i++) {
      final Offset a = _through[math.max(0, i - 1)];
      final Offset b = _through[i];
      final Offset c = _through[i + 1];
      final Offset d = _through[math.min(_through.length - 1, i + 2)];
      // Catmull-Rom as a Bézier curve; the handles follow the length of the piece, so it never loops
      final double l = (c - b).distance;
      final Offset h1 = b + (c - a) / math.max(1, (c - a).distance) * l * 0.36;
      final Offset h2 = c - (d - b) / math.max(1, (d - b).distance) * l * 0.36;
      for (int k = 1; k <= 14; k++) {
        final double t = k / 14;
        final double u = 1 - t;
        leg.add(b * (u * u * u) + h1 * (3 * u * u * t) + h2 * (3 * u * t * t) + c * (t * t * t));
      }
      if (stops.contains(c)) {
        all.add(leg);
        leg = [c];
      }
    }
    return all..add(leg);
  }

  /// Things that stand beside the line in section [index]: two kinds of plants (0, 1), always at the same places.
  static List<(Offset, int)> plants(int index) {
    final List<(Offset, int)> all = [];
    final List<Offset> line = [for (final List<Offset> l in legs) ...l];
    for (int row = 0; row < 19; row++) {
      for (int col = 0; col < 11; col++) {
        final int n = index * 1000 + row * 10 + col;
        final Offset at = Offset(-10 + col * 40 + noise(n) * 26, 66 + row * 37 + noise(n + 0.5) * 26);
        final Rect body = Rect.fromLTRB(at.dx - 15, at.dy - 46, at.dx + 15, at.dy + 3);
        final bool taken =
            noise(n + 0.25) < 0.35 ||
            sign.inflate(8).overlaps(body) ||
            goal.inflate(8).overlaps(body) ||
            houses.any((h) => Rect.fromCenter(center: h.translate(0, -18), width: 62, height: 56).overlaps(body)) ||
            stops.any((s) => Rect.fromLTRB(s.dx - 48, s.dy - 30, s.dx + 48, s.dy + 62).overlaps(body)) ||
            all.any((o) => (o.$1 - at).distance < 34) ||
            line.any((p) => body.inflate(12).contains(p));
        if (!taken) {
          all.add((at, noise(n + 0.75) < 0.6 ? 0 : 1));
        }
      }
    }
    return all;
  }

  /// The foot of the buildings of a section.
  static const List<Offset> houses = [Offset(318, 538), Offset(192, 540), Offset(192, 266), Offset(320, 262)];

  /// How many sections the map has: the chapters, and one for every 10 extra lines up to the one with [next].
  static int sections(int next) {
    final int extra = next - JunctionLevels.fixed.length;
    return JunctionLevels.chapters + (extra <= 0 ? 0 : (extra - 1) ~/ 10 + 1);
  }

  /// How far a level's stop is from the bottom of the map.
  static double fromBottom(int number) =>
      ((number - 1) ~/ stops.length + 1) * height - stops[(number - 1) % stops.length].dy;
}
