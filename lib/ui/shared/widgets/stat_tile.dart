import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A number with its label on a panel; [text] instead of [value] for a formatted value, and an optional
/// [footer] under it.
class StatTile extends StatelessWidget {
  const StatTile({required this.label, this.value = 0, this.text, this.highlight = false, this.footer, super.key});

  final String label;
  final int value;
  final String? text;
  final bool highlight;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(14)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
          ),
          Text(
            text ?? '$value',
            style: context.textTheme.titleLarge?.copyWith(
              color: highlight ? context.colors.accent : context.colors.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          ?footer,
        ],
      ),
    );
  }
}
