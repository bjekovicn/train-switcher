import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/loco/loco_pen.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Diesel and electric locomotives.
extension ClassicLocos on LocoPen {
  /// The first one: a friendly box with a round roof, two portholes and a lamp on its forehead.
  void classicBox() {
    chassis();
    block(-16, -34, 7, 5, second);
    part(
      Path()
        ..moveTo(-26, LocoPen.floor)
        ..lineTo(-26, -29)
        ..lineTo(20, -29)
        ..quadraticBezierTo(24, -29, 25, -25)
        ..lineTo(28, -15)
        ..lineTo(28, LocoPen.floor)
        ..close(),
      second,
      detail: () {
        box(-30, -16.5, 64, 12, main);
        box(-30, -17.5, 64, 2.2, accent);
      },
    );
    part(
      Path()
        ..moveTo(-28, -27.5)
        ..quadraticBezierTo(-26, -32, -20, -32)
        ..lineTo(16, -32)
        ..quadraticBezierTo(23, -32, 26, -27.5)
        ..close(),
      main,
    );
    glass(polygon(const [(11, -26), (21.5, -26), (24, -19), (11, -19)]));
    porthole(-17, -22.5, 3);
    porthole(-7, -22.5, 3);
    porthole(3, -22.5, 3);
    lamp(26.5, -12.2, 2.6);
  }

  /// A diesel with a big round nose under a small windscreen, and a pale stripe that runs down it.
  void bulldogDiesel() {
    chassis();
    for (final double x in const [-20.0, -10.0, 0.0]) {
      block(x, -32.2, 7, 4, trim);
    }
    part(
      Path()
        ..moveTo(-27, LocoPen.floor)
        ..lineTo(-27, -29.5)
        ..lineTo(10, -29.5)
        ..quadraticBezierTo(14, -29.5, 16, -26)
        ..lineTo(18.5, -21.5)
        ..cubicTo(26, -21.5, 32.5, -18, 32.5, -10)
        ..lineTo(31, LocoPen.floor)
        ..close(),
      main,
      detail: () {
        canvas.fillPath(
          Path()
            ..moveTo(-30, -14.5)
            ..lineTo(6, -14.5)
            ..quadraticBezierTo(18, -14.5, 22, -23)
            ..lineTo(36, -23)
            ..lineTo(36, -13)
            ..quadraticBezierTo(24, -14, 14, -9.5)
            ..lineTo(-30, -9.5)
            ..close(),
          second,
        );
        slats(-22, -26, 8, h: 4, step: 2.9);
      },
    );
    porthole(-15, -18.5, 2.3);
    porthole(-4, -18.5, 2.3);
    glass(polygon(const [(6, -26.5), (12.5, -26.5), (15.3, -20.5), (6, -20.5)]));
    lamp(28.6, -16.5, 2.4);
  }

  /// An electric one with a cab at both ends, two pantographs and a flash of lightning.
  void doubleElectric() {
    chassis();
    pantograph(-13, -28);
    pantograph(12, -28);
    block(-4, -31.5, 9, 4, trim);
    part(
      Path()
        ..moveTo(-24, LocoPen.floor)
        ..lineTo(-27, -14)
        ..lineTo(-20, -28.5)
        ..lineTo(21, -28.5)
        ..lineTo(29, -14)
        ..lineTo(26, LocoPen.floor)
        ..close(),
      main,
      detail: () {
        box(-30, -11.5, 64, 8, second);
        slats(-9, -26, 6, h: 5, step: 3.2);
      },
    );
    glass(polygon(const [(12.5, -25.5), (19, -25.5), (24, -16.5), (12.5, -16.5)]));
    glass(polygon(const [(-18, -25.5), (-12.5, -25.5), (-12.5, -16.5), (-22.5, -16.5)]));
    canvas.inked(
      polygon(const [(3.5, -20), (-7, -12.4), (-0.8, -12.4), (-4, -6.8), (7, -14.6), (1, -14.6)]),
      accent,
      ink,
      1,
    );
    lamp(26.3, -11.5);
  }

  /// The night train: a round roof, warm arched windows, the moon and stars on its side.
  void nightExpress() {
    chassis();
    part(
      Path()
        ..moveTo(-26, LocoPen.floor)
        ..lineTo(-26, -24)
        ..quadraticBezierTo(-26, -33, -17, -33)
        ..lineTo(11, -33)
        ..quadraticBezierTo(23, -33, 26.5, -20)
        ..quadraticBezierTo(29, -12, 29, LocoPen.floor)
        ..close(),
      main,
      detail: () {
        canvas.fillPath(
          Path()
            ..moveTo(-30, -35)
            ..lineTo(-30, -27.5)
            ..lineTo(12, -27.5)
            ..quadraticBezierTo(20, -28, 24, -35)
            ..close(),
          second,
        );
        box(-30, -9.4, 64, 1.6, trim);
      },
    );
    for (final double x in const [-22.0, -14.5, -7.0]) {
      final Path window = Path()
        ..moveTo(x, -16)
        ..lineTo(x, -21.5)
        ..arcToPoint(Offset(x + 5, -21.5), radius: const Radius.circular(2.5))
        ..lineTo(x + 5, -16)
        ..close();
      canvas.inked(window, c.loco.window, mask, 1.1);
    }
    // the moon
    canvas.fillPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: const Offset(6, -18), radius: 5.6)),
        Path()..addOval(Rect.fromCircle(center: const Offset(8.8, -19.6), radius: 4.7)),
      ),
      accent,
    );
    for (final (double x, double y, double r) in const [(9.6, -19.6, 1.9), (-18, -12.4, 1.4), (-3, -12.4, 1.7)]) {
      star(x, y, r);
    }
    glass(
      Path()
        ..moveTo(14, -25.5)
        ..lineTo(19, -25.5)
        ..quadraticBezierTo(22.5, -23, 23.8, -17)
        ..lineTo(14, -17)
        ..close(),
    );
    lamp(26, -12.3, 2.3);
  }

  void star(double x, double y, double r, [Color? color]) => canvas.fillPath(
    polygon([
      for (int i = 0; i < 10; i++)
        (
          x + math.sin(i * math.pi / 5) * (i.isOdd ? r * 0.45 : r),
          y - math.cos(i * math.pi / 5) * (i.isOdd ? r * 0.45 : r),
        ),
    ]),
    color ?? accent,
  );

  /// The mountain crocodile: a tall cab in the middle and a long low snout at both ends.
  void crocodile() {
    chassis(-27, 28);
    pantograph(1, -33);
    for (final double side in const [-1.0, 1.0]) {
      part(
        polygon([(side * 8, -24), (side * 24, -20.5), (side * 29.5, -16), (side * 29.5, -8), (side * 8, -8)]),
        main,
        detail: () {
          box(-32, -11, 64, 5, second);
          slats(side > 0 ? 13 : -22.5, -18, 4, h: 5.5, step: 2.8);
        },
      );
    }
    part(
      polygon(const [(-10, -32), (12, -32), (13.5, -8), (-11.5, -8)]),
      main,
      detail: () => box(-14, -11, 30, 5, second),
    );
    block(-13, -34, 28, 3.4, accent, 1.7);
    glass(polygon(const [(4.5, -28.5), (10, -28.5), (10.6, -20), (4.5, -20)]));
    glass(polygon(const [(-8, -28.5), (-2.5, -28.5), (-2.5, -20), (-8.6, -20)]));
    canvas.line(-9, -15.5, 11, -15.5, accent, 1.6);
    lamp(28.3, -13, 2.3);
  }

  /// A smooth modern electric under the snowy mountains painted on its side.
  void alpine() {
    chassis();
    pantograph(-15, -31);
    final Path body = Path()
      ..moveTo(-27, LocoPen.floor)
      ..lineTo(-27, -25)
      ..quadraticBezierTo(-26, -31.5, -18, -31.5)
      ..lineTo(8, -31.5)
      ..cubicTo(20, -31.5, 27, -25, 29.5, -13)
      ..lineTo(30, LocoPen.floor)
      ..close();
    part(
      body,
      main,
      detail: () {
        canvas
          ..fillPath(
            polygon(const [
              (-30, -14),
              (-22, -21),
              (-15, -13),
              (-7, -24.5),
              (2, -13),
              (8, -18),
              (16, -10),
              (34, -8),
              (34, 0),
              (-30, 0), //
            ]),
            accent,
          )
          ..fillPath(
            polygon(const [
              (-30, -10), (-24, -14), (-17, -8), (-7, -16), (2, -8), (9, -12), (18, -5), (-30, -5), //
            ]),
            second,
          )
          ..fillPath(polygon(const [(-7, -24.5), (-10.8, -19), (-8, -20), (-6.4, -18), (-4.6, -20), (-3, -19)]), second)
          ..fillPath(polygon(const [(-22, -21), (-25, -18.4), (-22.6, -18.8), (-21, -17.4), (-19.4, -18.2)]), second);
      },
    );
    glass(
      Path()
        ..moveTo(9, -27.5)
        ..cubicTo(18, -27, 23, -23, 25, -16.5)
        ..lineTo(14.5, -16.5)
        ..close(),
      shine: 0.45,
    );
    lamp(27.4, -11.2, 2);
  }

  /// A fast express of the sixties: round as an egg at both ends, sand above and wine below.
  void roundExpress() {
    chassis();
    pantograph(-11, -30);
    for (final double x in const [0.0, 8.0]) {
      block(x, -33, 6, 4, trim);
    }
    part(
      Path()
        ..moveTo(-22, LocoPen.floor)
        ..cubicTo(-29, -7, -29, -17, -25, -23)
        ..quadraticBezierTo(-21, -30.5, -13, -30.5)
        ..lineTo(13, -30.5)
        ..quadraticBezierTo(22, -30.5, 27, -23)
        ..cubicTo(31, -16, 32, -7, 24, LocoPen.floor)
        ..close(),
      main,
      detail: () {
        box(-32, -14, 66, 10, second);
        box(-32, -15.4, 66, 1.6, accent);
        slats(-10, -26.5, 7, h: 6.5, step: 2.8);
      },
    );
    glass(
      Path()
        ..moveTo(13, -26.5)
        ..lineTo(18, -26.5)
        ..quadraticBezierTo(23.5, -23.5, 25.8, -18)
        ..lineTo(13, -18)
        ..close(),
    );
    glass(
      Path()
        ..moveTo(-14, -26.5)
        ..lineTo(-17, -26.5)
        ..quadraticBezierTo(-22, -23.5, -24, -18)
        ..lineTo(-14, -18)
        ..close(),
    );
    lamp(28, -10.7, 2.1);
    lamp(22.4, -10.7, 1.7);
  }

  /// The gecko: a small shunter with its cab at the back, round eyes and spots.
  void gecko() {
    chassis(-25, 27);
    block(4, -27, 4, 7, second);
    part(
      Path()
        ..moveTo(-8, -9)
        ..lineTo(-8, -22)
        ..lineTo(18, -22)
        ..quadraticBezierTo(29, -21, 29, -13)
        ..lineTo(29, -9)
        ..close(),
      main,
      detail: () {
        for (final (double x, double y, double r) in const [
          (-3, -18, 1.7), (3, -14.5, 1.4), (8, -18.4, 1.9), (13.5, -14.4, 1.5), (18, -18, 1.4), //
        ]) {
          canvas.disc(x, y, r, accent);
        }
      },
    );
    part(polygon(const [(-26, -32), (-6, -32), (-5, -9), (-26, -9)]), main, detail: () => box(-28, -14, 26, 6, second));
    block(-28.5, -34.5, 25, 3.8, second, 1.8);
    glass(polygon(const [(-13.5, -28.5), (-8.6, -28.5), (-8, -18.5), (-13.5, -18.5)]));
    glass(polygon(const [(-23, -28.5), (-16.5, -28.5), (-16.5, -18.5), (-23, -18.5)]));
    // the running board with warning stripes
    part(
      roundedPath(-28, -11, 58, 4.2, 1.2),
      accent,
      lit: false,
      line: 1.2,
      detail: () {
        for (double x = -30; x < 32; x += 6) {
          slant(x, x + 3, -12, -6, second, lean: 3);
        }
      },
    );
    // its eye
    canvas
      ..inkedDisc(23, -21.5, 4, c.loco.lamp, ink, 1.2)
      ..box(22.6, -24, 1.7, 5, ink, 0.8);
  }

  /// A freight diesel: a long hood full of grilles, the cab near the front, railings and chevrons on its short nose.
  void freightHauler() {
    chassis(-26, 28);
    for (final double x in const [-23.0, -14.0]) {
      block(x, -30.5, 7, 4, trim);
    }
    part(
      polygon(const [(-27, -27), (3, -27), (3, -9), (-27, -9)]),
      second,
      detail: () {
        slats(-24.4, -24.4, 8, h: 6, step: 2.9);
        box(-30, -16.6, 40, 2, accent);
      },
    );
    part(
      polygon(const [(12, -22), (27, -20.5), (30.5, -9), (12, -9)]),
      main,
      detail: () {
        for (final double x in const [14.6, 20.8, 27.0]) {
          canvas.fillPath(
            polygon([(x, -23), (x + 3.2, -23), (x + 6.2, -15.5), (x + 3.2, -8), (x, -8), (x + 3, -15.5)]),
            accent,
          );
        }
      },
    );
    part(
      polygon(const [(-2, -33.5), (13, -33.5), (15.5, -22), (15.5, -9), (-2, -9)]),
      main,
      detail: () => box(-4, -16.6, 24, 2, accent),
    );
    block(-4.5, -36, 20, 3.8, second, 1.7);
    glass(polygon(const [(7, -29.8), (11.4, -29.8), (13.2, -20.5), (7, -20.5)]));
    glass(polygon(const [(0.6, -29.8), (4.6, -29.8), (4.6, -20.5), (0.6, -20.5)]));
    block(-29, -10.8, 61, 3.4, trim, 1);
    lamp(24, -23, 2.3);
  }
}
