import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';

/// What a passenger wears on the head in winter.
enum WinterHat {
  ushanka,
  beanie,
  fedora,
  flatCap;

  /// The hat of passenger [n]: neighbours always wear different ones.
  static WinterHat of(int n) => values[n % values.length];
}

const double _half = 8;
const double _top = 20.5;

/// How much higher the head is than without the coat.
const double winterLift = 2.5;

/// A passenger dressed for the snow, without the eyes: a long coat with a fur collar and hem, and a [hat]. The coat
/// keeps the colour of the passenger, because it is the colour of the station.
Sprite winterPassenger(ArtPalette c, TrainColor color, WinterHat hat) =>
    SpriteCache.shared.get(('winter passenger', color, hat), _half * 2, _top + 2, resolution: 4.5, (canvas, _) {
      canvas.translate(_half, _top);
      final Color coat = c.car(color);
      final Color line = c.line(color);
      final Color fold = color == TrainColor.black ? c.scene.darkGlow : c.darker(coat, 0.3);
      final Path body = Path()
        ..moveTo(-3.3, -7)
        ..quadraticBezierTo(-3, -8.6, 0, -8.6)
        ..quadraticBezierTo(3, -8.6, 3.3, -7)
        ..lineTo(4.5, -0.4)
        ..lineTo(-4.5, -0.4)
        ..close();
      canvas
        ..inked(roundedPath(-3.4, -11 - winterLift, 6.8, 7, 3.4), coat, line, 0.9)
        ..inked(body, coat, line, 0.9)
        ..line(0, -6.2, 0, -1.6, fold, 0.6)
        ..disc(1.3, -5, 0.5, fold)
        ..disc(1.3, -3, 0.5, fold)
        ..box(-4.4, -1.3, 8.8, 1.2, c.scene.fur, 0.6)
        ..translate(0, -winterLift)
        ..box(-2.5, -9.4, 5, 4.4, c.scene.skin, 2.2)
        ..inked(roundedPath(-2.9, -5.5, 5.8, 1.2, 0.6), c.scene.fur, c.ink, 0.45);
      switch (hat) {
        case WinterHat.ushanka:
          canvas
            // the flaps over the ears
            ..inked(roundedPath(-4.6, -11, 2.2, 5.6, 1.1), c.scene.furHat, c.ink, 0.7)
            ..inked(roundedPath(2.4, -11, 2.2, 5.6, 1.1), c.scene.furHat, c.ink, 0.7)
            ..inked(roundedPath(-4, -14.6, 8, 5, 2.4), c.scene.furHat, c.ink, 0.7)
            ..inked(roundedPath(-3.6, -12.4, 7.2, 3, 1.4), c.scene.furHatLight, c.ink, 0.6);
        case WinterHat.beanie:
          canvas
            ..inked(
              Path()
                ..moveTo(-3.6, -9.8)
                ..cubicTo(-3.6, -15.2, 3.6, -15.2, 3.6, -9.8)
                ..close(),
              coat,
              line,
              0.8,
            )
            ..inkedDisc(0, -14.6, 1.6, c.scene.fur, c.ink, 0.6)
            ..inked(roundedPath(-4, -11, 8, 2, 1), c.scene.fur, c.ink, 0.6);
        case WinterHat.fedora:
          canvas
            ..inked(
              Path()
                ..moveTo(-3.2, -10)
                ..lineTo(-2.7, -14.2)
                ..quadraticBezierTo(-1.4, -15.2, 0, -14.2)
                ..quadraticBezierTo(1.4, -15.2, 2.7, -14.2)
                ..lineTo(3.2, -10)
                ..close(),
              c.scene.feltHat,
              c.ink,
              0.7,
            )
            ..box(-3.1, -11.6, 6.2, 1.4, coat)
            ..inked(roundedPath(-5.6, -10.4, 11.2, 1.4, 0.7), c.scene.feltHat, c.ink, 0.7);
        case WinterHat.flatCap:
          canvas
            ..inked(
              Path()
                ..moveTo(-3.8, -9.8)
                ..cubicTo(-4.6, -14, 2.4, -14.6, 4.2, -10.4)
                ..lineTo(4.2, -9.8)
                ..close(),
              c.scene.tweed,
              c.ink,
              0.7,
            )
            ..inked(roundedPath(0.8, -10.6, 5, 1.3, 0.6), c.scene.tweed, c.ink, 0.7);
      }
    });

/// [winterPassenger] with (0, 0) where the feet stand.
void paintWinterPassenger(Canvas canvas, ArtPalette c, TrainColor color, WinterHat hat) =>
    winterPassenger(c, color, hat).paint(canvas, -_half, -_top, colors: c);
