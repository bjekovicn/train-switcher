import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/railway/domain/entities/train_color.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/train_color_values.dart';

/// Confetti in the train colours, falling once (off when animations are reduced).
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400))
    ..forward();
  final math.Random _rnd = math.Random();
  late final List<(double, double, double, int)> _bits = [
    for (int i = 0; i < 36; i++)
      (_rnd.nextDouble(), _rnd.nextDouble() * 0.25, 0.5 + _rnd.nextDouble() * 0.45, i % TrainColor.values.length),
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              for (final (double x, double delay, double length, int color) in _bits)
                if (_c.value > delay)
                  Positioned(
                    left: x * box.maxWidth,
                    top: -12 + (box.maxHeight + 24) * ((_c.value - delay) / length).clamp(0.0, 1.0),
                    child: Transform.rotate(
                      angle: 9 * (_c.value - delay),
                      child: Container(
                        width: 8,
                        height: 12,
                        decoration: BoxDecoration(
                          color: context.colors.train(TrainColor.values[color]),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
