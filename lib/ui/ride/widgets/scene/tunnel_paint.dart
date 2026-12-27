import 'dart:math' as math;
import 'dart:ui';

import '/app/ride/domain/logic/ride_game.dart';
import '/ui/ride/widgets/scene/ride_scene.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/track_art.dart';

/// A tunnel is a whole mountain cut open, from above the screen down to its bottom, and the next world waits behind
/// it. The mountain is the same from outside and from inside: it never grows. The canvas is on the ground.
void paintTunnels(Canvas canvas, SceneFrame f, RideGame game, RideScene scene, {required double slowLeft}) {
  for (final Junction j in game.junctions) {
    final (double, double)? t = j.tunnel;
    if (t == null || t.$1 > f.to + 160 || t.$2 < f.from - 160) {
      continue;
    }
    _mountain(canvas, f, f.x(t.$1), f.x(t.$2));
  }
}

/// Inside a tunnel it is dark, as it always was (Nick, 26.12.): the whole screen, and only the headlight shows the
/// line round the locomotive at [head] (screen). So the junction behind the tunnel is not seen before the train is
/// out. [dark] 0..1.
void paintTunnelDark(Canvas canvas, SceneFrame f, Offset head, double dark) {
  if (dark <= 0) {
    return;
  }
  final Color night = f.colors.scene.tunnelDark;
  final Offset centre = head.translate(44, -12);
  // how far the headlight shines
  const double r = 170;
  canvas.drawRect(
    f.view.inflate(80),
    Paint()
      ..shader = Gradient.radial(
        centre,
        r,
        [night.withValues(alpha: 0), night.withValues(alpha: 0.5 * dark), night.withValues(alpha: 0.95 * dark)],
        [18 / r, 0.7, 1],
      ),
  );
}

void _mountain(Canvas canvas, SceneFrame f, double from, double to) {
  final ArtPalette c = f.colors;
  final double top = f.view.top - f.lift - 20;
  final double bottom = f.view.bottom - f.lift + 20;
  final double a = math.max(from, f.view.left - 200);
  final double b = math.min(to, f.view.right + 200);
  const double foot = 178;
  Offset slope(double x, double side, int i, int seed) =>
      Offset(x + side * i / 7 * 70 + (noise(i * seed + 1) - 0.5) * 20, foot + (top - foot) * i / 7);
  final Path rock = Path()
    ..addPolygon([
      Offset(from, foot),
      for (int i = 1; i <= 7; i++) slope(from, 1, i, 3),
      for (int i = 7; i >= 1; i--) slope(to, -1, i, 5),
      Offset(to, foot),
    ], true);
  canvas
    ..drawPath(rock, pen(c.ink, 5))
    ..drawPath(rock, Paint()..shader = verticalShade(top, 180, [c.scene.mountainTop, c.scene.mountain]))
    ..save()
    ..clipPath(rock);
  final Path haze = Path()..moveTo(a, 200);
  for (double x = a; x <= b + 24; x += 24) {
    haze.lineTo(x, 40 + math.sin((x + f.camera) * 0.008) * 22);
  }
  canvas
    ..fillPath(
      haze
        ..lineTo(b + 24, 200)
        ..close(),
      c.scene.mountainHaze,
    )
    ..restore()
    // the rock under the line, down to the bottom of the screen
    ..box(a - 2.5, SceneFrame.rail + 9, b - a + 5, bottom - SceneFrame.rail, c.ink)
    ..drawRect(
      Rect.fromLTRB(a, SceneFrame.rail + 9, b, bottom),
      Paint()..shader = verticalShade(SceneFrame.rail, bottom, [c.scene.mountain, c.scene.tunnelDark]),
    )
    // the bore with its ribs and lamps
    ..box(a, 172, b - a, 12, c.ink)
    ..box(a, 174, b - a, 7, c.scene.tunnelEdge)
    ..box(a, 181, b - a, 41, c.scene.tunnelDark);
  const double step = 110;
  for (int i = ((f.camera + a) / step).floor(); i <= (f.camera + b) / step; i++) {
    final double x = f.x(i * step);
    if (x < from + 5 || x > to - 70) {
      continue;
    }
    canvas.box(x - 5, 181, 10, 41, c.scene.tunnelRib);
    paintGlow(canvas, c, x + 55, 187, 40, c.scene.lamp, 0.8, add: true);
    canvas.box(x + 48, 183, 14, 4, c.scene.lampLight, 2);
  }
  TrackArt.straight(canvas, c, a, b, SceneFrame.rail);
  for (final (double x, double side) in [(from, 1.0), (to, -1.0)]) {
    if (!f.sees(x, 40)) {
      continue;
    }
    canvas
      ..save()
      ..translate(x, 0)
      ..scale(side, 1)
      ..inked(
        Path()
          ..moveTo(-12, 231)
          ..lineTo(-12, 186)
          ..quadraticBezierTo(-12, 160, 14, 158)
          ..lineTo(14, 176)
          ..quadraticBezierTo(4, 180, 4, 192)
          ..lineTo(4, 231)
          ..close(),
        f.world.colors(c).stone[0],
        c.ink,
        2.2,
      )
      ..restore();
  }
}
