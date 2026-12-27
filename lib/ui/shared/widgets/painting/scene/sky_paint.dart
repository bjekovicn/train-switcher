import 'dart:math' as math;
import 'dart:ui';

import '/core/theme/scene_colors.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/world_art.dart';

/// The sky: its colours, stars, the moon that goes down while the sun comes up, and clouds. Screen coordinates.
void paintSky(Canvas canvas, SceneFrame f) {
  final ArtPalette c = f.colors;
  final SceneColors s = c.scene;
  final Rect v = f.view;
  final double light = f.light;
  final WorldColors w = f.world.colors(c);
  final (List<Color> a, List<Color> b, double t) = light < 0.5
      ? (w.night, w.dawn, light * 2)
      : (w.dawn, w.day, light * 2 - 1);
  // the whole land is darkened later, so the sky is painted lighter by the same amount
  Color undimmed(Color x) => Color.from(
    alpha: 1,
    red: math.min(1, x.r / f.ambient.r),
    green: math.min(1, x.g / f.ambient.g),
    blue: math.min(1, x.b / f.ambient.b),
  );
  final double deep = f.horizon - v.top;
  canvas.drawRect(
    v.inflate(10),
    Paint()
      ..shader = Gradient.linear(
        Offset(0, v.top),
        Offset(0, f.horizon),
        [for (int i = 0; i < 3; i++) undimmed(Color.lerp(a[i], b[i], t)!)],
        const [0, 0.55, 1],
      ),
  );
  final double night = (1 - light * 1.7).clamp(0.0, 1.0);
  if (night > 0.02) {
    for (int i = 0; i < 34; i++) {
      canvas.box(
        v.left + noise(i) * v.width,
        v.top + noise(i * 5) * deep * 0.75,
        1 + noise(i * 3) * 1.2,
        1 + noise(i * 3) * 1.2,
        c.white.withValues(alpha: night * (0.5 + 0.35 * math.sin(f.time * 1.5 + i * 7))),
      );
    }
  }
  final Offset sun = Offset(v.left + v.width * 0.7, f.horizon + 34 - light * (deep * 0.4 + 70));
  final Offset moon = Offset(v.left + v.width * 0.4, v.top + deep * 0.36 + light * 230);
  if (light > 0.12) {
    f.heavenly = (sun, 210);
    canvas
      ..disc(sun.dx, sun.dy, 58, s.sunHalo)
      ..disc(sun.dx, sun.dy, 42, s.sunRing)
      ..disc(sun.dx, sun.dy, 28, s.sun);
  }
  if (moon.dy < f.horizon + 40) {
    if (light < 0.3) {
      f.heavenly = (moon, 130);
    }
    canvas.disc(moon.dx, moon.dy, 21, c.white);
  }
  // Soft clouds drift slowly; the far ones are smaller and paler (Nick, 26.12.: clouds, not lanterns).
  const int clouds = 6;
  final double span = math.max(1300, v.width + 400);
  for (int i = 0; i < clouds; i++) {
    final double far = i.isEven ? 1 : 0.62;
    final double run =
        i * span / clouds + noise(i * 9) * 150 - f.camera * (0.012 + far * 0.016) - f.time * (1.2 + far * 1.6);
    final double x = v.left + run % span - 200;
    final double y = v.top + deep * (0.12 + noise(i * 5) * 0.36);
    final double k = (0.85 + noise(i * 2) * 0.55) * far;
    canvas.drawPath(
      Path()
        ..addRRect(rounded(x - 50 * k, y - 8 * k, 100 * k, 16 * k, 8 * k))
        ..addOval(Rect.fromCircle(center: Offset(x - 20 * k, y - 8 * k), radius: 13 * k))
        ..addOval(Rect.fromCircle(center: Offset(x + 2 * k, y - 12 * k), radius: 18 * k))
        ..addOval(Rect.fromCircle(center: Offset(x + 25 * k, y - 7 * k), radius: 12 * k)),
      Paint()..color = c.white.withValues(alpha: (0.1 + light * 0.72) * (0.55 + far * 0.45)),
    );
  }
}

/// Slow motion: a great clock opens in the sky, [open] 0..1. It runs with the time that is left ([left] 1..0): the big
/// hand goes round once and takes the white ring with it, and when both hands meet at twelve, slow motion is over.
void paintSkyClock(Canvas canvas, SceneFrame f, Offset at, double open, double left) {
  if (open < 0.02) {
    return;
  }
  final ArtPalette c = f.colors;
  final double r = 92 * (0.7 + 0.3 * open);
  Color white(double a) => c.white.withValues(alpha: a * open);
  void ticks(int count, double from, double Function(int i) length, double width, Color color) {
    final Path p = Path();
    for (int i = 0; i < count; i++) {
      final double a = i * math.pi * 2 / count;
      final Offset d = Offset(math.sin(a), -math.cos(a));
      p
        ..moveTo(d.dx * from, d.dy * from)
        ..lineTo(d.dx * (from + length(i)), d.dy * (from + length(i)));
    }
    canvas.drawPath(p, pen(color, width, cap: StrokeCap.butt));
  }

  void hand(double angle, double length, double width) =>
      canvas.line(0, 0, math.sin(angle) * length, -math.cos(angle) * length, white(1), width);
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..disc(0, 0, r, c.app.hourglass.withValues(alpha: 0.34 * open))
    ..drawCircle(Offset.zero, r, pen(white(0.4), 7))
    ..drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r),
      -math.pi / 2 - math.pi * 2 * left,
      math.pi * 2 * left,
      false,
      pen(white(1), 7),
    )
    ..save()
    ..rotate(f.time * 0.12);
  ticks(24, r + 4, (_) => 9, 5, white(0.5));
  canvas.restore();
  ticks(12, r - 22, (i) => i % 3 == 0 ? 13 : 6, 3, white(1));
  hand(-math.pi * 2 * left, r * 0.7, 5);
  hand(-math.pi * 2 * left / 12, r * 0.45, 7);
  canvas
    ..disc(0, 0, 7, c.scene.gold.withValues(alpha: open))
    ..restore();
}

/// The three layers of hills behind the line; collects the windows that can light up. Screen coordinates.
void paintHills(Canvas canvas, SceneFrame f) {
  const List<double> speed = [0.07, 0.16, 0.34];
  const List<double> climb = [0.3, 0.5, 0.8];
  const double w = WorldArt.layerWidth;
  const double h = WorldArt.layerHeight;
  for (int d = 0; d < 3; d++) {
    final Sprite s = WorldArt.layer(f.colors, f.world, d);
    final double y = 235 - h + f.lift - f.tilt * (1 - climb[d]) - (2 - d) * 14;
    double x = f.view.left - (f.camera * speed[d]) % w;
    final Color base = f.world.colors(f.colors).layers[d];
    canvas.box(f.view.left - 10, y + h - 1, f.view.width + 20, 60, base);
    for (; x < f.view.right + 8; x += w) {
      s.paint(canvas, x, y, colors: f.colors);
      for (final Rect window in s.marks.windows) {
        if (f.sees(x + window.left, 5)) {
          f.windows.add((window.translate(x, y), window.left * 0.37 + window.top));
        }
      }
    }
  }
}
