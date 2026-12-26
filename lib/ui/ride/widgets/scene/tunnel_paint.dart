import 'dart:math' as math;
import 'dart:ui';

import '/app/ride/domain/logic/ride_game.dart';
import '/ui/ride/widgets/scene/ride_scene.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/scene/sky_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/track_art.dart';

/// A tunnel is a whole mountain cut open; the next world waits behind it. Deep inside, the mountain fills the screen,
/// so the new world stays a surprise until the exit. The canvas is on the ground.
void paintTunnels(Canvas canvas, SceneFrame f, RideGame game, RideScene scene, {required double slowLeft}) {
  final ArtPalette c = f.colors;
  for (final Junction j in game.junctions) {
    final (double, double)? t = j.tunnel;
    if (t == null || t.$1 > f.to + 160 || t.$2 < f.from - 160) {
      continue;
    }
    _mountain(canvas, f, f.x(t.$1), f.x(t.$2), ends: true);
    if (scene.tunnel != t || scene.dark <= 0) {
      continue;
    }
    final Rect all = Rect.fromLTRB(f.view.left - 10, f.view.top - 60, f.view.right + 10, f.view.bottom + 60);
    canvas.saveLayer(all, Paint()..color = c.white.withValues(alpha: scene.dark));
    canvas.drawRect(
      Rect.fromLTRB(all.left, SceneFrame.rail + 9, all.right, all.bottom),
      Paint()..color = c.scene.tunnelDark.withValues(alpha: 0.66),
    );
    _mountain(canvas, f, f.view.left - 400, f.view.right + 400, ends: false);
    canvas.restore();
    paintSkyClock(canvas, f, Offset(f.view.left + f.view.width * 0.52, 88), scene.slow, slowLeft);
  }
}

void _mountain(Canvas canvas, SceneFrame f, double from, double to, {required bool ends}) {
  final ArtPalette c = f.colors;
  final double top = f.view.top - f.lift - 20;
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
  if (!ends) {
    return;
  }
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
