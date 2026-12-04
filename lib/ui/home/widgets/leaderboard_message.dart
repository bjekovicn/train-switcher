import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// What the leaderboard shows instead of rows (coming soon, sign in, offline, empty).
class LeaderboardMessage extends StatelessWidget {
  const LeaderboardMessage({
    required this.icon,
    required this.text,
    this.detail,
    this.action,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String text;

  /// The error behind the message, small, so a player can report what Play Games answered.
  final String? detail;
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
          if (detail != null && detail!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                detail!,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(color: context.colors.textMuted),
              ),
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
