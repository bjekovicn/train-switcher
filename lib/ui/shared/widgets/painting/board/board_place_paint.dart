import 'dart:math' as math;
import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The front of a station: walls in its colour, a darker roof with a clock, a big door. [at] is its middle.
void paintBoardStation(Canvas canvas, ArtPalette c, TrainColor color, Offset at, double scale, {double alpha = 1}) =>
    SpriteCache.shared
        .get(('hall', color), 66, 64, (canvas, _) {
          canvas.translate(33, 34);
          _hall(canvas, c, color);
        })
        .paint(canvas, at.dx - 33 * scale, at.dy - 36 * scale, scale: scale, alpha: alpha, colors: c);

void _hall(Canvas canvas, ArtPalette c, TrainColor color) {
  final Color base = c.car(color);
  final bool black = color == TrainColor.black;
  final Color rim = c.line(color);
  final Path walls = roundedPath(-21, -16, 42, 37, 5);
  final Color roof = switch (color) {
    TrainColor.white => c.scene.whiteRoof,
    TrainColor.black => c.scene.darkRoof,
    _ => c.darker(base, 0.32),
  };
  final Path door = Path()
    ..addRRect(
      RRect.fromLTRBAndCorners(
        -8.5,
        -6,
        8.5,
        21,
        topLeft: const Radius.circular(8.5),
        topRight: const Radius.circular(8.5),
      ),
    );
  canvas
    ..box(-25, 20, 50, 5, c.ink.withValues(alpha: 0.2), 2.5)
    ..inked(walls, base, rim, 1.7)
    ..save()
    ..clipPath(walls)
    ..box(-21, -16, 42, 10, c.lighter(base, black ? 0.14 : 0.24))
    ..restore()
    ..inked(roundedPath(-26, -23, 52, 11, 4), roof, rim, 1.7)
    ..fillPath(door, black ? c.scene.darkDoor : c.darker(base, 0.72))
    ..box(-18, -2, 6.5, 9, c.scene.warm, 1.5)
    ..box(11.5, -2, 6.5, 9, c.scene.warm, 1.5)
    ..inkedDisc(0, -18, 7.2, c.white, c.ink)
    ..line(0, -22, 0, -18, c.ink, 1.6)
    ..line(0, -18, 3, -18, c.ink, 1.6);
}

/// The mouth of a tunnel at the left edge. [lit]: a train is about to leave, its rim shines in [glow].
void paintBoardTunnel(Canvas canvas, ArtPalette c, World world, Offset at, {Color? glow, double alpha = 1}) {
  if (alpha <= 0) {
    return;
  }
  Path arch(double d) => Path()
    ..moveTo(6, -28 - d)
    ..lineTo(-14, -28 - d)
    ..arcTo(Rect.fromCircle(center: const Offset(-14, 0), radius: 28 + d), -math.pi / 2, -math.pi, false)
    ..lineTo(6, 28 + d)
    ..close();
  canvas
    ..save()
    ..translate(at.dx, at.dy);
  if (glow != null) {
    paintGlow(canvas, c, -10, 0, 58, glow, 0.95 * alpha);
  }
  Color a(Color x) => x.withValues(alpha: alpha);
  canvas
    ..inked(arch(6), a(glow ?? world.colors(c).stone.first), a(c.ink), 1.7)
    ..inked(arch(0), a(c.app.tunnel), a(c.ink), 1.2)
    ..restore();
}
