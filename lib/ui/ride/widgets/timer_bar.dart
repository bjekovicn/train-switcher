import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// How much time a gift (rocket, shield, slow motion, magnet) has left, under the score.
class TimerBar extends StatelessWidget {
  const TimerBar({required this.left, required this.label, required this.color, super.key});

  /// 0..1.
  final double left;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Center(
      child: Semantics(
        label: label,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            width: 120,
            height: 6,
            child: LinearProgressIndicator(
              value: left,
              backgroundColor: context.colors.text.withValues(alpha: 0.15),
              color: color,
            ),
          ),
        ),
      ),
    ),
  );
}
