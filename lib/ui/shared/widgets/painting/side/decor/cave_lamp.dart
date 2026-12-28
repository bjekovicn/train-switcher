import 'dart:ui';

import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';

/// An old railway lantern beside an underground station; it hangs from the ceiling or from the track above.
abstract final class CaveLamp {
  /// The flame is this far under the hook.
  static const double drop = 11.5;

  static const double _width = 16;
  static const double _height = 22;

  /// The lantern with its hook at ([x], [y]) and its light round it.
  static void paint(Canvas canvas, ArtPalette c, double x, double y) {
    paintGlow(canvas, c, x, y + drop, 30, c.scene.lamp, 0.6, add: true);
    _sprite(c).paint(canvas, x - _width / 2, y - 1, colors: c);
  }

  // A ring, a brass hood, glass with a flame behind two bars, a brass foot.
  static Sprite _sprite(ArtPalette c) => SpriteCache.shared.get('cave lamp', _width, _height, (canvas, _) {
    final Color brass = c.scene.sun;
    canvas
      ..translate(_width / 2, 1)
      ..line(0, 0, 0, 3, c.ink, 1.6)
      ..drawCircle(const Offset(0, 4), 2, pen(c.ink, 1.4))
      ..inked(polygon(const [(-2.2, 5.4), (2.2, 5.4), (5.6, 8.4), (-5.6, 8.4)]), brass, c.ink, 1.1)
      ..inked(
        polygon(const [(-4.2, 8.6), (4.2, 8.6), (5, 12), (3.8, 15.6), (-3.8, 15.6), (-5, 12)]),
        c.scene.lamp,
        c.ink,
        1.1,
      )
      ..fillPath(polygon(const [(0, 9), (2.3, 12.6), (1.5, 14.8), (-1.5, 14.8), (-2.3, 12.6)]), c.scene.lampLight)
      ..line(-2.9, 9, -2.9, 15.2, c.ink, 0.7)
      ..line(2.9, 9, 2.9, 15.2, c.ink, 0.7)
      ..inked(roundedPath(-5, 15.8, 10, 2.6, 1), brass, c.ink, 1.1);
  });
}
