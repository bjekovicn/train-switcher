import 'dart:ui';

import '/ui/shared/widgets/painting/side/passenger/clothes_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// The city: a suit with a white shirt and a tie, and something on the head that suits an office.
extension CityClothes on ClothesPen {
  void suit(double lift) {
    tallBody(lift, hem: 3.7);
    final Color shirt = c.white;
    canvas
      ..fillPath(polygon(const [(-2, -8), (2, -8), (0, -3.4)]), shirt)
      ..fillPath(polygon(const [(-0.7, -7.6), (0.7, -7.6), (0.9, -4.8), (0, -3.8), (-0.9, -4.8)]), c.scene.tie)
      // the lapels
      ..line(-2.1, -7.9, 0, -3.2, fold, 0.7)
      ..line(2.1, -7.9, 0, -3.2, fold, 0.7)
      ..line(0, -3, 0, -0.8, fold, 0.6)
      ..disc(1, -2.2, 0.45, fold);
  }

  /// A straight black cane with a gold knob, held at the side.
  void cane() => canvas
    // the light edge keeps it visible in front of a dark cutting
    ..line(5.7, -6, 5.7, -0.7, c.scene.snowShade, 1.9)
    ..line(5.7, -6, 5.7, -0.5, ink, 1.2)
    ..inkedDisc(5.7, -6.6, 0.95, c.scene.gold, ink, 0.5)
    // the arm and the hand
    ..line(3, -6, 5, -5, line, 2.2)
    ..line(3, -6, 5, -5, main, 1.2)
    ..inkedDisc(5.5, -4.8, 0.9, c.scene.skin, ink, 0.45);

  void cityHat(int kind) {
    switch (kind) {
      case 0:
        // hair with a parting
        canvas.inked(
          Path()
            ..moveTo(-3.6, -8.4)
            ..cubicTo(-4.4, -13.4, 4.4, -13.8, 3.6, -8.4)
            ..quadraticBezierTo(2.8, -10, 1.6, -10)
            ..quadraticBezierTo(-1.6, -9.6, -2.4, -10.6)
            ..quadraticBezierTo(-2.8, -9.2, -3.6, -8.4)
            ..close(),
          c.scene.hair,
          ink,
          0.6,
        );
      case 1:
        // a top hat, a little wider at the top
        canvas
          ..inked(
            Path()
              ..moveTo(-3, -10)
              ..lineTo(-3.5, -17.2)
              ..quadraticBezierTo(0, -18, 3.5, -17.2)
              ..lineTo(3, -10)
              ..close(),
            c.scene.feltHat,
            ink,
            0.7,
          )
          ..box(-3, -12, 6, 1.6, main);
        brim(5.2, c.scene.feltHat);
      default:
        // hair in a bun, and glasses
        canvas
          ..inkedDisc(0, -13.2, 1.7, c.scene.hairLight, ink, 0.6)
          ..inked(
            Path()
              ..moveTo(-3.7, -6.6)
              ..cubicTo(-4.6, -13.4, 4.6, -13.4, 3.7, -6.6)
              ..quadraticBezierTo(3, -10, 0, -10)
              ..quadraticBezierTo(-3, -10, -3.7, -6.6)
              ..close(),
            c.scene.hairLight,
            ink,
            0.6,
          )
          ..drawCircle(const Offset(-0.9, -7.2), 1.25, pen(ink, 0.4))
          ..drawCircle(const Offset(1.6, -7.2), 1.25, pen(ink, 0.4));
    }
  }
}
