import 'dart:ui';

import '/ui/shared/widgets/painting/side/passenger/clothes_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Winter: a long coat with a fur collar and hem, and one of four warm hats.
extension WinterClothes on ClothesPen {
  void winterCoat(double lift) {
    tallBody(lift);
    canvas
      ..line(0, -6.2, 0, -1.6, fold, 0.6)
      ..disc(1.3, -5, 0.5, fold)
      ..disc(1.3, -3, 0.5, fold)
      ..box(-4.4, -1.3, 8.8, 1.2, c.scene.fur, 0.6)
      ..inked(roundedPath(-2.9, -5.5 - lift, 5.8, 1.2, 0.6), c.scene.fur, ink, 0.45);
  }

  void winterHat(int kind) => switch (kind) {
    0 => _ushanka(),
    1 => _beanie(),
    2 => _fedora(),
    _ => _flatCap(),
  };

  void _ushanka() => canvas
    // the flaps over the ears
    ..inked(roundedPath(-4.6, -11, 2.2, 5.6, 1.1), c.scene.furHat, ink, 0.7)
    ..inked(roundedPath(2.4, -11, 2.2, 5.6, 1.1), c.scene.furHat, ink, 0.7)
    ..inked(roundedPath(-4, -14.6, 8, 5, 2.4), c.scene.furHat, ink, 0.7)
    ..inked(roundedPath(-3.6, -12.4, 7.2, 3, 1.4), c.scene.furHatLight, ink, 0.6);

  void _beanie() {
    canvas.inked(
      Path()
        ..moveTo(-3.6, -9.8)
        ..cubicTo(-3.6, -15.2, 3.6, -15.2, 3.6, -9.8)
        ..close(),
      main,
      line,
      0.8,
    );
    canvas
      ..inkedDisc(0, -14.6, 1.6, c.scene.fur, ink, 0.6)
      ..inked(roundedPath(-4, -11, 8, 2, 1), c.scene.fur, ink, 0.6);
  }

  void _fedora() {
    canvas
      ..inked(
        Path()
          ..moveTo(-3.2, -10)
          ..lineTo(-2.7, -14.2)
          ..quadraticBezierTo(-1.4, -15.2, 0, -14.2)
          ..quadraticBezierTo(1.4, -15.2, 2.7, -14.2)
          ..lineTo(3.2, -10)
          ..close(),
        c.scene.feltHat,
        ink,
        0.7,
      )
      ..box(-3.1, -11.6, 6.2, 1.4, main);
    brim(5.6, c.scene.feltHat);
  }

  // A newsboy cap: a full crown of eight panels that hangs over the head, a button on top and a short stiff peak.
  void _flatCap() => canvas
    // the peak, low over the forehead
    ..inked(
      Path()
        ..moveTo(-0.6, -10.4)
        ..quadraticBezierTo(4.4, -11, 6.2, -8.6)
        ..quadraticBezierTo(3.4, -9.4, -0.6, -8.9)
        ..close(),
      c.darker(c.scene.tweed, 0.25),
      ink,
      0.6,
    )
    ..inked(
      Path()
        ..moveTo(-4, -9.4)
        ..cubicTo(-6.4, -10.4, -5, -14.2, -0.4, -14.2)
        ..cubicTo(3.6, -14.2, 6.2, -12.2, 5, -10.4)
        ..quadraticBezierTo(1, -11, -4, -9.4)
        ..close(),
      c.scene.tweed,
      ink,
      0.7,
    )
    // the seams
    ..drawPath(
      Path()
        ..moveTo(-0.2, -13.9)
        ..quadraticBezierTo(-3, -13, -3.4, -10.2)
        ..moveTo(-0.2, -13.9)
        ..quadraticBezierTo(0.4, -12.6, 0.2, -10.9)
        ..moveTo(-0.2, -13.9)
        ..quadraticBezierTo(3, -13.2, 3.4, -11),
      pen(c.darker(c.scene.tweed, 0.25), 0.45),
    )
    ..inkedDisc(-0.2, -14.3, 0.7, c.scene.tweed, ink, 0.45);
}
