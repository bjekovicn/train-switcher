import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Where the lever stands, from the middle of its switch.
const Offset boardLever = Offset(-30, 34);

/// A switch with its lever: an arrow the way the trains go, and a lever that stands up or down with it. [side] is the
/// way it points (0 upper, 1 lower, in between while it moves), [pulse] fades from 1 to 0 after a tap.
void paintBoardSwitch(
  Canvas canvas,
  ArtPalette c,
  Offset at, {
  required double angle,
  required double side,
  double pulse = 0,
  double alpha = 1,
}) {
  Color a(Color x) => x.withValues(alpha: x.a * alpha);
  canvas
    ..save()
    ..translate(at.dx + boardLever.dx, at.dy + boardLever.dy)
    ..inked(roundedPath(-16, -18, 32, 31, 9), a(c.scene.signPanel), a(c.white))
    ..save()
    ..translate(0, 5)
    ..rotate(-0.55 + 1.1 * side)
    ..line(0, 0, 0, -13, a(c.scene.leverRod), 3)
    ..disc(0, -15.5, 4.6, a(c.scene.gold))
    ..restore()
    ..drawArc(const Rect.fromLTRB(-6, 0, 6, 12), math.pi, math.pi, true, Paint()..color = a(c.app.leverBase))
    ..box(-10, 6, 20, 3.5, a(c.app.leverBase), 1.7)
    ..restore()
    ..save()
    ..translate(at.dx, at.dy);
  if (pulse > 0) {
    canvas.drawCircle(Offset.zero, 21 + (1 - pulse) * 11, pen(c.scene.gold.withValues(alpha: pulse), 4));
  }
  final Path arrow = polygon(const [(-8.5, -1.9), (2, -1.9), (2, -6.5), (10.5, 0), (2, 6.5), (2, 1.9), (-8.5, 1.9)]);
  canvas
    ..disc(0, 2.5, 17.5, a(c.ink))
    ..inkedDisc(0, 0, 16, a(c.white), a(c.ink), 1.7)
    ..rotate(angle)
    ..drawPath(arrow, pen(a(c.ink), 1.5))
    ..fillPath(arrow, a(c.ink))
    ..restore();
}
