import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_mission.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/mission_stars.dart';

/// One daily mission: its stars (1 easy, 2 medium, 3 hard), difficulty, what to do, a bar, how far the player is,
/// and "Swap" (a rewarded ad, once a day) while it is not done.
class MissionRow extends StatelessWidget {
  const MissionRow({required this.progress, this.onSwap, super.key});

  final MissionProgress progress;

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
      // every mission card is as tall as a two-line text, so one-line texts do not make smaller cards
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MissionStars(count: progress.stars, on: progress.done, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.missionTier(progress.pick.tier).toUpperCase(),
                  style: context.textTheme.labelSmall?.copyWith(color: tierColor),
                ),
                Text(
                  context.l10n.missionText(progress.pick),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall,
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (progress.value / progress.goal).clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: context.colors.text.withValues(alpha: 0.12),
                    color: context.colors.success,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // the same width on every card, so the bars start and end on the same line
          SizedBox(
            width: 78,
            child: Text(
              context.l10n.missionAmount(progress),
              textAlign: TextAlign.end,
              style: context.textTheme.bodySmall?.copyWith(
                color: progress.done ? context.colors.success : context.colors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 124,
            child: onSwap == null
                ? null
                : TextButton.icon(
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
