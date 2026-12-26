import 'dart:ui';

import '/ui/shared/widgets/painting/side/loco/loco_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Steam engines: each has its own boiler, chimney, cab and wheels.
extension SteamLocos on LocoPen {
  /// An old-time engine: tall funnel, brass domes, big wheels and an open cab.
  void steamEngine() {
    chassis(-24, 24);
    pilot(23, 33, livery.wheel!);
    // the funnel
    part(polygon(const [(14, -24), (13.5, -30), (9.5, -36), (24.5, -36), (20.5, -30), (20, -24)]), second);
    block(9, -39, 16, 3.4, trim, 1.6);
    // domes
    part(
      Path()
        ..moveTo(-1, -24)
        ..lineTo(-1, -29)
        ..quadraticBezierTo(-1, -34, 4, -34)
        ..quadraticBezierTo(9, -34, 9, -29)
        ..lineTo(9, -24)
        ..close(),
      trim,
    );
    part(
      roundedPath(-11, -27.5, 39, 16.5, 5),
      main,
      detail: () {
        for (final double x in const [-3.0, 9.5]) {
          box(x, -28, 2, 18, trim);
        }
        box(21, -28, 9, 18, second);
      },
    );
    _cab(-27, 17, -32.5, second);
    lamp(28, -20, 2.8);
  }

  void _cab(double x, double w, double top, Color color) {
    part(
      polygon([(x + 1, top), (x + w, top), (x + w - 1, -8), (x + 1, -8)]),
      color,
      detail: () => box(x, -13, w, 1.8, trim),
    );
    canvas.inked(
      Path()
        ..moveTo(x + 4.5, top + 14)
        ..lineTo(x + 4.5, top + 8)
        ..quadraticBezierTo(x + 4.5, top + 4, x + 8.8, top + 4)
        ..quadraticBezierTo(x + 13, top + 4, x + 13, top + 8)
        ..lineTo(x + 13, top + 14)
        ..close(),
      c.loco.window,
      ink,
      1,
    );
    // a curved roof that reaches over the boiler
    part(
      Path()
        ..moveTo(x - 2.5, top + 1)
        ..quadraticBezierTo(x + w / 2, top - 6, x + w + 4, top + 1)
        ..lineTo(x + w + 4, top + 2.6)
        ..lineTo(x - 2.5, top + 2.6)
        ..close(),
      livery.wheel!,
    );
  }

  /// The record engine of 1938: one smooth wedge, with a skirt that curves over the wheels.
  void streamliner() {
    chassis(-24, 24);
    block(5, -34.5, 8, 5, second, 2);
    part(
      Path()
        ..moveTo(-27, -9)
        ..lineTo(-27, -31)
        ..quadraticBezierTo(-20, -34, -10, -32)
        ..lineTo(10, -31.5)
        ..cubicTo(21, -30.5, 28, -21, 33, -9)
        ..lineTo(33, -5)
        ..lineTo(26, -5)
        ..close(),
      main,
      detail: () {
        canvas.fillPath(
          Path()
            ..moveTo(-30, -4)
            ..lineTo(-30, -12)
            ..cubicTo(-10, -12, -8, -18, 2, -18)
            ..cubicTo(12, -18, 16, -11.5, 40, -11)
            ..lineTo(40, -4)
            ..close(),
          second,
        );
        canvas.drawPath(
          Path()
            ..moveTo(-30, -12.4)
            ..cubicTo(-10, -12.4, -8, -18.4, 2, -18.4)
            ..cubicTo(12, -18.4, 16, -11.9, 40, -11.4),
          pen(accent, 1.8),
        );
        box(-11.5, -34, 1.2, 18, ink.withValues(alpha: 0.35));
      },
    );
    glass(polygon(const [(-23, -28.5), (-14, -28.5), (-14, -21.5), (-23, -21.5)]));
    for (int i = 0; i < 3; i++) {
      canvas.line(-7 + i * 1.5, -28 + i * 2.8, 10 + i * 3, -28 + i * 2.8, accent, 1.2);
    }
    lamp(27.8, -16.5);
  }

  /// The biggest of all: a long boiler over two sets of wheels, a silver face with the lamp in the middle, a bell.
  void giant() {
    chassis(-25, 28);
    pilot(25, 33.5, accent);
    block(13, -36.5, 9, 6, second, 1.5);
    block(3, -34.5, 7, 5, main, 2.4);
    block(-7, -34.5, 7, 5, main, 2.4);
    part(
      roundedPath(-15, -31.5, 44, 20.5, 4),
      main,
      detail: () {
        box(20.5, -34, 12, 26, second);
        for (final double x in const [-8.0, 2.0, 12.0]) {
          box(x, -34, 1.4, 20, ink.withValues(alpha: 0.3));
        }
        box(-16, -16.6, 37, 1.8, trim);
      },
    );
    // the round face
    canvas
      ..line(-13, -25.5, 19, -25.5, second, 1.3)
      ..inkedDisc(26, -21.5, 5.6, second, ink, 1.2)
      ..inkedDisc(26, -21.5, 3, c.loco.lamp, ink, 0.9)
      // the bell
      ..inked(polygon(const [(24, -32), (25.2, -36), (27.8, -36), (29, -32)]), trim, ink, 1);
    part(polygon(const [(-28, -35), (-12, -35), (-12, -9), (-28, -9)]), main, detail: () => box(-29, -14, 20, 2, trim));
    glass(polygon(const [(-24.5, -30), (-15.5, -30), (-15.5, -22), (-24.5, -22)]));
    block(-30, -37.5, 20, 3.8, accent, 1.8);
  }

  /// The prize of the garage: a royal engine in old gold with a crown for a dome.
  void royal() {
    chassis(-24, 24);
    pilot(22, 32.5, accent);
    // the chimney with a flared top
    part(polygon(const [(15, -25), (16, -33), (13, -38), (24, -38), (21, -33), (22, -25)]), second);
    block(12.5, -39.5, 12, 2.8, trim, 1.4);
    // the crown
    part(
      polygon(const [
        (-4, -25), (-5.5, -37), (-1.2, -32), (2, -39), (5.2, -32), (9.5, -37), (8, -25), //
      ]),
      trim,
      detail: () => box(-6, -29, 16, 5, accent),
    );
    for (final (double x, double y) in const [(-5.5, -37.4), (2, -39.2), (9.5, -37.4)]) {
      canvas.inkedDisc(x, y, 1.3, accent, ink, 0.8);
    }
    part(
      roundedPath(-11, -27.5, 39, 17.5, 8),
      main,
      detail: () {
        // polished metal
        box(-12, -24.5, 42, 2.6, trim);
        box(-12, -21, 42, 1, trim.withValues(alpha: 0.6));
        for (final double x in const [10.0, 20.0]) {
          box(x, -28, 2.6, 20, accent);
        }
      },
    );
    _cab(-27, 17, -32.5, main);
    canvas.fillPath(polygon(const [(-22.5, -28), (-18, -28), (-22.5, -20)]), accent);
    lamp(28, -19, 3);
  }
}
