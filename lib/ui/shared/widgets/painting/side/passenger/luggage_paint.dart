import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/passenger/passenger_look.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';

const double _half = 9;
const double _top = 12;

/// What a passenger carries, with (0, 0) where its feet stand: a suitcase or a briefcase in the hand, or the
/// strap of a backpack.
void paintBag(Canvas canvas, ArtPalette c, Bag bag) => SpriteCache.shared
    .get(('bag', bag), _half * 2, _top + 2, resolution: 4.5, (canvas, _) {
      canvas.translate(_half, _top);
      switch (bag) {
        case Bag.suitcase:
          canvas
            ..drawPath(roundedPath(3.7, -6.3, 2.8, 2.6, 0.9), pen(c.ink, 0.9))
            ..inked(roundedPath(2, -4.9, 6.2, 4.7, 0.9), c.scene.suitcase, c.ink, 0.7)
            ..box(3.2, -4.9, 0.8, 4.7, c.scene.straw)
            ..box(6.2, -4.9, 0.8, 4.7, c.scene.straw);
        case Bag.briefcase:
          canvas
            ..drawPath(roundedPath(3.8, -5.4, 2.6, 2.2, 0.8), pen(c.ink, 0.8))
            ..inked(roundedPath(2, -4.2, 6.2, 3.9, 0.6), c.scene.furHat, c.ink, 0.7)
            ..line(2.2, -2.7, 8, -2.7, c.ink, 0.45)
            ..box(4.6, -3.2, 1, 1.1, c.scene.gold, 0.2);
        case Bag.backpack:
          // only the strap over the shoulder; the pack itself is behind the passenger
          final Path strap = Path()
            ..moveTo(-3.2, -5.7)
            ..cubicTo(-0.2, -5.2, -0.2, -2.6, -3, -1.8);
          canvas
            ..drawPath(strap, pen(c.ink, 1.8))
            ..drawPath(strap, pen(c.scene.leather, 1));
      }
    })
    .paint(canvas, -_half, -_top, colors: c);

/// The backpack of a traveller, drawn before the passenger who wears it: a tall pack with a flap, a pocket and a rolled
/// blanket on top.
void paintBackpack(Canvas canvas, ArtPalette c) => SpriteCache.shared
    .get('backpack', _half * 2, _top + 2, resolution: 4.5, (canvas, _) {
      final Color cloth = c.scene.backpack;
      canvas
        ..translate(_half, _top)
        ..inked(roundedPath(-8, -8.8, 7, 7.6, 2), cloth, c.ink, 0.7)
        // the pocket
        ..inked(roundedPath(-7.2, -4.3, 4.6, 2.5, 0.8), c.lighter(cloth, 0.25), c.ink, 0.45)
        // the flap and its buckle
        ..inked(
          Path()
            ..moveTo(-8, -6.6)
            ..quadraticBezierTo(-8, -8.8, -6, -8.8)
            ..lineTo(-1, -8.8)
            ..lineTo(-1, -5.6)
            ..lineTo(-6.6, -5.6)
            ..quadraticBezierTo(-8, -5.6, -8, -6.6)
            ..close(),
          c.scene.leather,
          c.ink,
          0.6,
        )
        ..box(-5.7, -6.4, 1.3, 1.5, c.scene.gold, 0.3)
        ..inked(roundedPath(-7.9, -10.7, 6.6, 2.4, 1.2), c.scene.straw, c.ink, 0.6)
        ..line(-6.3, -10.4, -6.3, -8.6, c.scene.leather, 0.6);
    })
    .paint(canvas, -_half, -_top, colors: c);
