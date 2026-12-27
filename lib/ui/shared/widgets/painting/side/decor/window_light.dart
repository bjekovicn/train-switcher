import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';

/// Lit windows with their light round them, laid over a car or a station when it gets dark. [origin] is where (0, 0)
/// of the windows is in the picture; a [wall] round them lies in the shade, so they stand out.
Sprite _windowLight(ArtPalette c, String key, Size size, Offset origin, List<RRect> windows, {Path? wall}) =>
    SpriteCache.shared.get(('window light', key), size.width, size.height, (canvas, _) {
      canvas.translate(origin.dx, origin.dy);
      if (wall != null) {
        canvas.fillPath(wall, c.scene.nightLight.withValues(alpha: 0.55));
      }
      final Path all = Path();
      windows.forEach(all.addRRect);
      for (final (double blur, double alpha) in const [(4.0, 0.9), (1.6, 0.9)]) {
        canvas.drawPath(
          all,
          Paint()
            ..color = c.scene.lamp.withValues(alpha: alpha)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
        );
      }
      canvas.fillPath(all, c.scene.lampLight);
    });

/// The windows of a passenger car, and how they lie in it.
const int carWindows = 4;
RRect carWindow(int i) => rounded(-14.8 + i * 7.6, -17.8, 6.2, 4.6, 1.2);

/// The lit windows of a car; (24, 34) of the picture is the rail under its middle.
Sprite carLight(ArtPalette c) => _windowLight(c, 'car', const Size(48, 36), const Offset(24, 34), [
  for (int i = 0; i < carWindows; i++) carWindow(i),
]);

/// The two windows of a station.
final List<RRect> stationWindows = [rounded(-17, -23, 9, 10, 2), rounded(8, -23, 9, 10, 2)];

/// The lit windows of a station and its wall in the shade; (30, 34) of the picture is its foot.
Sprite stationLight(ArtPalette c) => _windowLight(
  c,
  'station',
  const Size(60, 40),
  const Offset(30, 34),
  stationWindows,
  wall: Path()..addRect(const Rect.fromLTRB(-23, -28, 23, -3)),
);
