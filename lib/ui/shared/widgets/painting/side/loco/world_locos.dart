import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/loco/loco_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Famous trains of the world, each known by the one thing everybody remembers about it.
extension WorldLocos on LocoPen {
  /// The first high-speed train, 1964: a round face with a button nose, and a dark band through every window.
  void firstBullet() {
    chassis();
    pantograph(-16, -29);
    part(
      Path()
        ..moveTo(-27, LocoPen.floor + 0.5)
        ..lineTo(-27, -27)
        ..quadraticBezierTo(-27, -29, -25, -29)
        ..lineTo(5, -29)
        ..cubicTo(13, -29, 17, -25.6, 21, -21.8)
        ..cubicTo(30, -19.6, 34.6, -15.6, 34.6, -11.4)
        ..cubicTo(34.6, -7.6, 31, -5.5, 26, -5.5)
        ..close(),
      main,
      detail: () {
        canvas
          ..fillPath(
            Path()
              ..moveTo(-30, -24.4)
              ..lineTo(7, -24.4)
              ..quadraticBezierTo(15, -23.6, 20, -15.6)
              ..lineTo(-30, -15.6)
              ..close(),
            second,
          )
          ..fillPath(
            Path()
              ..moveTo(-30, -10.6)
              ..lineTo(10, -10.6)
              ..quadraticBezierTo(22, -10.4, 40, -5)
              ..lineTo(40, -3)
              ..lineTo(-30, -3)
              ..close(),
            second,
          );
        // the button on its nose
        final Path button = Path()..addOval(const Rect.fromLTRB(28.6, -19, 42, -5.6));
        canvas
          ..drawPath(button, pen(ink, 2.6))
          ..fillPath(button, accent);
      },
    );
    windows(-22, -21.8, 4);
    glass(
      Path()
        ..moveTo(6.6, -26.4)
        ..quadraticBezierTo(13, -26, 18, -19.4)
        ..lineTo(6.6, -19.4)
        ..close(),
    );
    lamp(23.4, -15.2, 2.3);
  }

  /// The grand cruise train: dark lacquer, a wooden lattice in gold and a drawing room of glass at its front.
  void lacquerCruiser() {
    chassis();
    block(-20, -34.5, 11, 4, second);
    block(-5, -34.5, 11, 4, second);
    part(
      Path()
        ..moveTo(-27, LocoPen.floor + 0.5)
        ..lineTo(-27, -29)
        ..quadraticBezierTo(-27, -32, -24, -32)
        ..lineTo(20, -32)
        ..quadraticBezierTo(29, -32, 31, -22)
        ..lineTo(32, -10)
        ..quadraticBezierTo(32, -5.5, 28, -5.5)
        ..close(),
      main,
      detail: () {
        box(-30, -28.8, 70, 1.3, trim);
        box(-30, -13.6, 70, 5.6, second);
        box(-30, -14.4, 70, 1.2, trim);
        box(-30, -8.2, 70, 1.2, trim);
        // the lattice
        for (double x = -28; x < 34; x += 5) {
          canvas
            ..line(x, -13, x + 5, -8, accent, 0.9)
            ..line(x + 5, -13, x, -8, accent, 0.9);
        }
      },
    );
    // tall windows in golden frames
    for (final double x in const [-23.0, -13.0, -3.0]) {
      canvas
        ..box(x - 1.7, -27.2, 9, 11.4, ink, 3.4)
        ..box(x - 0.9, -26.4, 7.4, 9.8, trim, 2.8)
        ..box(x + 0.2, -25.3, 5.2, 7.6, c.loco.window, 1.8)
        ..line(x + 2.8, -25, x + 2.8, -18, trim, 0.9);
    }
    // the glass room
    final Path room = Path()
      ..moveTo(8, -27)
      ..lineTo(20, -27)
      ..quadraticBezierTo(26, -26.6, 27.4, -17)
      ..lineTo(8, -17)
      ..close();
    canvas.inked(room, trim, ink, 2);
    glass(room, shine: 0.4);
    canvas
      ..line(14, -26.6, 14, -17.4, trim, 1.2)
      ..line(20.4, -26.4, 20.8, -17.4, trim, 1.2);
    lamp(29.2, -14.6, 2);
  }

  /// The steel streak of 1934: fluted stainless steel from end to end and a face that leans back.
  void chromeStreak() {
    chassis();
    final Path body = Path()
      ..moveTo(-27, LocoPen.floor + 0.5)
      ..lineTo(-27, -28)
      ..quadraticBezierTo(-27, -30, -25, -30)
      ..lineTo(9, -30)
      ..quadraticBezierTo(15, -30, 18.6, -25)
      ..lineTo(31, -10)
      ..quadraticBezierTo(33.6, -5.5, 28, -5.5)
      ..close();
    part(
      body,
      main,
      detail: () {
        canvas.drawRect(
          const Rect.fromLTRB(-30, -31, 36, -5),
          Paint()
            ..shader = Gradient.linear(
              const Offset(0, -30),
              const Offset(0, -6),
              [c.lighter(main, 0.4), main, c.lighter(main, 0.55), second, main],
              const [0, 0.3, 0.5, 0.56, 1],
            ),
        );
        // the flutes
        for (double y = -15; y < -6; y += 2.2) {
          box(-30, y, 70, 0.9, ink.withValues(alpha: 0.32));
        }
        box(-30, -27.4, 40, 0.9, ink.withValues(alpha: 0.25));
        // a flash of copper from the face to the back
        canvas.fillPath(
          polygon(const [
            (40, -18),
            (17, -18),
            (12, -16.6),
            (-30, -16.6),
            (-30, -15),
            (13, -15),
            (19, -13.6),
            (40, -13.6),
          ]),
          accent,
        );
      },
    );
    windows(-22, -24.4, 4);
    // two narrow panes that lean back with the face
    glass(polygon(const [(9.6, -26.6), (14.6, -26.6), (20.4, -19.6), (9.6, -19.6)]), shine: 0.2);
    canvas.line(14, -26.4, 14, -19.8, mask, 1.2);
    lamp(24.6, -15.8, 2.5);
  }

  /// The last great streamlined steam engine: a sharp prow with bright bands round it, portholes and two sets of driving
  /// wheels.
  void steelTitan() {
    chassis(-24, 25);
    // the low cowl round the chimney
    part(
      Path()
        ..moveTo(-3, -31)
        ..lineTo(0, -37)
        ..lineTo(11, -37)
        ..quadraticBezierTo(15, -36, 17.4, -30)
        ..close(),
      second,
    );
    // the long streamlined casing, ending in a sharp prow like the bow of a ship
    part(
      Path()
        ..moveTo(-28, -8)
        ..lineTo(-28, -30.6)
        ..quadraticBezierTo(-28, -33, -25.6, -33)
        ..lineTo(8, -33)
        ..cubicTo(15, -33, 19.6, -30.6, 23, -26.6)
        ..lineTo(34.6, -9.4)
        ..quadraticBezierTo(35.4, -7.6, 33.4, -7.4)
        ..lineTo(22, -7.4)
        ..lineTo(20.4, -11)
        ..lineTo(-26, -11)
        ..lineTo(-26, -8)
        ..close(),
      main,
      detail: () {
        // the dark roof runs down into the prow
        canvas.fillPath(
          Path()
            ..moveTo(-30, -36)
            ..lineTo(8, -36)
            ..cubicTo(17, -36, 22, -32, 26, -27)
            ..lineTo(21, -24.6)
            ..cubicTo(17, -28.4, 13, -29.6, 8, -29.6)
            ..lineTo(-30, -29.6)
            ..close(),
          second,
        );
        // bright bands sweep along the side and wrap the prow
        for (int i = 0; i < 3; i++) {
          final double y = -18.4 + i * 2.7;
          canvas.drawPath(
            Path()
              ..moveTo(9.0 - i * 3, y)
              ..lineTo(40, y),
            pen(trim, 1.4),
          );
        }
        box(-30, -13, 52, 1.5, accent);
        box(-14.4, -36, 1.2, 23, ink.withValues(alpha: 0.35));
      },
    );
    for (int i = 0; i < 4; i++) {
      porthole(-8.6 + i * 6.6, -24, 1.7);
    }
    glass(roundedPath(-25, -28.4, 8.6, 7.6, 1.6));
    canvas.inkedDisc(23.4, -22.4, 3.7, trim, ink, 1.1);
    lamp(23.4, -22.4, 2.2);
  }

  /// The art deco express: a copper bullet with a blade over its nose and a rising sun on its side.
  void decoExpress() {
    chassis(-24, 26);
    pilot(23, 33.5, second);
    // the blade
    part(
      Path()
        ..moveTo(4, -30)
        ..quadraticBezierTo(8, -35, 15, -34)
        ..cubicTo(27, -33, 34, -25, 34, -15)
        ..lineTo(34, -10)
        ..lineTo(26, -10)
        ..close(),
      accent,
    );
    part(
      Path()
        ..moveTo(-27, -8)
        ..lineTo(-27, -31)
        ..quadraticBezierTo(-27, -33, -25, -33)
        ..lineTo(-12, -33)
        ..quadraticBezierTo(-9, -30.6, -5, -30.6)
        ..lineTo(14, -30.6)
        ..cubicTo(25, -30.6, 30.4, -24, 30.4, -16)
        ..lineTo(30.4, -8)
        ..close(),
      main,
      detail: () {
        box(-30, -13, 70, 8, second);
        box(-30, -14, 70, 1.3, accent);
        // the sun with its rays
        for (int i = 0; i < 7; i++) {
          final double a = math.pi + (i + 0.5) * math.pi / 7;
          const double w = 0.13;
          canvas.fillPath(
            polygon([
              (3 + math.cos(a - w) * 5.6, -14 + math.sin(a - w) * 5.6),
              (3 + math.cos(a) * 14.5, -14 + math.sin(a) * 14.5),
              (3 + math.cos(a + w) * 5.6, -14 + math.sin(a + w) * 5.6),
            ]),
            accent,
          );
        }
        canvas
          ..drawArc(const Rect.fromLTRB(-1, -18, 7, -10), math.pi, math.pi, true, Paint()..color = accent)
          ..drawArc(const Rect.fromLTRB(1.2, -15.8, 4.8, -12.2), math.pi, math.pi, true, Paint()..color = second);
        box(-12.4, -36, 1.2, 22, ink.withValues(alpha: 0.35));
      },
    );
    block(-29.5, -35.4, 19, 3.4, second, 1.6);
    glass(roundedPath(-23.6, -29.4, 9, 8.4, 1.6));
    lamp(25.4, -20.6, 2.9);
  }

  /// One of the very first, 1829: a barrel of a boiler, a chimney as tall as a house, one big wheel and a water cask.
  void pioneer() {
    canvas
      ..box(-28, -9, 56, 3, ink, 1)
      ..box(-27, -8.4, 54, 1.8, trim, 0.6);
    // the cask on its little wagon
    part(
      roundedPath(-28, -22, 14, 11, 4.6),
      main,
      detail: () {
        for (final double x in const [-25.6, -18.0]) {
          box(x, -23, 1.6, 14, trim);
        }
      },
    );
    // the chimney with a crown
    part(polygon(const [(20, -9), (20.6, -36), (25.4, -36), (26, -9)]), accent);
    part(polygon(const [(18.4, -39.6), (27.6, -39.6), (26, -34.6), (20, -34.6)]), second, line: 1.2);
    // the boiler in wooden staves
    part(
      roundedPath(-7, -26, 28, 14, 3),
      main,
      detail: () {
        for (double y = -23.4; y < -12; y += 2.8) {
          box(-8, y, 30, 0.8, ink.withValues(alpha: 0.28));
        }
        for (final double x in const [-3.6, 6.4, 16.0]) {
          box(x, -27, 1.8, 16, trim);
        }
      },
    );
    // the firebox, the fire in it and the valve
    part(roundedPath(-12.6, -25, 8, 17, 1.6), second);
    canvas.inked(roundedPath(-10.8, -17, 4.4, 4.6, 1), c.loco.window, ink, 0.9);
    block(3.4, -30, 4, 4.4, trim, 1.6);
    // the slanting cylinder
    canvas
      ..line(-8, -28.4, 3, -20.4, ink, 7.4)
      ..line(-8, -28.4, 3, -20.4, second, 4.6)
      ..line(-7.4, -28.9, 1.6, -22.4, c.lighter(second, 0.4), 1.2)
      ..line(4, -19.6, 13, -11, ink, 3)
      ..line(4, -19.6, 13, -11, c.loco.frameLight, 1.4);
  }

  /// The train with an aeroplane engine: a silver cigar and the propeller that pushes it.
  void propellerZeppelin() {
    chassis(-20, 24);
    // the engine on its pylon
    part(polygon(const [(-17, -25), (-15, -33), (-8, -33), (-3, -25)]), second);
    part(
      Path()
        ..moveTo(-21, -35)
        ..quadraticBezierTo(-21, -38.4, -15, -38.4)
        ..quadraticBezierTo(-4, -38, -1, -34.6)
        ..quadraticBezierTo(-5, -31.4, -15, -31.4)
        ..quadraticBezierTo(-21, -31.4, -21, -35)
        ..close(),
      main,
    );
    // the propeller seen from its edge, in the blur of its turning
    canvas
      ..drawOval(const Rect.fromLTRB(-26.4, -42.4, -21, -27.4), Paint()..color = c.white.withValues(alpha: 0.5))
      ..inked(
        Path()
          ..moveTo(-23.2, -35)
          ..quadraticBezierTo(-26, -39, -23.8, -42)
          ..quadraticBezierTo(-22, -39, -22.6, -35)
          ..quadraticBezierTo(-20.6, -31, -22.6, -27.8)
          ..quadraticBezierTo(-24.6, -31, -23.2, -35)
          ..close(),
        accent,
        ink,
        1.1,
      )
      ..inkedDisc(-22.4, -35, 1.6, trim, ink, 1);
    part(
      Path()
        ..moveTo(-28, -13)
        ..cubicTo(-26, -23, -17, -27, -6, -27)
        ..lineTo(10, -27)
        ..cubicTo(22, -27, 32, -20, 33.6, -12)
        ..quadraticBezierTo(33.6, -5.5, 25, -5.5)
        ..lineTo(-20, -5.5)
        ..quadraticBezierTo(-28, -5.5, -28, -13)
        ..close(),
      main,
      detail: () {
        // the ribs under its skin
        for (double x = -22; x < 30; x += 6) {
          canvas.drawPath(
            Path()
              ..moveTo(x, -28)
              ..quadraticBezierTo(x + (x - 2) * 0.12, -16, x, -5),
            pen(ink.withValues(alpha: 0.16), 1),
          );
        }
        canvas.fillPath(
          Path()
            ..moveTo(-30, -12.6)
            ..lineTo(18, -12.6)
            ..quadraticBezierTo(27, -12.6, 40, -14.6)
            ..lineTo(40, -11)
            ..quadraticBezierTo(27, -9.8, 18, -9.8)
            ..lineTo(-30, -9.8)
            ..close(),
          accent,
        );
      },
    );
    windows(-18.4, -20.4, 5, w: 4.4);
    glass(
      Path()
        ..moveTo(16, -22.8)
        ..quadraticBezierTo(24, -21.4, 27.6, -15.4)
        ..lineTo(16, -15.4)
        ..close(),
    );
    canvas.line(21.4, -21.4, 21.8, -15.6, mask, 1.1);
    lamp(30.4, -12.6, 1.7);
  }

  /// The little engine of the high mountains: a water tank on its back, an open cab and a garland of marigolds.
  void mountainClimber() {
    chassis(-22, 24);
    pilot(21, 30.5, second);
    part(polygon(const [(15.6, -24), (15, -36), (21, -36), (20.4, -24)]), second);
    block(13, -39, 10, 3.2, trim, 1.4);
    part(
      Path()
        ..moveTo(3, -29)
        ..quadraticBezierTo(3, -35, 7, -35)
        ..quadraticBezierTo(11, -35, 11, -29)
        ..close(),
      trim,
    );
    part(roundedPath(-10, -22, 36, 12, 4), second);
    // the tank that sits over the boiler
    part(
      roundedPath(-10, -30, 23.6, 16, 5),
      main,
      detail: () {
        box(-12, -27.4, 30, 1.2, trim);
        box(-12, -17.4, 30, 1.2, trim);
      },
    );
    // the cab: posts, a coal box and a round roof
    part(
      polygon(const [(-26, -18), (-9, -18), (-9, -8), (-26, -8)]),
      main,
      detail: () => box(-28, -11.6, 22, 1.4, trim),
    );
    canvas
      ..box(-24.4, -31, 14, 13, c.loco.window)
      ..box(-26, -32, 2.8, 15, ink)
      ..box(-11.4, -32, 2.8, 15, ink)
      ..box(-25.3, -32, 1.4, 14.4, trim)
      ..box(-10.7, -32, 1.4, 14.4, trim);
    part(
      Path()
        ..moveTo(-29.5, -30.6)
        ..quadraticBezierTo(-17.5, -38.6, -5.5, -30.6)
        ..close(),
      second,
    );
    // the garland
    final Path string = Path()
      ..moveTo(-8, -25.4)
      ..quadraticBezierTo(0, -15.4, 8, -24.4)
      ..quadraticBezierTo(16, -13, 25, -21);
    canvas.drawPath(string, pen(ink, 1));
    for (final PathMetric m in string.computeMetrics()) {
      int i = 0;
      for (double d = 0; d <= m.length; d += 2.7, i++) {
        final Offset p = m.getTangentForOffset(d)!.position;
        canvas.inkedDisc(p.dx, p.dy, 1.45, i.isEven ? accent : trim, ink, 0.7);
      }
    }
    lamp(27, -18.6, 3.1);
  }

  /// The mountain giant of the north: a long high boiler, big smoke deflectors and a snow plough.
  void fjordGiant() {
    chassis(-26, 27);
    // the plough
    part(
      Path()
        ..moveTo(25, -12)
        ..lineTo(30, -12)
        ..quadraticBezierTo(31.4, -6, 36, -1.6)
        ..lineTo(25, -1.6)
        ..close(),
      accent,
      line: 1.2,
    );
    part(polygon([(13, -30), (21.6, -30), (20.4, -37.6), (14.2, -37.6)]), second);
    block(12.8, -40, 9, 3.4, trim, 1.4);
    block(-5.6, -34, 7, 6, trim, 3);
    block(4, -33.4, 6, 5, second, 2.6);
    // the boiler, dark at the smokebox
    part(
      roundedPath(-15, -30.6, 42.6, 17.6, 5),
      main,
      detail: () {
        box(12.6, -32, 20, 22, second);
        for (final double x in const [-7, 2.4, 11.4]) {
          box(x, -32, 1.6, 22, trim);
        }
      },
    );
    part(
      Path()
        ..moveTo(-27.4, -9)
        ..lineTo(-27.4, -33)
        ..lineTo(-11.6, -33)
        ..lineTo(-11.6, -14)
        ..lineTo(24, -14)
        ..lineTo(28, -9)
        ..close(),
      main,
      detail: () {
        box(-30, -12.6, 70, 1.5, trim);
      },
    );
    block(-30, -36, 20.6, 3.8, second, 1.6);
    // the smoke deflector
    part(
      polygon([(12.6, -27.4), (26, -29.4), (27.6, -15.2), (12.6, -15.2)]),
      main,
      detail: () {
        canvas
          ..fillPath(polygon([(13.4, -15), (18.2, -23.6), (23, -15)]), c.white)
          ..fillPath(polygon([(18.6, -15), (22.6, -21), (27, -15)]), trim);
      },
    );
    glass(roundedPath(-24.4, -29.6, 9.4, 8.2, 1.4));
    lamp(29, -22, 2.6);
  }
}
