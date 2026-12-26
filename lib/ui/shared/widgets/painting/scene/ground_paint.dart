import 'dart:ui';

import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/world_art.dart';

/// The land under the line, with trees and rocks behind it; none where [clear] says so (world x). The canvas is
/// already moved by the frame's lift.
void paintGround(Canvas canvas, SceneFrame f, {bool Function(double x)? clear}) {
  const double cell = 74;
  for (int i = ((f.from - 40) / cell).floor(); i <= ((f.to + 40) / cell).ceil(); i++) {
    final double x = i * cell + noise(i * 5) * 40;
    if (noise(i * 1.7) < 0.45 || (clear != null && clear(x))) {
      continue;
    }
    final Sprite s = WorldArt.plant(f.colors, f.world, noise(i * 11) < 0.6 ? 0 : 1);
    final double k = 0.75 + noise(i * 7) * 0.4;
    s.paint(canvas, f.x(x) - s.width / 2 * k, 233 - s.height * k, scale: k, colors: f.colors);
  }
  const double w = WorldArt.earthWidth;
  const double top = SceneFrame.rail + 1;
  final Sprite earth = WorldArt.earth(f.colors, f.world);
  final double bottom = f.view.bottom - f.lift;
  const double end = top + WorldArt.earthHeight - 1;
  if (bottom > end) {
    canvas.drawRect(
      Rect.fromLTRB(f.view.left - 10, end, f.view.right + 10, bottom + 10),
      Paint()..color = WorldArt.deepEarth(f.colors, f.world),
    );
  }
  for (double x = f.view.left - f.from % w; x < f.view.right + 8; x += w) {
    // a hair wider than its place, so that no seam shows between two pictures
    canvas.drawImageRect(
      earth.image,
      earth.source.deflate(1),
      Rect.fromLTWH(x, top, w + 0.6, WorldArt.earthHeight),
      Paint()..filterQuality = FilterQuality.low,
    );
  }
}
