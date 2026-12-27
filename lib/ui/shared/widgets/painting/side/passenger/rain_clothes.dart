import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/passenger/clothes_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Autumn: raincoats with a hood or a rain hat, and umbrellas.
extension RainClothes on ClothesPen {
  /// A smooth coat with a zip and two pockets.
  void raincoat(double lift) {
    tallBody(lift);
    canvas
      ..line(0, -6.4, 0, -1, c.scene.linen, 0.7)
      ..line(-3, -3.2, -1.5, -3.2, fold, 0.7)
      ..line(1.5, -3.2, 3, -3.2, fold, 0.7);
  }

  void rainHat(int kind) => switch (kind) {
    0 => _hood(),
    1 => null,
    _ => _southwester(),
  };

  // A round hood, close to the face.
  void _hood() => canvas
    ..inked(
      Path()
        ..fillType = PathFillType.evenOdd
        ..moveTo(-3.9, -4.6)
        ..cubicTo(-5.4, -14.6, 5.4, -14.6, 3.9, -4.6)
        ..close()
        ..addRRect(rounded(-2.6, -9.6, 5.2, 4.8, 2.3)),
      main,
      line,
      0.7,
    )
    ..drawPath(roundedPath(-2.6, -9.6, 5.2, 4.8, 2.3), pen(fold, 0.6))
    // its strings
    ..line(-1, -4.6, -1.2, -2.8, c.scene.linen, 0.6)
    ..line(1, -4.6, 1.2, -2.8, c.scene.linen, 0.6);

  // A fisherman's hat, longer over the neck.
  void _southwester() {
    crown(main, line);
    canvas
      ..line(0, -13, 0, -10.5, fold, 0.5)
      ..inked(
        Path()
          ..moveTo(-6, -7.8)
          ..quadraticBezierTo(-4.4, -10.8, 0, -10.8)
          ..quadraticBezierTo(4, -10.8, 5.2, -9)
          ..quadraticBezierTo(2, -9.6, 0, -9.4)
          ..quadraticBezierTo(-4, -9.2, -6, -7.8)
          ..close(),
        main,
        line,
        0.7,
      );
  }

  /// An open umbrella in the colour of the passenger, with every other panel lighter.
  void umbrella() {
    const double top = -22;
    const double edge = -15.6;
    const double half = 6.9;
    final Path roof = Path()
      ..moveTo(-half, edge)
      ..cubicTo(-half + 0.6, top - 1.4, half - 0.6, top - 1.4, half, edge);
    for (double x = half; x > -half + 0.1; x -= half / 2) {
      roof.quadraticBezierTo(x - half / 4, edge - 1.5, x - half / 2, edge);
    }
    roof.close();
    canvas
      ..line(4.4, -4, 4.4, edge, ink, 1)
      ..line(0, top + 0.6, 0, top - 1, ink, 1)
      ..drawArc(const Rect.fromLTWH(4.4, -4.8, 1.8, 1.8), 0, math.pi, false, pen(ink, 0.8))
      ..inked(roof, main, line, 0.7)
      ..save()
      ..clipPath(roof)
      ..fillPath(
        Path()
          ..moveTo(0, top - 1)
          ..quadraticBezierTo(-half / 2, top + 1, -half / 2, edge)
          ..lineTo(0, edge)
          ..lineTo(0, top - 1)
          ..quadraticBezierTo(half, top + 0.4, half, edge)
          ..lineTo(half / 2, edge)
          ..quadraticBezierTo(half / 2, top + 1, 0, top - 1)
          ..close(),
        c.lighter(main, 0.45),
      )
      ..restore();
  }
}
