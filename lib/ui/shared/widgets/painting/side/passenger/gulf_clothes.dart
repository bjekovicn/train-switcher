import 'dart:ui';

import '/ui/shared/widgets/painting/side/passenger/clothes_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// White clothes from the Arab desert: a long white robe and a white head cloth held by a black cord.
extension GulfClothes on ClothesPen {
  /// The white robe. With a [cloak] it hangs open over the robe in the colour of the passenger; without one the
  /// colour is on a sash and on the edge of the sleeves.
  void whiteRobe(double lift, {required bool cloak}) {
    tallBody(lift, hem: 4.4);
    final Path robe = cloak
        ? polygon(const [(-1.3, -8.4), (1.3, -8.4), (2.2, -0.8), (-2.2, -0.8)])
        : (Path()
            ..moveTo(-3, -7)
            ..quadraticBezierTo(-2.6, -8.3, 0, -8.3)
            ..quadraticBezierTo(2.6, -8.3, 3, -7)
            ..lineTo(4.1, -0.8)
            ..lineTo(-4.1, -0.8)
            ..close());
    canvas.fillPath(robe, c.scene.snow);
    if (cloak) {
      canvas
        ..line(-1.4, -8, -2.3, -0.9, c.scene.gold, 0.6)
        ..line(1.4, -8, 2.3, -0.9, c.scene.gold, 0.6)
        ..line(0, -6.4, 0, -3.6, c.scene.snowShade, 0.5);
    } else {
      canvas
        ..line(-1.5, -2.6, -1.8, -1.1, c.scene.snowShade, 0.6)
        ..line(1.5, -2.6, 1.8, -1.1, c.scene.snowShade, 0.6)
        ..box(-3.6, -4.6, 7.2, 1.5, main, 0.4);
    }
  }

  /// The head cloth: smooth over the head, wide on the shoulders, with two rings of black cord.
  void headCloth() => canvas
    ..inked(
      Path()
        ..moveTo(-3.7, -9.8)
        ..cubicTo(-4, -14.8, 4, -14.8, 3.7, -9.8)
        ..cubicTo(3.9, -7.4, 4.6, -5.2, 5.2, -3)
        ..quadraticBezierTo(3.4, -2.2, 2, -3.2)
        ..quadraticBezierTo(2.9, -5.6, 2.6, -8.6)
        ..quadraticBezierTo(0, -10.2, -2.6, -8.6)
        ..quadraticBezierTo(-2.9, -5.6, -2, -3.2)
        ..quadraticBezierTo(-3.4, -2.2, -5.2, -3)
        ..cubicTo(-4.6, -5.2, -3.9, -7.4, -3.7, -9.8)
        ..close(),
      c.scene.snow,
      ink,
      0.6,
    )
    ..line(-3.5, -7, -3.9, -4, c.scene.snowShade, 0.5)
    ..line(3.5, -7, 3.9, -4, c.scene.snowShade, 0.5)
    ..drawPath(_cord(-10.5), pen(ink, 0.75))
    ..drawPath(_cord(-11.7), pen(ink, 0.75));

  Path _cord(double y) => Path()
    ..moveTo(-3.6, y)
    ..quadraticBezierTo(0, y - 0.9, 3.6, y);
}
