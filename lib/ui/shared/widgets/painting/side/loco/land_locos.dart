import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/loco/loco_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// The locomotives of the Junction lands (Nick, 28.12.): each one looks like the land it comes from.
extension LandLocos on LocoPen {
  /// The desert caravan: a small steam engine with a hump of a water tank and a striped awning over its cab.
  void desertCaravan() {
    chassis(-26, 28);
    pilot(24, 33, second);
    part(polygon(const [(14, -28), (22, -28), (21, -37), (15, -37)]), second);
    block(13.4, -39.4, 9.2, 3.4, trim, 1.4);
    // the hump
    part(
      Path()
        ..moveTo(-7, -26)
        ..cubicTo(-5, -38, 7, -38, 10, -26)
        ..close(),
      accent,
    );
    part(
      roundedPath(-10, -28, 38, 16.6, 6),
      main,
      detail: () {
        for (final double x in const [-1.0, 9.0, 19.0]) {
          box(x, -30, 1.7, 20, trim);
        }
      },
    );
    part(polygon(const [(-27, -31), (-9, -31), (-9, -9), (-27, -9)]), main, detail: () => box(-30, -14, 26, 6, second));
    glass(roundedPath(-23, -27.6, 10, 9, 1.6));
    // the awning
    part(
      polygon(const [(-29, -37), (-8, -37), (-4, -29.5), (-32, -29.5)]),
      c.scene.linen,
      detail: () {
        for (double x = -34; x < 0; x += 8) {
          slant(x, x + 4, -38, -29, accent, lean: -2);
        }
      },
    );
    canvas.inkedDisc(28.4, -20, 3.4, trim, ink, 1);
    lamp(28.4, -20, 2);
  }

  /// The snow plough: a heavy box with an orange beacon and a huge curved blade that throws the snow aside.
  void snowPlough() {
    chassis(-26, 24);
    block(-18, -36, 7, 4, accent, 2);
    part(
      polygon(const [(-27, -32), (10, -32), (15, -21), (15, -8), (-27, -8)]),
      main,
      detail: () {
        box(-30, -15, 60, 8, second);
        for (double x = -30; x < 20; x += 8) {
          slant(x, x + 4, -15, -7, accent, lean: 4);
        }
        slats(-24, -27, 5, h: 8, step: 3.2);
      },
    );
    glass(polygon(const [(0, -28.6), (8.4, -28.6), (11.6, -20), (0, -20)]));
    // the blade
    part(
      Path()
        ..moveTo(15, -27)
        ..quadraticBezierTo(18, -10, 36, -1.2)
        ..lineTo(14, -1.2)
        ..close(),
      trim,
      detail: () => canvas.drawPath(
        Path()
          ..moveTo(15.4, -22)
          ..quadraticBezierTo(18.5, -9, 33, -2.6),
        pen(accent, 2.6),
      ),
    );
    // the snow it throws
    canvas
      ..inkedDisc(30, -13, 3.6, c.scene.snow, ink, 1)
      ..inkedDisc(35, -9, 2.6, c.scene.snow, ink, 1)
      ..inkedDisc(25, -19.4, 2.4, c.scene.snow, ink, 1);
    lamp(5, -34.6, 2.3);
  }

  /// The blossom express: a soft round tram with an arched roof, petals along its side and a lantern in front.
  void blossomTram() {
    chassis(-25, 27);
    part(
      Path()
        ..moveTo(-27, -5.5)
        ..lineTo(-27, -25)
        ..quadraticBezierTo(-27, -28, -24, -28)
        ..lineTo(20, -28)
        ..cubicTo(29, -27, 31, -18, 31, -11)
        ..quadraticBezierTo(31, -5.5, 26, -5.5)
        ..close(),
      main,
      detail: () => box(-30, -14, 70, 10, second),
    );
    // the roof turns up at both ends
    part(
      Path()
        ..moveTo(-32, -30)
        ..quadraticBezierTo(-24, -29, -20, -35)
        ..lineTo(15, -35)
        ..quadraticBezierTo(20, -29, 29, -30)
        ..quadraticBezierTo(24, -25.6, 18, -25.6)
        ..lineTo(-22, -25.6)
        ..quadraticBezierTo(-28, -25.6, -32, -30)
        ..close(),
      second,
    );
    windows(-21, -22.8, 4, h: 5);
    glass(
      Path()
        ..moveTo(11, -23.4)
        ..lineTo(20, -23.4)
        ..quadraticBezierTo(26, -22, 27, -15.6)
        ..lineTo(11, -15.6)
        ..close(),
    );
    for (final (double x, double y) in const [(-19.0, -10.0), (-5.0, -9.4), (9.0, -10.0)]) {
      for (int i = 0; i < 5; i++) {
        final double a = i * math.pi * 2 / 5 - math.pi / 2;
        canvas.disc(x + math.cos(a) * 2.7, y + math.sin(a) * 2.7, 2, accent);
      }
      canvas.disc(x, y, 1.3, trim);
    }
    lamp(26.4, -10.6, 2.4);
  }

  /// The northern lights: a low night train with a glass roof and ribbons of light that run along its side.
  void northernLights() {
    chassis();
    part(
      Path()
        ..moveTo(-24, -26)
        ..quadraticBezierTo(-22, -34, -14, -34)
        ..lineTo(0, -34)
        ..quadraticBezierTo(9, -33, 13, -25)
        ..close(),
      c.loco.glass,
      detail: () {
        for (final double x in const [-13.0, -2.0]) {
          box(x, -36, 1.4, 12, mask);
        }
      },
    );
    part(
      Path()
        ..moveTo(-27, -5.5)
        ..lineTo(-27, -25)
        ..quadraticBezierTo(-27, -27, -25, -27)
        ..lineTo(6, -27)
        ..cubicTo(20, -27, 30, -18, 35, -9.6)
        ..quadraticBezierTo(35.4, -5.5, 29, -5.5)
        ..close(),
      main,
      detail: () {
        for (final (double y, Color color, double w) in [
          (-11.0, second, 4.4),
          (-14.8, accent, 3.0),
          (-8.0, trim, 1.8),
        ]) {
          final Path ribbon = Path()..moveTo(-30, y);
          for (double x = -30; x < 36; x += 3) {
            ribbon.lineTo(x, y + math.sin(x * 0.19) * 2.2);
          }
          canvas.drawPath(ribbon, pen(color, w));
        }
        for (final (double x, double y) in const [(-22.0, -23.0), (-8.0, -21.6), (4.0, -23.6)]) {
          canvas.disc(x, y, 0.9, c.white);
        }
      },
    );
    glass(
      Path()
        ..moveTo(8, -24)
        ..quadraticBezierTo(17, -22.6, 23, -16.6)
        ..lineTo(9.6, -16.6)
        ..close(),
    );
    lamp(29.6, -10.6, 2.1);
  }
}
