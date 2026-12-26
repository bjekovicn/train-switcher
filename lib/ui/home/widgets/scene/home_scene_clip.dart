import 'package:material_ui/material_ui.dart';

/// Cuts the scrolling home at its top and sides, and lets the scene show [below] it: behind the navigation bar and
/// the banner.
class HomeSceneClip extends CustomClipper<Rect> {
  const HomeSceneClip({required this.below});

  final double below;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, size.width, size.height + below);

  @override
  bool shouldReclip(HomeSceneClip old) => old.below != below;
}
