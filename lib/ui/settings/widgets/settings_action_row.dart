import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A settings row that does something once when tapped.
class SettingsActionRow extends StatelessWidget {
  const SettingsActionRow({required this.icon, required this.label, required this.onTap, this.onLongPress, super.key});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 22, color: context.colors.textMuted),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: context.textTheme.bodyLarge)),
            Icon(Icons.chevron_right_rounded, color: context.colors.textMuted),
          ],
        ),
      ),
    );
  }
}
