import 'dart:math' as math;
import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/winter/snow_paint.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/winter/winter_passenger_paint.dart';

// Trains from the side. (0, 0) is the rail under the middle of the vehicle; every vehicle has the same floor, roof
// height and outline.

/// Every vehicle is drawn a little smaller than its place on the track, so a coupling shows between two of them.
const double trainScale = 0.92;

/// How far from its middle a vehicle's coupler is, and how high over the rail.
const double couplerReach = 18;
const double couplerHeight = 7;

void paintWheel(Canvas canvas, ArtPalette c, double x, double y, double r, double angle, [Color? color]) {
  final double dx = math.cos(angle) * r * 0.36;
  final double dy = math.sin(angle) * r * 0.36;
  canvas
    ..disc(x, y, r, c.ink)
    ..disc(x, y, r * 0.66, color ?? c.loco.wheel)
    ..disc(x + dx, y + dy, r * 0.16, c.ink)
    ..disc(x - dx, y - dy, r * 0.16, c.ink);
}

Sprite _carBody(ArtPalette c, TrainColor color) => SpriteCache.shared.get(('car', color), 48, 32, (canvas, _) {
  canvas.translate(24, 30);
  final Color base = c.car(color);
  final bool black = color == TrainColor.black;
  final Path body = Path()
    ..addRRect(
      RRect.fromLTRBAndCorners(
        -20,
        -25.5,
        20,
        -5.5,
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
        bottomLeft: const Radius.circular(3),
        bottomRight: const Radius.circular(3),
      ),
    );
  final Color roof = switch (color) {
    TrainColor.black => Color.lerp(c.scene.darkDoor, c.scene.darkGlow, 0.35)!,
    TrainColor.white => c.scene.whiteRoof,
    _ => c.lighter(base, 0.5),
  };
  canvas
    ..box(-16, -7, 32, 4, c.ink)
    ..inked(body, base, c.line(color))
    ..save()
    ..clipPath(body)
    ..box(-21, -26, 42, 4.6, roof)
    ..box(-21, -9, 42, 5, black ? base : c.darker(base, 0.26))
    ..restore()
    ..box(-16.5, -19.2, 33, 7.4, c.loco.windowFrame, 2.6);
  for (int i = 0; i < 4; i++) {
    canvas.box(-14.8 + i * 7.6, -17.8, 6.2, 4.6, c.loco.window, 1.2);
  }
});

/// The snow on the roof of a car, laid over its body in winter.
Sprite carSnow(ArtPalette c) => SpriteCache.shared.get('car snow', 48, 36, (canvas, _) {
  canvas.translate(24, 34);
  paintRoofSnow(canvas, c, const [(-19.5, -22), (-17, -24.8), (-14, -25.5), (14, -25.5), (17, -24.8), (19.5, -22)]);
});

/// A passenger car in the colour of its passengers. [x] is how far it has rolled, [bob] its small shake; [snow] lies
/// on its roof.
void paintSideCar(
  Canvas canvas,
  ArtPalette c,
  TrainColor color, {
  double x = 0,
  double bob = 0,
  double alpha = 1,
  bool snow = false,
}) {
  canvas
    ..save()
    ..scale(trainScale);
  if (alpha == 1) {
    for (final double w in const [-14, -7, 7, 14]) {
      paintWheel(canvas, c, w, -3.5, 3.5, x / 4);
    }
  }
  _carBody(c, color).paint(canvas, -24, -30 + bob, alpha: alpha, colors: c);
  if (snow) {
    carSnow(c).paint(canvas, -24, -34 + bob, alpha: alpha, colors: c);
  }
  canvas.restore();
}

/// The coupling between two vehicles: a buffer on each and a steel drawbar with a pin in the middle (Nick, 26.12.).
/// [front] is the coupler of the vehicle in front, [back] of the one behind it.
void paintCoupling(Canvas canvas, ArtPalette c, Offset front, Offset back) {
  final Offset mid = (front + back) / 2;
  canvas
    ..drawLine(front, back, pen(c.ink, 5.2))
    ..drawLine(front, back, pen(c.loco.frameLight, 2.2))
    ..disc(front.dx, front.dy, 2.5, c.ink)
    ..disc(back.dx, back.dy, 2.5, c.ink)
    ..inkedDisc(mid.dx, mid.dy, 2, c.scene.gold, c.ink, 1.2);
}

/// A little round passenger; (0, 0) is where the feet stand. [hop] stretches it, [blink] closes its eyes. In
/// winter it wears a coat and a [hat].
void paintPassenger(
  Canvas canvas,
  ArtPalette c,
  TrainColor color, {
  double scale = 1,
  double hop = 0,
  bool blink = false,
  WinterHat? hat,
}) {
  canvas
    ..save()
    ..scale(scale, scale * (1 + hop * 0.12));
  if (hat != null) {
    paintWinterPassenger(canvas, c, color, hat);
    // the eyes are on the head
    canvas.translate(0, -winterLift);
  } else {
    canvas
      ..inked(roundedPath(-3.4, -10.5, 6.8, 10.5, 3.4), c.car(color), c.line(color), 0.9)
      ..box(-2.5, -9.4, 5, 4.4, c.scene.skin, 2.2);
  }
  if (blink) {
    canvas
      ..box(-1.6, -7.2, 1.2, 0.5, c.ink)
      ..box(0.6, -7.2, 1.2, 0.5, c.ink);
  } else {
    canvas
      ..disc(-0.8, -7.2, 0.65, c.ink)
      ..disc(1.3, -7.2, 0.65, c.ink);
  }
  canvas.restore();
}
