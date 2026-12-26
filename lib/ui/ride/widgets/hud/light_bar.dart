import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// How light the world is, under the score: from the moon to the sun.
class LightBar extends StatelessWidget {
  const LightBar({required this.light, required this.repaint, super.key});

  /// 0..1.
  final double Function() light;
  final ValueListenable<int> repaint;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: const Size(132, 14), painter: _LightBarPainter(light, ArtPalette.of(context), repaint)),
  );
}

class _LightBarPainter extends CustomPainter {
  _LightBarPainter(this.light, this.c, ValueListenable<int> repaint) : super(repaint: repaint);

  final double Function() light;
  final ArtPalette c;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final double to = 16 + (size.width - 32) * light().clamp(0.0, 1.0);
    canvas
      ..line(16, y, size.width - 16, y, c.ink, 9)
      ..line(16, y, size.width - 16, y, c.app.lifeOff, 4.5)
      ..line(16, y, to, y, c.scene.gold, 4.5)
      ..inkedDisc(6, y, 4.5, c.scene.moonlight, c.ink)
      ..disc(8, y - 1.5, 3.4, c.ink)
      ..inkedDisc(size.width - 6, y, 5, c.scene.sun, c.ink);
  }

  @override
  bool shouldRepaint(_LightBarPainter old) => true;
}
