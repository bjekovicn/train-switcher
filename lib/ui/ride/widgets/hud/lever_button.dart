import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// The big red lever at the bottom right: every tap moves the switch to the next track, and it always shows where the
/// lever stands (Nick, 26.12.).
class LeverButton extends StatelessWidget {
  const LeverButton({required this.position, required this.repaint, required this.onTap, super.key});

  static const Size size = Size(96, 104);

  /// Where the lever stands: 0 the top track, 1 the lowest.
  final double Function() position;
  final ValueListenable<int> repaint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.switchTrack,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => onTap(),
      child: CustomPaint(size: size, painter: _LeverPainter(position, ArtPalette.of(context), repaint)),
    ),
  );
}

class _LeverPainter extends CustomPainter {
  _LeverPainter(this.position, this.c, ValueListenable<int> repaint) : super(repaint: repaint);

  final double Function() position;
  final ArtPalette c;

  @override
  void paint(Canvas canvas, Size size) {
    final Path base = Path()
      ..moveTo(16, 126)
      ..lineTo(24, 100)
      ..quadraticBezierTo(26, 94, 32, 94)
      ..lineTo(88, 94)
      ..quadraticBezierTo(94, 94, 96, 100)
      ..lineTo(104, 126)
      ..close();
    canvas
      ..scale(size.width / 120)
      ..save()
      ..translate(60, 104)
      ..rotate((-34 + 68 * position()) * math.pi / 180)
      ..translate(-60, -104)
      ..line(60, 100, 60, 44, c.ink, 22)
      ..line(60, 100, 60, 44, c.scene.leverRod, 12)
      ..line(57, 98, 57, 46, c.white, 4)
      ..disc(60, 31, 26, c.ink)
      ..disc(60, 31, 21, c.darker(c.scene.hurt, 0.4))
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: const Offset(60, 31), radius: 21)))
      ..disc(58, 27, 20, c.scene.hurt)
      ..restore()
      ..save()
      ..translate(53, 22)
      ..rotate(-28 * math.pi / 180)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 16, height: 10),
        Paint()..color = c.white.withValues(alpha: 0.85),
      )
      ..restore()
      ..restore()
      ..inked(base, c.scene.leverBase, c.ink, 3)
      ..line(38, 104, 82, 104, c.ink, 9);
  }

  @override
  bool shouldRepaint(_LeverPainter old) => true;
}
