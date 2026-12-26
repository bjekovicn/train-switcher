import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_ticket.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/missions/mission_row.dart';
import '/ui/home/widgets/reward/week_strip.dart';

/// Today's missions (easy, medium, hard), the stars so far and the week of the daily reward. One mission a day can
/// be swapped with a rewarded ad.
class MissionsDialog extends StatelessWidget {
  const MissionsDialog({super.key});

  Future<void> _swap(BuildContext context, int index) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    if (!cubit.adReady) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.adUnavailable)));
      return;
    }
    await cubit.swapMission(index);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: CommonTicket(
          padding: EdgeInsets.zero,
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, s) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(context.l10n.missionsTitle, style: context.textTheme.headlineSmall)),
                      Icon(Icons.star_rounded, color: context.colors.accent),
                      const SizedBox(width: 4),
                      Text('${s.stars}', style: context.textTheme.titleMedium?.copyWith(color: context.colors.accent)),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: context.l10n.back,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: context.colors.text),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (int i = 0; i < s.missions.length; i++)
                    MissionRow(
                      progress: s.missions[i],
                      onSwap: s.adsOn && s.canSwap && !s.missions[i].done ? () => _swap(context, i) : null,
                    ),
                  Text(
                    s.allDone ? context.l10n.missionsAllDone : context.l10n.missionsNote,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
                  ),
                  if (s.rewardDay > 0) ...[const SizedBox(height: 12), WeekStrip(day: s.rewardDay, taken: true)],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
