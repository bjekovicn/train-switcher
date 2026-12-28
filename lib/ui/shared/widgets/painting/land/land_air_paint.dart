import 'dart:math' as math;
import 'dart:ui';

import '/core/theme/scene_colors.dart';
import '/ui/shared/widgets/painting/land/land.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// What moves in the air over the board of [land] at [time]: snow, leaves, petals, sparks, fireflies, and the northern
/// lights. Under the trains, few and faint, so nothing hides a train or a station.
void paintLandAir(Canvas canvas, ArtPalette c, Land land, double time, Rect area) {
  final (Color color, int count, double size, double fall) = switch (land) {
    Land.winter => (c.scene.snow, 34, 1.7, 24.0),
    Land.aurora => (c.scene.snow, 18, 1.4, 14.0),
    Land.autumn => (c.scene.leaf, 11, 2.8, 20.0),
    Land.blossom => (land.colors(c).plants[0].$2, 20, 2.6, 17.0),
    Land.volcano => (land.colors(c).plants[1].$2, 20, 1.7, -26.0),
    Land.jungle => (c.scene.lampLight, 13, 1.8, 0.0),
    _ => (c.white, 0, 0.0, 0.0),
  };
  if (land == Land.aurora) {
    _lights(canvas, land.colors(c), time, area);
  }
  for (int i = 0; i < count; i++) {
    final double speed = fall * (0.7 + noise(i + 0.3) * 0.6);
    final double y = (noise(i) * area.height + time * speed) % area.height;
    final double x = noise(i + 0.6) * area.width + math.sin(time * (0.5 + noise(i + 0.9)) + i) * 14;
    // a firefly blinks where it is
    final double a = fall == 0 ? 0.15 + 0.6 * math.max(0, math.sin(time * 1.6 + i * 1.9)) : 0.5;
    canvas.disc(area.left + x, area.top + y, size, color.withValues(alpha: a));
  }
}

void _lights(Canvas canvas, LandColors land, double time, Rect area) {
  for (int k = 0; k < 2; k++) {
    final Path ribbon = Path();
    final double base = area.center.dy - 60 + k * 110;
    for (int i = 0; i <= 24; i++) {
      final double x = area.left + area.width * i / 24;
      final double y = base + math.sin(i * 0.42 + time * 0.25 + k * 2) * 34;
      i == 0 ? ribbon.moveTo(x, y) : ribbon.lineTo(x, y);
    }
    final Color color = k == 0 ? land.plants[1].$1 : land.stone;
    canvas
      ..drawPath(ribbon, pen(color.withValues(alpha: 0.05), 84))
      ..drawPath(ribbon, pen(color.withValues(alpha: 0.07), 48))
      ..drawPath(ribbon, pen(color.withValues(alpha: 0.09), 18));
  }
}
