import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_mission.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';

/// One daily mission: its star, what to do, a bar and how far the player is.
class MissionRow extends StatelessWidget {
  const MissionRow({required this.progress, super.key});

  final MissionProgress progress;

  @override
  Widget build(BuildContext context) {
    final DailyMission m = progress.mission;
    final double v = progress.value.clamp(0, m.goal.toDouble());
    final String amount = m == DailyMission.distance ? v.toStringAsFixed(1) : '${v.floor()}';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      // every mission card is as tall as a two-line text, so one-line texts do not make smaller cards
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.star_rounded, size: 24, color: progress.done ? context.colors.accent : context.colors.lifeOff),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.missionText(m),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall,
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: v / m.goal,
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
            width: 72,
            child: Text(
              progress.done
                  ? context.l10n.missionDone
                  : m == DailyMission.combo
                  ? ''
                  : '$amount / ${m.goal}',
              textAlign: TextAlign.end,
              style: context.textTheme.bodySmall?.copyWith(
                color: progress.done ? context.colors.success : context.colors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
