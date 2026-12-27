import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/passenger/passenger_look.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';

const double _half = 9;
const double _top = 11;

/// What a passenger carries, with (0, 0) where its feet stand: a suitcase or a briefcase in the hand, a backpack on
/// the back.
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
          canvas
            ..inked(roundedPath(-7.2, -7.6, 4.6, 6.2, 1.8), c.scene.backpack, c.ink, 0.7)
            ..inked(roundedPath(-7.6, -4, 3, 2.3, 0.8), c.lighter(c.scene.backpack, 0.2), c.ink, 0.45)
            // the strap over the shoulder
            ..drawPath(
              Path()
                ..moveTo(-3, -6.6)
                ..quadraticBezierTo(-0.6, -5.6, -1.4, -2.4),
              pen(c.scene.backpack, 1),
            );
      }
    })
    .paint(canvas, -_half, -_top, colors: c);
