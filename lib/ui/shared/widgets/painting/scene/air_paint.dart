import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// Snow in winter, leaves in autumn, blossom in spring.
void paintWeather(Canvas canvas, SceneFrame f, double time) {
  final ArtPalette c = f.colors;
  final (Color color, int count, double size)? fall = switch (f.world) {
    World.winter => (c.scene.snow, 34, 1.8),
    World.autumn => (c.scene.leaf, 9, 2.6),
    World.spring => (c.scene.blossom, 9, 2.2),
    _ => null,
  };
  if (fall == null) {
    return;
  }
  final (Color color, int count, double size) = fall;
  final Paint paint = Paint()..color = color.withValues(alpha: 0.8);
  final double w = f.view.width + 20;
  final double h = SceneFrame.rail + f.lift - f.view.top;
  for (int i = 0; i < count; i++) {
    final double r = size * (0.6 + noise(i) * 0.6);
    final double x =
        (noise(i * 3) * 1000 - f.camera * (0.3 + noise(i) * 0.2) + math.sin(time + i) * 14) % w + f.view.left - 10;
    final double y = f.view.top + (noise(i * 7) * h + time * 24 * (0.7 + noise(i))) % h;
    if (f.world == World.winter) {
      canvas.drawCircle(Offset(x, y), r, paint);
      continue;
    }
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(time + i)
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 1.1), paint)
      ..restore();
  }
}

/// Streaks of wind that grow with the speed ([strength] 0..1); golden under a rocket.
void paintSpeedLines(Canvas canvas, SceneFrame f, double strength, {required bool golden}) {
  if (strength < 0.05) {
    return;
  }
  final ArtPalette c = f.colors;
  final Paint paint = Paint()
    ..blendMode = BlendMode.plus
    ..color = (golden ? c.scene.goldGlow : c.white).withValues(alpha: (golden ? 0.5 : 0.35) * strength);
  for (int i = 0; i < 8; i++) {
    final double u = (noise(i * 3) + f.time * (1.6 + noise(i))) % 1;
    canvas.drawRect(
      Rect.fromLTWH(
        f.view.left + (1 - u) * (f.view.width + 240) - 200,
        f.view.top + noise(i * 9) * f.view.height,
        60 + noise(i * 5) * 130,
        1.6,
      ),
      paint,
    );
  }
}
