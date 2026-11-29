import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

class StatTile extends StatelessWidget {
  const StatTile({required this.label, required this.value, this.highlight = false, super.key});

  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Text(label, style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted)),
          Text(
            '$value',
            style: context.textTheme.titleLarge?.copyWith(
              color: highlight ? context.colors.accent : context.colors.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
