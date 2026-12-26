import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/mission_stars.dart';

/// One daily mission: its stars (1 easy, 2 medium, 3 hard), difficulty and how far the player is, what to do, a bar,
/// and "Swap" (a rewarded ad, once a day) while it is not done.
class MissionRow extends StatelessWidget {
  const MissionRow({required this.progress, this.onSwap, super.key});

  final MissionProgressEntity progress;

  /// Null hides "Swap" (done, no ads, or today's swap used).
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    final Color tierColor = switch (progress.pick.tier) {
      0 => context.colors.success,
      1 => context.colors.accent,
      _ => context.colors.danger,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(12)),
      // stars, difficulty and amount on top, the mission under them, then the bar and "Swap"
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MissionStars(count: progress.stars, on: progress.done, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.missionTier(progress.pick.tier).toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(color: tierColor),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                context.l10n.missionAmount(progress),
                style: context.textTheme.bodySmall?.copyWith(
                  color: progress.done ? context.colors.success : context.colors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(context.l10n.missionText(progress.pick), style: context.textTheme.titleSmall),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (progress.value / progress.goal).clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: context.colors.text.withValues(alpha: 0.12),
              color: context.colors.success,
            ),
          ),
          if (onSwap != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: onSwap,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.success,
                  textStyle: context.textTheme.titleSmall,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                icon: const Icon(Icons.play_circle_fill_rounded, size: 18),
                label: Text(context.l10n.missionSwap, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
        ],
      ),
    );
  }
}
