import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

int benchDark = 0;

/// Darkens the land painted so far to the light of the frame, and lets every spot shine into the dark. Screen
/// coordinates; the heights of [spots] are on the ground canvas.
void paintDarkness(Canvas canvas, SceneFrame f, Iterable<LightSpot> spots) {
  if (f.light > 0.985) {
    return;
  }
  final ArtPalette c = f.colors;
  final Rect all = f.view.inflate(10);
  if (benchDark == 2) {
    return;
  }
  void lights(Canvas canvas) {
    canvas.drawRect(all, Paint()..color = f.ambient);
    final (Offset, double)? heavenly = f.heavenly;
    if (heavenly != null) {
      paintGlow(canvas, c, heavenly.$1.dx, heavenly.$1.dy, heavenly.$2, c.scene.warm, 0.9, add: true);
    }
    for (final LightSpot s in spots) {
      if (f.sees(s.x, s.radius)) {
        paintGlow(canvas, c, s.x, s.y + f.lift, s.radius, s.color, s.alpha, add: true);
      }
    }
  }

  if (benchDark == 3) {
    const double k = 0.5;
    final PictureRecorder r = PictureRecorder();
    lights(
      Canvas(r)
        ..scale(k)
        ..translate(-all.left, -all.top),
    );
    final Picture p = r.endRecording();
    final int w = (all.width * k).ceil();
    final int h = (all.height * k).ceil();
    final Image i = p.toImageSync(w, h);
    p.dispose();
    canvas.drawImageRect(
      i,
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      all.topLeft & Size(w / k, h / k),
      Paint()
        ..blendMode = BlendMode.modulate
        ..filterQuality = FilterQuality.low,
    );
    i.dispose();
    return;
  }
  canvas.saveLayer(all, Paint()..blendMode = benchDark == 1 ? BlendMode.modulate : BlendMode.multiply);
  lights(canvas);
  canvas.restore();
}

/// The light of a train on the land: along its headlight and round every vehicle at [cars].
List<LightSpot> trainSpots(SceneFrame f, List<Offset> cars, double angle) {
  final double dx = math.cos(angle);
  final double dy = math.sin(angle);
  final Offset head = cars.first;
  return [
    for (int i = 0; i < 4; i++)
      (
        x: head.dx + dx * (50 + i * 48),
        y: head.dy - 14 + dy * (50 + i * 48),
        radius: 42.0 + i * 18,
        color: f.colors.scene.headlight,
        alpha: f.lamps * 0.75,
      ),
    for (final Offset car in cars)
      (x: car.dx, y: car.dy - 10, radius: 58, color: f.colors.scene.lamp, alpha: f.lamps * 0.6),
  ];
}

/// The villages light up house by house as it gets dark ([awake] 0..1). Screen coordinates; [clear] hides windows behind a
/// junction (screen x).
void paintWindows(Canvas canvas, SceneFrame f, double awake, {bool Function(double x)? clear}) {
  final Color light = f.colors.scene.window.withValues(alpha: 0.25 + f.glow * 0.75);
  final Paint paint = Paint()..color = light;
  for (final (Rect window, double order) in f.windows) {
    if (noise(order) >= 0.08 + awake * 0.95 || (clear != null && clear(window.left))) {
      continue;
    }
    canvas.drawRect(window, paint);
  }
}

/// The beam of the headlight. The canvas is moved to the rail under the locomotive and turned with it.
void paintBeam(Canvas canvas, ArtPalette c, double strength) {
  if (strength < 0.05) {
    return;
  }
  final Color light = c.scene.headlight;
  canvas.drawPath(
    polygon(const [(27, -22), (217, -59), (217, 23), (27, -15)]),
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = Gradient.linear(const Offset(27, 0), const Offset(217, 0), [
        light.withValues(alpha: math.min(0.62, 0.5 * strength)),
        light.withValues(alpha: 0),
      ]),
  );
  paintGlow(canvas, c, 28, -19, 26, light, math.min(1, strength), add: true);
}
