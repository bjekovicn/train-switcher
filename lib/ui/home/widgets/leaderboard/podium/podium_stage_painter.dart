import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Behind the podium: light rays and a glow round the winner, and confetti in the train colours.
class PodiumStagePainter extends CustomPainter {
  const PodiumStagePainter({required this.colors});

  final AppColors colors;

  static const int _rays = 18;
  static const int _confetti = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, 62);
    final double reach = size.width * 0.5;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final Rect round = Rect.fromCircle(center: center, radius: reach);
    final RadialGradient fade = RadialGradient(
      colors: [colors.accent.withValues(alpha: 0.36), colors.accent.withValues(alpha: 0)],
    );
    final Paint light = Paint()..shader = fade.createShader(round);
    final Rect glow = Rect.fromCircle(center: center, radius: reach * 0.6);
    const double step = 2 * math.pi / _rays;
    for (int i = 0; i < _rays; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..arcTo(round, i * step - step / 4, step / 2, false)
          ..close(),
        light,
      );
    }
    canvas.drawOval(glow, Paint()..shader = fade.createShader(glow));
    final List<Color> papers = [
      colors.trainRed,
      colors.trainYellow,
      colors.trainBlue,
      colors.trainGreen,
      colors.trainPink,
      colors.trainOrange,
    ];
    for (int i = 0; i < _confetti; i++) {
      canvas
        ..save()
        ..translate(noise(i) * size.width, noise(i + 50) * 100)
        ..rotate(noise(i + 100) * math.pi)
        ..box(-3, -1.5, 6, 3, papers[i % papers.length].withValues(alpha: 0.85), 0.8)
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PodiumStagePainter old) => old.colors != colors;
}
