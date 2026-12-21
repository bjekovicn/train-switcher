import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// What the leaderboard shows instead of rows (coming soon, sign in, offline, empty).
class LeaderboardMessage extends StatelessWidget {
  const LeaderboardMessage({required this.icon, required this.text, this.action, this.onAction, super.key});

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 30, color: context.colors.textMuted),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
          ),
          if (action != null && onAction != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton(
                onPressed: onAction,
                child: Text(action!, style: context.textTheme.labelLarge?.copyWith(color: context.colors.accent)),
              ),
            ),
        ],
      ),
    );
  }
}
