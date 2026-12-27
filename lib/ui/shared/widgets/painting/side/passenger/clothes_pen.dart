import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Draws one passenger and what it wears; (0, 0) is where the feet stand. The clothes on the body keep the [color] of
/// the passenger, because it is the colour of the station; only small things have colours of their own.
class ClothesPen {
  const ClothesPen(this.canvas, this.c, this.color);

  final Canvas canvas;
  final ArtPalette c;
  final TrainColor color;

  Color get main => c.car(color);
  Color get line => c.line(color);
  Color get ink => c.ink;

  /// Folds, buttons and belts on [main].
  Color get fold => color == TrainColor.black ? c.scene.darkGlow : c.darker(main, 0.3);

  /// The round passenger without any clothes.
  void plainBody() => canvas
    ..inked(roundedPath(-3.4, -10.5, 6.8, 10.5, 3.4), main, line, 0.9)
    ..box(-2.5, -9.4, 5, 4.4, c.scene.skin, 2.2);

  /// The head over a long body, [lift] higher than the plain one, and the body itself, [hem] wide to each side.
  void tallBody(double lift, {double hem = 4.5}) => canvas
    ..inked(roundedPath(-3.4, -11 - lift, 6.8, 7, 3.4), main, line, 0.9)
    ..inked(
      Path()
        ..moveTo(-3.3, -7)
        ..quadraticBezierTo(-3, -8.6, 0, -8.6)
        ..quadraticBezierTo(3, -8.6, 3.3, -7)
        ..lineTo(hem, -0.4)
        ..lineTo(-hem, -0.4)
        ..close(),
      main,
      line,
      0.9,
    )
    ..box(-2.5, -9.4 - lift, 5, 4.4, c.scene.skin, 2.2);

  // Hats, on the head of the plain body. A taller passenger moves the canvas first.

  /// A round crown from the forehead up, [top] is its height.
  void crown(Color fill, Color line, {double top = -14.2, double half = 3.5}) => canvas.inked(
    Path()
      ..moveTo(-half, -9.8)
      ..cubicTo(-half, top - 1, half, top - 1, half, -9.8)
      ..close(),
    fill,
    line,
    0.7,
  );

  /// A flat brim, [half] wide to each side.
  void brim(double half, Color fill, {double y = -10.4}) =>
      canvas.inked(roundedPath(-half, y, half * 2, 1.4, 0.7), fill, ink, 0.7);

  /// A red hat with a white rim and a pompom that hangs to the side.
  void santaHat() => canvas
    ..inked(
      Path()
        ..moveTo(-3.7, -10)
        ..cubicTo(-3.4, -14.5, -0.5, -16.6, 2.4, -15.6)
        ..quadraticBezierTo(4.8, -14.8, 5.4, -12)
        ..quadraticBezierTo(3.6, -13.2, 3.7, -10)
        ..close(),
      c.scene.santaRed,
      ink,
      0.7,
    )
    ..inkedDisc(5.4, -11.6, 1.4, c.scene.fur, ink, 0.6)
    ..inked(roundedPath(-4.2, -11, 8.4, 2.1, 1), c.scene.fur, ink, 0.6);
}
