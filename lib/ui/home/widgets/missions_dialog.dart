import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_mission.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/widgets/mission_row.dart';
import '/ui/home/widgets/week_strip.dart';

/// Today's missions, the stars so far and the week of the daily reward.
class MissionsDialog extends StatelessWidget {
  const MissionsDialog({required this.missions, required this.stars, required this.rewardDay, super.key});

  final List<MissionProgress> missions;
  final int stars;
  final int rewardDay;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.colors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(child: Text(context.l10n.missionsTitle, style: context.textTheme.headlineSmall)),
                  Icon(Icons.star_rounded, color: context.colors.accent),
                  const SizedBox(width: 4),
                  Text('$stars', style: context.textTheme.titleMedium?.copyWith(color: context.colors.accent)),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: context.l10n.back,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: context.colors.text),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final MissionProgress m in missions) MissionRow(progress: m),
              Text(
                context.l10n.missionsNote,
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
              ),
              if (rewardDay > 0) ...[const SizedBox(height: 12), WeekStrip(day: rewardDay, taken: true)],
            ],
          ),
        ),
      ),
    );
  }
}
