import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// A little looping scene: the line splits and a train takes the upper track.
class MenuArt extends StatefulWidget {
  const MenuArt({super.key});

  @override
  State<MenuArt> createState() => _MenuArtState();
}

class _MenuArtState extends State<MenuArt> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 7400));

  @override
  void initState() {
    super.initState();
    _c.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c
        ..stop()
        ..value = 0.45;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(width: 360, height: 90, child: CustomPaint(painter: _ArtPainter(_c, context.colors))),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.t, this.colors) : super(repaint: t);

  final Animation<double> t;
  final AppColors colors;

  double _y(double x, int arm) {
    final double s = x - 110;
    double k = 0;
    if (s > 0 && s < 150) {
      double sm(double v) => v * v * (3 - 2 * v);
      k = s < 45 ? sm(s / 45) : (s > 105 ? sm((150 - s) / 45) : 1);
    }
    return 45 + (arm == 0 ? -1 : 1) * 24 * k;
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final int arm in [1, 0]) {
      final List<Offset> pts = [for (double x = 0; x <= size.width; x += 4) Offset(x, _y(x, arm))];
      PaintKit.rails(canvas, pts, arm == 0 ? colors.rail : colors.railOff, 4.5, 2.4);
    }
    final List<Color> cars = [colors.loco, colors.trainRed, colors.trainBlue, colors.trainYellow];
    final double head = t.value * 520 - 100;
    for (int i = 0; i < cars.length; i++) {
      final double x = head - i * 22;
      final double ang = math.atan2(_y(x + 2, 0) - _y(x - 2, 0), 4);
      canvas
        ..save()
        ..translate(x, _y(x, 0))
        ..rotate(ang)
        ..drawRRect(PaintKit.rr(-9, -7, 18, 14, 4), PaintKit.fill(cars[i]))
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) => false;
}
