import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

class SettingsToggleRow extends StatelessWidget {
  const SettingsToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 22, color: context.colors.textMuted),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: context.textTheme.bodyLarge)),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: context.colors.onAccent,
              activeTrackColor: context.colors.accent,
              inactiveThumbColor: context.colors.textMuted,
              inactiveTrackColor: context.colors.button,
            ),
          ],
        ),
      ),
    );
  }
}
