import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/track_art.dart';

/// A river that runs towards the viewer (Nick, 26.12.): a stream comes out of the far land to the line and widens over
/// the near land down to the edge of the screen. Every track crosses it on a small bridge; a drawbridge opens in two
/// leaves while a boat sails through. [width] is the river's width at the line; the canvas is on the ground.
class RiverPaint {
  RiverPaint(this.canvas, this.f, this.width);

  final Canvas canvas;
  final SceneFrame f;
  final double width;

  ArtPalette get c => f.colors;

  /// Where the stream comes into sight behind the line.
  static const double _source = 201;

  /// The near bank: the water in front of the line starts here, just under a track on the ground.
  static const double shore = SceneFrame.rail + 9;

  /// How far a bridge reaches past the water on each side.
  static const double _reach = 7;

  double get _bottom => f.view.bottom - f.lift + 12;

  /// The middle of the river at height [y]: it winds a little.
  double middle(double x, double y) => x + math.sin((y - shore) * 0.034) * 5;

  /// Half the width of the water at height [y].
  double half(double y) => y < shore
      ? width / 2 * (0.42 + 0.58 * ((y - _source) / (shore - _source)).clamp(0.0, 1.0))
      : width / 2 + (y - shore) * 0.085;

  /// Half the width of the opening in a track that crosses at height [y].
  double gap(double y) => half(math.max(y, shore)) + 2;

  /// The stream behind the line (what stands on the line hides it).
  void far(double x) => _water(x, _source, shore + 1);

  /// The river in front of the line.
  void near(double x) => _water(x, shore, _bottom);

  void _water(double x, double from, double to) {
    final List<Offset> left = [];
    final List<Offset> right = [];
    for (double y = from; y < to; y += 6) {
      left.add(Offset(middle(x, y) - half(y), y));
      right.add(Offset(middle(x, y) + half(y), y));
    }
    left.add(Offset(middle(x, to) - half(to), to));
    right.add(Offset(middle(x, to) + half(to), to));
    final Path water = Path()..addPolygon([...left, ...right.reversed], true);
    final Path banks = Path()
      ..addPolygon(left, false)
      ..addPolygon(right, false);
    canvas
      ..drawPath(banks, pen(c.ink, 5))
      ..fillPath(water, c.scene.water)
      ..save()
      ..clipPath(water)
      ..drawPath(banks, pen(c.white.withValues(alpha: 0.4), 5));
    // the water runs towards the viewer
    final double run = to - from;
    for (int i = 0; i < 7 && run > 40; i++) {
      final double y = from + (f.time * 22 + i * run / 7 + noise(i) * 30) % run;
      final double side = (noise(i * 3.1) - 0.5) * 1.3 * half(y);
      canvas.box(middle(x, y) + side - 0.9, y, 1.8, 6 + half(y) * 0.16, c.white.withValues(alpha: 0.5), 0.9);
    }
    canvas.restore();
  }

  /// The opening for the river in the wall under the highest track: from under the track at [top] (its heights at
  /// both ends of the opening) down to the ground.
  Path wallOpening(double x, double leftTop, double rightTop) {
    final double g = gap(shore) - 5;
    return Path()..addPolygon([
      Offset(x - g, leftTop),
      Offset(x + g, rightTop),
      Offset(x + g, shore + 2),
      Offset(x - g, shore + 2),
    ], true);
  }

  /// The edges of [opening], drawn after the wall.
  void wallEdges(Path opening) => canvas.drawPath(opening, pen(c.ink, 3));

  /// The track over the river from [from] to [to] (screen x); [height] gives the rail's height at a screen x.
  void span(double from, double to, double Function(double x) height) {
    if (to - from < 2) {
      return;
    }
    final List<Offset> points = [for (double x = from; x < to; x += 4) Offset(x, height(x)), Offset(to, height(to))];
    _deck(points);
  }

  void _deck(List<Offset> points) {
    final Path girder = Path()..addPolygon(points, false);
    canvas
      ..drawPath(girder.shift(const Offset(0, 11)), pen(c.ink, 6, cap: StrokeCap.butt))
      ..drawPath(girder.shift(const Offset(0, 11)), pen(c.scene.bridge, 3, cap: StrokeCap.butt));
    TrackArt.paintTrack(canvas, c, points);
  }

  /// The two ends of the bridge at height [y] over a river at [x]: where a span starts and ends.
  (double, double) ends(double x, double y) {
    final double m = middle(x, math.max(y, shore));
    final double g = gap(y) + _reach;
    return (m - g, m + g);
  }

  /// The raised drawbridge of one track: two leaves that swing up from the banks ([open] 0..1), each with a red end
  /// and a lamp that blinks at its hinge. [height] gives the rail's height at a screen x.
  void leaves(double x, double y, double open, double Function(double x) height, {required bool lit}) {
    final double m = middle(x, math.max(y, shore));
    final double g = gap(y);
    final double turn = _lift(open) * 1.12;
    for (final double side in const [-1, 1]) {
      final double hinge = m + side * g;
      final double at = height(hinge);
      final List<Offset> leaf = [
        for (double d = 0; d < g - 1; d += 4) Offset(-side * d, height(hinge - side * d) - at),
        Offset(-side * (g - 1), height(hinge - side * (g - 1)) - at),
      ];
      canvas
        ..save()
        ..translate(hinge, at)
        ..rotate(side * turn);
      _deck(leaf);
      final Offset tip = leaf.last;
      canvas
        ..box(tip.dx - 2.5, tip.dy - 2, 5, 14, c.ink, 1.5)
        ..box(tip.dx - 1.3, tip.dy - 0.8, 2.6, 11.6, c.scene.hurt, 1)
        ..restore();
      // the lamp at the hinge
      final bool on = lit == (side < 0);
      canvas
        ..box(hinge + side * 3 - 2, at - 15, 4, 16, c.ink, 1)
        ..inkedDisc(hinge + side * 3, at - 18, 4, on ? c.scene.hurt : c.scene.lamp.withValues(alpha: 0.6), c.ink);
      if (on) {
        canvas.disc(hinge + side * 3 - 1.1, at - 19.1, 1.2, c.white);
      }
    }
  }

  // A leaf goes up quickly at first, then it settles.
  static double _lift(double t) {
    final double u = 1 - t.clamp(0.0, 1.0);
    return 1 - u * u * u;
  }

  /// A small sailing boat with its keel at ([x], [y]).
  void boat(double x, double y, {double scale = 1}) {
    final double rock = math.sin(f.time * 2.2) * 0.07;
    canvas
      ..save()
      ..translate(x, y + math.sin(f.time * 2.2 + 1) * 1.2)
      ..rotate(rock)
      ..scale(scale)
      // mast, sails, hull
      ..box(-1.2, -30, 2.4, 26, c.ink)
      ..inked(polygon(const [(1.6, -29), (1.6, -8), (14, -8)]), c.white, c.ink)
      ..inked(polygon(const [(-1.6, -24), (-1.6, -8), (-9, -8)]), c.scene.bridge, c.ink)
      ..inked(polygon(const [(-15, -5), (16, -5), (11, 3), (-10, 3)]), c.scene.signPost, c.ink)
      ..box(-13.5, -5, 28, 2.4, c.white)
      // the wave it makes
      ..box(-17, 3.4, 34, 1.8, c.white.withValues(alpha: 0.7), 0.9)
      ..restore();
  }
}
