import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// "This week" / "All time" tab above the leaderboard.
class PeriodTab extends StatelessWidget {
  const PeriodTab({required this.label, required this.selected, required this.onTap, super.key});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? context.colors.accent : context.colors.button,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text(
              label,
              style: context.textTheme.labelLarge?.copyWith(
                color: selected ? context.colors.onAccent : context.colors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
