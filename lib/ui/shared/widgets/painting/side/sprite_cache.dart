import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';

/// Where the lamps and the windows of a sprite are (sprite units); its drawing fills them in.
class SpriteMarks {
  final List<Offset> lamps = [];
  final List<Rect> windows = [];
}

/// A picture that was drawn once: [width] × [height] world units, with the lamps and windows that light up on it.
class Sprite {
  const Sprite(this.image, this.width, this.height, this.marks);

  final Image image;
  final double width;
  final double height;
  final SpriteMarks marks;

  Rect get source => Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());

  void paint(Canvas canvas, double x, double y, {double scale = 1, double alpha = 1, required ArtPalette colors}) {
    canvas.drawImageRect(
      image,
      source,
      Rect.fromLTWH(x, y, width * scale, height * scale),
      Paint()
        ..filterQuality = FilterQuality.low
        ..color = colors.white.withValues(alpha: alpha),
    );
  }
}

/// Everything of the side view that never changes is drawn once and reused as a picture, so a frame is a few dozen
/// images instead of thousands of shapes. The pictures of a world are dropped when the train has left it.
class SpriteCache {
  SpriteCache._();

  /// One cache for the whole app: home and the ride show the same trains and worlds.
  static final SpriteCache shared = SpriteCache._();

  /// Pixels per world unit (a phone shows 2.5 to 3).
  static const double sharp = 2.6;

  final Map<Object, Sprite> _sprites = {};

  /// The picture under [key]; the first time it is drawn by [draw] on [width] × [height] units.
  Sprite get(
    Object key,
    double width,
    double height,
    void Function(Canvas canvas, SpriteMarks marks) draw, {
    double resolution = sharp,
  }) {
    final Sprite? known = _sprites[key];
    if (known != null) {
      return known;
    }
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder)..scale(resolution);
    final SpriteMarks marks = SpriteMarks();
    draw(canvas, marks);
    final Picture picture = recorder.endRecording();
    final Sprite made = Sprite(
      picture.toImageSync((width * resolution).ceil(), (height * resolution).ceil()),
      width,
      height,
      marks,
    );
    picture.dispose();
    return _sprites[key] = made;
  }

  /// A soft round light in [color].
  Sprite glow(Color color, ArtPalette colors) => get(('glow', color), 64, 64, resolution: 2, (canvas, _) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 64, 64),
      Paint()
        ..shader = Gradient.radial(
          const Offset(32, 32),
          32,
          [for (int i = 0; i <= 8; i++) color.withValues(alpha: math.pow(1 - i / 8, 2.2).toDouble())],
          [for (int i = 0; i <= 8; i++) i / 8],
        ),
    );
  });

  /// Drops the pictures whose key [test] accepts.
  void drop(bool Function(Object key) test) => _sprites.removeWhere((key, sprite) {
    final bool out = test(key);
    if (out) {
      sprite.image.dispose();
    }
    return out;
  });

  /// Drops everything: the graphics memory can be lost while the app is in the background.
  void clear() => drop((_) => true);
}
