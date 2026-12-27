import 'dart:math' as math;
import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// One frame of the side view, as every scene painter sees it. The rail is always at height [rail]; the canvas is
/// moved down by [lift] for everything on the ground (the sky does not move).
class SceneFrame {
  SceneFrame({
    required this.colors,
    required this.view,
    required this.camera,
    required this.lift,
    required this.tilt,
    required this.world,
    required this.light,
    required this.time,
  });

  static const double rail = 222;

  final ArtPalette colors;

  /// What is visible on the screen (it can be wider and higher than the stage).
  final Rect view;

  /// World x of screen x 0.
  final double camera;
  final double lift;

  /// The part of [lift] that is the camera following a climbing train (the hills follow it only a little).
  final double tilt;
  final World world;

  /// 0 deep night, 0.5 sunrise, 1 full day.
  final double light;
  final double time;

  late final double glow = (1.25 - light).clamp(0.0, 1.0);

  /// How much the lamps add to the dark (little by day).
  late final double lamps = 1 - light * 0.85;

  /// 0..1: how much the windows of the train and of the stations shine. They light up in the dusk.
  late final double night = ((0.85 - light) / 0.45).clamp(0.0, 1.0);

  /// Height of the horizon on the screen.
  late final double horizon = math.max(view.top + 60, 178 + lift);

  /// The colour everything in the land is multiplied with.
  late final Color ambient = light < 0.5
      ? Color.lerp(colors.scene.nightLight, colors.scene.dawnLight, light * 2)!
      : Color.lerp(colors.scene.dawnLight, colors.scene.white, light * 2 - 1)!;

  /// The sun or the moon: a big soft light in the sky (set by the sky painter).
  (Offset, double)? heavenly;

  /// Windows on the screen that can light up, with the number that decides when each one does.
  final List<(Rect, double)> windows = [];

  double x(double world) => world - camera;

  bool sees(double x, [double margin = 0]) => x > view.left - margin && x < view.right + margin;

  /// The visible stretch of the line in world units.
  double get from => camera + view.left;
  double get to => camera + view.right;
}

/// A light in the dark: where (screen x, height on the ground canvas), how far it shines and its colour.
typedef LightSpot = ({double x, double y, double radius, Color color, double alpha});

/// Adds a soft light of [color] to the picture.
void paintGlow(
  Canvas canvas,
  ArtPalette c,
  double x,
  double y,
  double radius,
  Color color,
  double alpha, {
  bool add = false,
}) {
  if (alpha <= 0.01) {
    return;
  }
  final Sprite s = SpriteCache.shared.glow(color, c);
  canvas.drawImageRect(
    s.image,
    s.source,
    Rect.fromCircle(center: Offset(x, y), radius: radius),
    Paint()
      ..filterQuality = FilterQuality.low
      ..blendMode = add ? BlendMode.plus : BlendMode.srcOver
      ..color = c.white.withValues(alpha: math.min(1, alpha)),
  );
}
