import 'package:material_ui/material_ui.dart';

import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// One block of the podium in the colour of its medal: the top seen a little from above, with a rail for the
/// locomotive, and the front under it.
class PodiumBlockPainter extends CustomPainter {
  const PodiumBlockPainter({required this.medal, required this.colors});

  /// Light to dark.
  final List<Color> medal;
  final AppColors colors;

  /// Height of the top face.
  static const double top = 13;

  /// How far under the edge of the block the rail is.
  static const double rail = 6;
  static const double _slant = 7;
  static const double _line = 2;

  @override
  void paint(Canvas canvas, Size size) {
    const double e = _line / 2;
    final double w = size.width - e;
    final Path face = polygon([(e + _slant, e), (w - _slant, e), (w, top), (e, top)]);
    final Path front = Path()
      ..addRRect(
        RRect.fromLTRBAndCorners(
          e,
          top,
          w,
          size.height - e,
          bottomLeft: const Radius.circular(5),
          bottomRight: const Radius.circular(5),
        ),
      );
    canvas
      ..drawPath(front, Paint()..shader = verticalShade(top, size.height, medal))
      ..drawPath(face, Paint()..color = Color.lerp(medal.first, colors.light, 0.45)!)
      ..line(e + 9, rail + 1.4, w - 9, rail + 1.4, colors.ink.withValues(alpha: 0.25), 2)
      ..line(e + 9, rail, w - 9, rail, colors.ink, 1.6)
      // a shine across the front
      ..save()
      ..clipPath(front)
      ..fillPath(
        polygon([(w * 0.08, size.height), (w * 0.34, size.height), (w * 0.72, top), (w * 0.46, top)]),
        colors.light.withValues(alpha: 0.2),
      )
      ..restore()
      ..drawPath(front, pen(colors.ink, _line))
      ..drawPath(face, pen(colors.ink, _line));
  }

  @override
  bool shouldRepaint(PodiumBlockPainter old) => old.medal != medal || old.colors != colors;
}
