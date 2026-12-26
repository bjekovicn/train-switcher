import 'dart:ui';

import '/ui/shared/widgets/painting/side/loco/classic_locos.dart';
import '/ui/shared/widgets/painting/side/loco/loco_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// High-speed trains: every one has its own nose.
extension FastLocos on LocoPen {
  // From the back end to [x] along the roof at [roof]; the nose is drawn on by the caller.
  Path _back(double x, double roof) => Path()
    ..moveTo(-27, LocoPen.floor + 0.5)
    ..lineTo(-27, roof + 2)
    ..quadraticBezierTo(-27, roof, -25, roof)
    ..lineTo(x, roof);

  /// The falcon: a hooked beak, a sharp eye and a wing in the three colours of the flag.
  void falcon() {
    chassis();
    pantograph(-17, -28.5);
    part(
      _back(6, -28.5)
        ..cubicTo(17, -28.5, 26, -23, 31, -14)
        ..quadraticBezierTo(33.5, -9, 30.5, -5)
        ..quadraticBezierTo(28.5, -8, 24, -5.5)
        ..close(),
      main,
      detail: () {
        // the dark cap of the head
        canvas
          ..fillPath(
            Path()
              ..moveTo(-30, -32)
              ..lineTo(-30, -25)
              ..lineTo(3, -25)
              ..quadraticBezierTo(10, -24, 14, -15)
              ..quadraticBezierTo(17, -11.5, 20, -15)
              ..lineTo(40, -15)
              ..lineTo(40, -32)
              ..close(),
            second,
          )
          ..fillPath(
            Path()
              ..moveTo(26, -20)
              ..quadraticBezierTo(24, -12, 28, -3)
              ..lineTo(40, -3)
              ..lineTo(40, -20)
              ..close(),
            trim,
          );
        // the wing, three feathers
        for (final (int i, Color color) in [(0, accent), (1, c.loco.flagRsBlue), (2, c.white)]) {
          final double y = -19.5 + i * 4;
          canvas.fillPath(
            Path()
              ..moveTo(9 - i * 2, y + 1.4)
              ..quadraticBezierTo(-8, y - 1.4, -25 + i * 5, y - 2.4)
              ..quadraticBezierTo(-16 + i * 3, y + 3.2, 7 - i * 2, y + 4.2)
              ..close(),
            color,
          );
        }
      },
    );
    glass(
      Path()
        ..moveTo(10.5, -24)
        ..quadraticBezierTo(19, -23.5, 24, -16.5)
        ..quadraticBezierTo(16, -16, 10.5, -24)
        ..close(),
    );
    lamp(25, -11.2, 1.6);
  }

  /// Turquoise with a band of tiles.
  void tiles() {
    chassis();
    pantograph(-15, -29);
    part(
      _back(7, -29)
        ..cubicTo(20, -29, 27, -24, 30.5, -13)
        ..quadraticBezierTo(32, -5.5, 26, -5.5)
        ..close(),
      main,
      detail: () {
        box(-30, -14.5, 70, 7.4, second);
        box(-30, -15.6, 70, 1.4, accent);
        box(-30, -8, 70, 1.4, accent);
        for (double x = -24; x < 30; x += 7) {
          canvas
            ..fillPath(polygon([(x - 3, -11.2), (x, -14), (x + 3, -11.2), (x, -8.4)]), accent)
            ..disc(x, -11.2, 1, trim);
        }
      },
    );
    windows(-22, -23.5, 4);
    glass(
      Path()
        ..moveTo(9, -25.5)
        ..cubicTo(17, -25.5, 22.5, -22.5, 25.4, -17)
        ..lineTo(12, -17)
        ..close(),
    );
    lamp(28, -17.4);
  }

  /// The driver sits in a bubble on the roof, the passengers behind a round window in the nose.
  void lounge() {
    chassis();
    part(
      Path()
        ..moveTo(0, -27)
        ..quadraticBezierTo(3, -36.5, 11, -36.5)
        ..quadraticBezierTo(18, -36.5, 21, -26)
        ..close(),
      main,
    );
    glass(
      Path()
        ..moveTo(9.5, -34)
        ..quadraticBezierTo(15, -34.5, 17.6, -28.6)
        ..lineTo(9.5, -28.6)
        ..close(),
    );
    part(
      _back(15, -28)
        ..cubicTo(27, -28, 32.5, -21, 32.5, -13)
        ..quadraticBezierTo(32.5, -5.5, 26, -5.5)
        ..close(),
      main,
      detail: () {
        box(-30, -23, 70, 8.6, second);
        box(-30, -11, 70, 1.6, trim);
      },
    );
    windows(-22, -20.8, 5);
    glass(
      Path()
        ..moveTo(16.5, -24)
        ..quadraticBezierTo(26, -24.5, 29.6, -15)
        ..lineTo(16.5, -15)
        ..close(),
    );
    canvas
      ..line(21, -23.6, 21, -15, mask, 1.1)
      ..line(25.4, -21.8, 25.8, -15, mask, 1.1);
    lamp(29.6, -10.8);
  }

  /// A mountain trout: a long smooth head with a gill and speckles.
  void trout() {
    chassis();
    pantograph(-16, -28);
    part(
      _back(3, -28)
        ..cubicTo(15, -28, 26, -20, 33, -14.5)
        ..quadraticBezierTo(33.5, -12, 31, -11)
        ..cubicTo(29, -8, 27, -5.5, 23, -5.5)
        ..close(),
      main,
      detail: () {
        canvas
          ..fillPath(
            Path()
              ..moveTo(-30, -3)
              ..lineTo(-30, -12)
              ..cubicTo(-6, -8.5, 8, -9, 16, -12)
              ..quadraticBezierTo(24, -14, 40, -11.5)
              ..lineTo(40, -3)
              ..close(),
            second,
          )
          ..drawPath(
            Path()
              ..moveTo(9.5, -24)
              ..quadraticBezierTo(4.5, -18, 9.5, -11),
            pen(second, 1.7),
          );
        for (final (double x, double y) in const [
          (-24, -14.6), (-18.5, -16), (-13, -13.6), (-7.5, -15.6), (-2, -13), (3.4, -15.6), //
        ]) {
          canvas.disc(x, y, 1.3, accent);
        }
      },
    );
    windows(-22, -23.6, 4, h: 3.6);
    glass(
      Path()
        ..moveTo(12, -23.6)
        ..quadraticBezierTo(19, -21.5, 24, -17)
        ..quadraticBezierTo(18, -15.8, 13, -17)
        ..close(),
    );
    lamp(28.4, -15.2, 1.5);
  }

  /// The duck: a high forehead that runs down into a long flat bill, with one ribbon from the back to its tip.
  void duckBill() {
    chassis();
    pantograph(-17, -29);
    part(
      _back(-6, -29)
        ..cubicTo(6, -29, 11, -24.5, 15.5, -18.5)
        ..cubicTo(18.5, -14.8, 24, -14.6, 30, -13.6)
        ..quadraticBezierTo(35.5, -12.4, 35, -9)
        ..quadraticBezierTo(34, -5.5, 27, -5.5)
        ..close(),
      main,
      detail: () {
        canvas
          ..fillPath(
            Path()
              ..moveTo(-30, -14)
              ..cubicTo(-10, -14, 4, -12.6, 14, -10.6)
              ..quadraticBezierTo(24, -8.8, 40, -10.4)
              ..lineTo(40, -3)
              ..lineTo(-30, -3)
              ..close(),
            second,
          )
          ..drawPath(
            Path()
              ..moveTo(-30, -14.6)
              ..cubicTo(-10, -14.6, 4, -13.2, 14, -11.2)
              ..quadraticBezierTo(24, -9.4, 40, -11),
            pen(accent, 2.2),
          );
      },
    );
    windows(-22, -23.6, 3);
    // the windscreen wraps round the forehead
    glass(
      Path()
        ..moveTo(0.5, -25.6)
        ..cubicTo(6.5, -25.4, 10, -22, 13.4, -17)
        ..lineTo(3.5, -17)
        ..quadraticBezierTo(0.5, -17.4, 0.5, -20)
        ..close(),
      shine: 0.3,
    );
    lamp(26.6, -12.2, 1.5);
  }

  /// Two decks of windows, a steep short nose.
  void doubleDecker() {
    chassis();
    part(
      _back(8, -35)
        ..cubicTo(17, -35, 21, -26, 26, -19)
        ..quadraticBezierTo(32, -12, 31, -8)
        ..quadraticBezierTo(30, -5.5, 26, -5.5)
        ..close(),
      main,
      detail: () {
        canvas
          ..fillPath(
            Path()
              ..moveTo(-30, -3)
              ..lineTo(-30, -20.4)
              ..lineTo(5, -20.4)
              ..quadraticBezierTo(14, -19, 18, -12)
              ..quadraticBezierTo(24, -9, 40, -10)
              ..lineTo(40, -3)
              ..close(),
            second,
          )
          ..drawPath(
            Path()
              ..moveTo(-30, -20.8)
              ..lineTo(5, -20.8)
              ..quadraticBezierTo(14, -19.4, 18, -12.4)
              ..quadraticBezierTo(24, -9.4, 40, -10.4),
            pen(accent, 2.6),
          );
      },
    );
    windows(-22, -29.5, 4);
    windows(-22, -16, 4, h: 3.6);
    glass(
      Path()
        ..moveTo(10.5, -31)
        ..quadraticBezierTo(16, -29, 20.6, -20.6)
        ..lineTo(13, -20.6)
        ..close(),
    );
    lamp(27, -13.6);
  }

  /// Half of it is nose, with the cab as a bubble on top.
  void needleNose() {
    chassis();
    pantograph(-19, -28);
    part(
      Path()
        ..moveTo(-8, -26)
        ..quadraticBezierTo(-3, -31.5, 4, -30.5)
        ..quadraticBezierTo(10, -29, 15, -21)
        ..close(),
      main,
    );
    part(
      _back(-6, -28)
        ..cubicTo(8, -27, 20, -20, 34, -9.5)
        ..quadraticBezierTo(35.5, -6.5, 32, -5.5)
        ..close(),
      main,
      detail: () {
        canvas
          ..fillPath(
            Path()
              ..moveTo(-30, -3)
              ..lineTo(-30, -14)
              ..lineTo(-4, -14)
              ..quadraticBezierTo(14, -13.4, 40, -7)
              ..lineTo(40, -3)
              ..close(),
            second,
          )
          ..drawPath(
            Path()
              ..moveTo(-30, -14.4)
              ..lineTo(-4, -14.4)
              ..quadraticBezierTo(14, -13.8, 40, -7.4),
            pen(accent, 2),
          );
      },
    );
    windows(-23, -22.6, 2);
    glass(
      Path()
        ..moveTo(-3, -28)
        ..quadraticBezierTo(4, -28.6, 9.6, -21.6)
        ..quadraticBezierTo(3, -21.6, -3, -23.6)
        ..close(),
    );
    lamp(24, -12.6, 1.6);
  }

  /// The dragon: a fast train with a golden crest swept back over its roof, a sharp brow over its windscreen and
  /// golden flames blown back from its nose.
  void dragon() {
    chassis();
    // the crest: three flames blown back by the wind
    for (final (double x, double h) in const [(-13, 5.5), (-3, 7), (8, 8.5)]) {
      part(
        Path()
          ..moveTo(x + 5, -26)
          ..quadraticBezierTo(x + 1, -28 - h * 0.8, x - 9, -28 - h)
          ..quadraticBezierTo(x - 5, -30, x - 7, -26)
          ..close(),
        second,
        line: 1.3,
      );
    }
    part(
      _back(4, -28.5)
        ..cubicTo(18, -28.5, 26, -20.5, 33, -11.5)
        ..quadraticBezierTo(35, -5.5, 28, -5.5)
        ..close(),
      main,
      detail: () {
        box(-30, -8, 70, 3, second);
        // the flame: tongues that start at the nose and end in a point, the brightest one in front
        for (final (double tip, double y, double w, Color color) in [
          (-4.0, -15.4, 4.4, second),
          (-23.0, -11.4, 4.6, second),
          (4.0, -10.2, 3.4, accent),
        ]) {
          canvas.fillPath(
            Path()
              ..moveTo(40, -9 - w)
              ..cubicTo(26, -10 - w, tip + 18, y + 2.6 - w, tip, y)
              ..cubicTo(tip + 14, y + 0.4, 20, y + w, 40, -9 + w)
              ..close(),
            color,
          );
        }
      },
    );
    windows(-22, -24.2, 4, h: 3.8);
    glass(
      Path()
        ..moveTo(7, -24)
        ..cubicTo(15, -23.4, 20.6, -20.6, 25, -15.6)
        ..lineTo(13, -16)
        ..close(),
    );
    // the brow
    canvas.inked(
      Path()
        ..moveTo(3.6, -27.2)
        ..cubicTo(14, -27, 21.6, -22.8, 27.4, -15.6)
        ..cubicTo(19.6, -21.4, 13, -24, 6.6, -24.6)
        ..close(),
      accent,
      ink,
      0.9,
    );
    lamp(29.4, -11.4, 1.7);
  }

  /// No wheels: it floats on a glow, with the longest and flattest nose of all.
  void floating() {
    canvas
      ..box(-24, -5.4, 52, 3.4, ink, 1.6)
      ..box(-26, -2.2, 54, 2.2, accent.withValues(alpha: 0.35), 1.1)
      ..box(-22, -1.8, 46, 1.2, accent, 0.6);
    part(
      Path()
        ..moveTo(-27, -4)
        ..lineTo(-27, -23)
        ..quadraticBezierTo(-27, -26, -24, -26)
        ..lineTo(-13, -26)
        ..cubicTo(0, -26, 4, -14.5, 16, -12)
        ..lineTo(31, -9.6)
        ..quadraticBezierTo(35.5, -8, 34, -5.5)
        ..lineTo(32, -4)
        ..close(),
      main,
      detail: () {
        canvas
          ..fillPath(
            Path()
              ..moveTo(-30, -2)
              ..lineTo(-30, -11)
              ..lineTo(-10, -11)
              ..quadraticBezierTo(10, -10, 20, -7)
              ..lineTo(40, -6)
              ..lineTo(40, -2)
              ..close(),
            second,
          )
          ..drawPath(
            Path()
              ..moveTo(-30, -11.4)
              ..lineTo(-10, -11.4)
              ..quadraticBezierTo(10, -10.4, 20, -7.4)
              ..lineTo(40, -6.4),
            pen(accent, 2),
          );
      },
    );
    windows(-23, -20.4, 2, h: 3.6);
    glass(
      Path()
        ..moveTo(-8, -23)
        ..quadraticBezierTo(-1, -21, 3, -15)
        ..lineTo(-7, -15)
        ..close(),
    );
  }

  /// The comet: a rocket with a fin, a star for a head and a tail of light.
  void rocketComet() {
    chassis();
    part(polygon(const [(-27, -26), (-29, -39), (-22, -38), (-8, -26)]), second);
    final Path body = _back(0, -28)
      ..cubicTo(16, -28, 27, -20, 33.5, -11.5)
      ..quadraticBezierTo(31, -5.5, 22, -5.5)
      ..close();
    part(
      body,
      main,
      detail: () {
        canvas.drawRect(
          const Rect.fromLTWH(-30, -30, 70, 30),
          Paint()..shader = Gradient.linear(const Offset(-22, -20), const Offset(22, -14), [second, main]),
        );
        // the tail of light behind the star
        for (final (double y, double from, double w) in const [(-16, -26, 2.4), (-12.4, -18, 1.8), (-9.4, -25, 1.3)]) {
          canvas.drawPath(
            Path()
              ..moveTo(18, -12.6)
              ..quadraticBezierTo(0, y, from, y),
            pen(accent.withValues(alpha: 0.85), w),
          );
        }
      },
    );
    windows(-22, -24, 3, h: 3.6);
    glass(
      Path()
        ..moveTo(5, -24.4)
        ..quadraticBezierTo(14, -23.5, 19.6, -17.6)
        ..lineTo(7, -17.6)
        ..close(),
    );
    star(22.5, -12.4, 6.2, ink);
    star(22.5, -12.4, 4.7);
  }
}
