import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/ride/widgets/missions/mission_bar.dart';
import '/ui/shared/extensions/game_texts.dart';

/// Today's missions in the ride: under each other (pause) or side by side ([row], end screens). With [before], the
/// bars show what this game added; [bonus] is the stash item for finishing all three.
class MissionBars extends StatelessWidget {
  const MissionBars({required this.missions, this.before = const [], this.bonus, this.row = false, super.key});

  final List<MissionProgressEntity> missions;
  final List<MissionProgressEntity> before;
  final GiftKind? bonus;
  final bool row;

  MissionProgressEntity? _before(int i) =>
      i < before.length && before[i].mission == missions[i].mission ? before[i] : null;

  @override
  Widget build(BuildContext context) {
    final GiftKind? b = bonus;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (row)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < missions.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: MissionBar(progress: missions[i], before: _before(i), compact: true),
                ),
              ],
            ],
          )
        else
          for (int i = 0; i < missions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: MissionBar(progress: missions[i], before: _before(i)),
            ),
        if (b != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context.l10n.missionsBonus(context.l10n.bonusName(b)),
              textAlign: TextAlign.center,
              style: context.textTheme.titleSmall?.copyWith(color: context.colors.accent),
            ),
          ),
      ],
    );
  }
}
