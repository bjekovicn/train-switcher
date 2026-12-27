import 'dart:math' as math;
import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/world.dart';

// What hangs on a station and stands beside it. (0, 0) is the foot of the station, as in its own picture.

/// The lower edge of the roof: how far it goes to each side, and its height.
const double _eave = 30;
const double _eaveY = -28;

/// Icicles under the roof, longer and shorter ones.
void paintIcicles(Canvas canvas, ArtPalette c) {
  for (double x = -_eave + 1.5; x < _eave; x += 4) {
    final double length = 2.6 + noise(x * 3) * 4.2;
    final double half = 0.9 + length * 0.06;
    canvas
      ..inked(polygon([(x - half, _eaveY), (x + half, _eaveY), (x, _eaveY + length)]), c.scene.ice, c.ink, 0.5)
      ..line(x - 0.2, _eaveY + 0.6, x - 0.1, _eaveY + length * 0.5, c.white, 0.5);
  }
}

/// How many bulbs of the fairy lights shine at the same time: every second one.
const int fairyPhases = 2;

const int _bulbs = 11;

// The wire hangs in three bows from the edge of the roof.
Offset _bulb(double i) {
  final double u = i / (_bulbs - 1);
  return Offset(-_eave + u * _eave * 2, _eaveY + 1 + math.sin(u * 3 % 1 * math.pi) * 3);
}

/// Fairy lights along the edge of the roof: the wire and its bulbs, not shining.
void paintFairyLights(Canvas canvas, ArtPalette c) {
  canvas.drawPath(
    Path()..addPolygon([for (double i = 0; i < _bulbs - 0.9; i += 0.2) _bulb(i)], false),
    pen(c.scene.wire, 0.8),
  );
  for (int i = 0; i < _bulbs; i++) {
    final Offset at = _bulb(i.toDouble());
    canvas.inkedDisc(at.dx, at.dy + 1, 1.25, _bulbColor(c, i), c.ink, 0.5);
  }
}

Color _bulbColor(ArtPalette c, int i) => c.scene.fairyLights[i % c.scene.fairyLights.length];

/// Half of the bulbs shining ([phase] 0 or 1), laid over the station. (74, 54) of the picture is its foot.
Sprite fairyGlow(ArtPalette c, int phase) => SpriteCache.shared.get(('fairy glow', phase), 148, 66, (canvas, _) {
  canvas.translate(74, 54);
  for (int i = phase; i < _bulbs; i += fairyPhases) {
    final Offset at = _bulb(i.toDouble()) + const Offset(0, 1);
    final Color color = _bulbColor(c, i);
    canvas
      ..drawCircle(
        at,
        5,
        Paint()..shader = Gradient.radial(at, 5, [color.withValues(alpha: 0.85), color.withValues(alpha: 0)]),
      )
      ..disc(at.dx, at.dy, 1.3, c.lighter(color, 0.65));
  }
});

// The size of the picture of a snowman; its foot is in the middle, one unit above the lower edge.
const Size _snowmanSize = Size(24, 30);

/// A snowman in a scarf of the colour of its station.
Sprite snowman(ArtPalette c, TrainColor color) => SpriteCache.shared.get(
  (World.winter, 'snowman', color),
  _snowmanSize.width,
  _snowmanSize.height,
  resolution: 4,
  (canvas, _) {
    canvas
      ..translate(_snowmanSize.width / 2, _snowmanSize.height - 1)
      ..line(-5, -11, -9.5, -15, c.scene.trunk, 1.1)
      ..line(-8, -13.6, -8.6, -16.2, c.scene.trunk, 0.8)
      ..line(5, -11, 9.5, -14, c.scene.trunk, 1.1)
      ..inkedDisc(0, -5.6, 5.6, c.white, c.ink, 0.9)
      ..inkedDisc(0, -12.4, 4.4, c.white, c.ink, 0.9)
      ..disc(0, -5.6, 5.6, c.white)
      ..disc(1.2, -5, 0.6, c.ink)
      ..disc(1.2, -7.6, 0.6, c.ink)
      ..inkedDisc(0, -18, 3.7, c.white, c.ink, 0.9)
      ..inked(roundedPath(-3.6, -15.8, 7.2, 1.9, 0.9), c.car(color), c.line(color), 0.6)
      ..inked(roundedPath(-3, -14.6, 2, 4.6, 0.8), c.car(color), c.line(color), 0.6)
      ..disc(-0.7, -18.7, 0.55, c.ink)
      ..disc(1.9, -18.7, 0.55, c.ink)
      ..inked(polygon(const [(0.6, -18.1), (0.6, -16.8), (5, -17)]), c.car(TrainColor.orange), c.ink, 0.45)
      ..inked(roundedPath(-2.8, -26, 5.6, 5, 0.8), c.scene.feltHat, c.ink, 0.7)
      ..box(-2.8, -22.7, 5.6, 1.3, c.car(color))
      ..inked(roundedPath(-4.8, -21.6, 9.6, 1.3, 0.6), c.scene.feltHat, c.ink, 0.7);
  },
);

/// A [snowman] that stands at ([x], [y]).
void paintSnowman(Canvas canvas, ArtPalette c, TrainColor color, double x, double y) =>
    snowman(c, color).paint(canvas, x - _snowmanSize.width / 2, y - _snowmanSize.height + 1, colors: c);
