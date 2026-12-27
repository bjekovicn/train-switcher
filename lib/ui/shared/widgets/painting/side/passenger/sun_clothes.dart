import 'dart:ui';

import '/ui/shared/widgets/painting/side/passenger/clothes_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Clothes against the sun: straw hats and sunglasses in summer, scarves and wide hats in the desert.
extension SunClothes on ClothesPen {
  /// Dark glasses in place of the eyes.
  void sunglasses() => canvas
    ..line(-3, -7.9, 3, -7.9, ink, 0.7)
    ..box(-2.6, -8.2, 2.3, 1.9, ink, 0.8)
    ..box(0.3, -8.2, 2.3, 1.9, ink, 0.8)
    ..line(-2, -7.6, -1.5, -7.6, c.scene.shieldGlow, 0.5)
    ..line(0.9, -7.6, 1.4, -7.6, c.scene.shieldGlow, 0.5);

  void summerHat(int kind) => switch (kind) {
    0 => strawHat(5.4),
    // only the sunglasses
    1 => null,
    _ => strawHat(6.6),
  };

  void strawHat(double wide) {
    crown(c.scene.straw, ink);
    canvas.box(-3.5, -11.7, 7, 1.5, main);
    brim(wide, c.scene.straw);
  }

  /// A long loose robe with a belt.
  void robe(double lift) {
    tallBody(lift, hem: 4.2);
    canvas
      ..line(-2, -3, -2.4, -1, fold, 0.6)
      ..line(1.6, -3, 2, -1, fold, 0.6)
      ..box(-3.8, -4.6, 7.6, 1.2, c.scene.leather, 0.5);
  }

  void desertHat(int kind) {
    switch (kind) {
      case 0:
        _headScarf();
      case 1:
        _wideHat();
        _neckScarf(c.scene.linen);
      default:
        // an explorer with a round sun helmet
        crown(c.scene.linen, ink, top: -14.8, half: 3.8);
        canvas.box(-3.8, -11.7, 7.6, 1.2, c.scene.leather);
        brim(5, c.scene.linen);
    }
  }

  // A light cloth over the head that falls on the shoulders, held by a band.
  void _headScarf() => canvas
    ..inked(
      Path()
        ..moveTo(-3.6, -9.6)
        ..cubicTo(-4.2, -14.6, 4.2, -14.6, 3.6, -9.6)
        ..lineTo(5, -4)
        ..lineTo(2.6, -4.6)
        ..lineTo(2.5, -8.8)
        ..lineTo(-2.5, -8.8)
        ..lineTo(-2.6, -4.6)
        ..lineTo(-5, -4)
        ..close(),
      c.scene.linen,
      ink,
      0.6,
    )
    ..inked(roundedPath(-3.7, -11.2, 7.4, 1.3, 0.6), main, ink, 0.4);

  void _wideHat() {
    canvas
      ..inked(
        Path()
          ..moveTo(-3.2, -10)
          ..lineTo(-2.6, -14.4)
          ..quadraticBezierTo(0, -13, 2.6, -14.4)
          ..lineTo(3.2, -10)
          ..close(),
        c.scene.leather,
        ink,
        0.7,
      )
      ..box(-3.1, -11.5, 6.2, 1.2, main)
      ..inked(
        Path()
          ..moveTo(-7, -11.4)
          ..quadraticBezierTo(-4, -9.6, 0, -9.8)
          ..quadraticBezierTo(4, -9.6, 7, -11.4)
          ..quadraticBezierTo(5, -8.4, 0, -8.7)
          ..quadraticBezierTo(-5, -8.4, -7, -11.4)
          ..close(),
        c.scene.leather,
        ink,
        0.6,
      );
  }

  void _neckScarf(Color cloth) => canvas.inked(polygon(const [(-3, -5.6), (3, -5.6), (0, -2.4)]), cloth, ink, 0.5);
}
