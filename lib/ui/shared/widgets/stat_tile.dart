import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/common/common_flap_roll.dart';

/// A split-flap number with its label on a panel; [text] instead of [value] for a formatted value, and an optional
/// [footer] under it.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    this.value = 0,
    this.text,
    this.highlight = false,
    this.roll = false,
    this.onFlip,
    this.footer,
    super.key,
  });

  final String label;
  final int value;
  final String? text;
  final bool highlight;

  /// Counts up from zero when it appears; [onFlip] at every step.
  final bool roll;
  final VoidCallback? onFlip;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final TextStyle? labelStyle = context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted);
    // room for two lines of label on every tile, so the numbers of tiles side by side stand on one line
    final double labelHeight = 2 * (labelStyle?.fontSize ?? 12) * (labelStyle?.height ?? 1.3);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(14)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: labelHeight),
            child: Center(
              child: Text(label, textAlign: TextAlign.center, style: labelStyle),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: roll
                ? CommonFlapRoll(value: value, style: context.textTheme.titleLarge!, onFlip: onFlip)
                : CommonFlap(
                    text ?? '$value',
                    style: context.textTheme.titleLarge!,
                    color: highlight ? context.colors.accent : context.colors.text,
                  ),
          ),
          ?footer,
        ],
      ),
    );
  }
}
