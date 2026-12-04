import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_mission.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/game_texts.dart';

/// On the end screen: the daily missions this game completed, each with its star.
class MissionsDone extends StatelessWidget {
  const MissionsDone({required this.missions, super.key});

  final List<DailyMission> missions;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final DailyMission m in missions)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
            decoration: BoxDecoration(
              color: context.colors.button,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: context.colors.overlay, blurRadius: 12)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, color: context.colors.accent),
                const SizedBox(width: 8),
                Text(context.l10n.missionDoneLine(context.l10n.missionText(m)), style: context.textTheme.titleSmall),
              ],
            ),
          ),
      ],
    );
  }
}
