import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// One gift on the how-to-play screen: its icon and what it does.
class GiftLine extends StatelessWidget {
  const GiftLine({required this.icon, required this.color, required this.text, super.key});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: context.textTheme.bodyMedium?.copyWith(color: context.colors.text)),
          ),
        ],
      ),
    );
  }
}
