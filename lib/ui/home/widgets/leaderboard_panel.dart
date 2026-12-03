import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/leaderboard/domain/leaderboard_period.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home/home_cubit.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/home/widgets/leaderboard_list.dart';
import '/ui/home/widgets/leaderboard_message.dart';
import '/ui/home/widgets/period_tab.dart';

/// The ride leaderboard: points only, this week or all time, with the top speed of each game.
class LeaderboardPanel extends StatelessWidget {
  const LeaderboardPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeCubit cubit = context.read<HomeCubit>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.line, width: 1.5),
      ),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, s) => Column(
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events_rounded, size: 20, color: context.colors.accent),
                const SizedBox(width: 6),
                Text(context.l10n.leaderboard, style: context.textTheme.titleMedium),
                const Spacer(),
                PeriodTab(
                  label: context.l10n.periodWeek,
                  selected: s.period == LeaderboardPeriod.week,
                  onTap: () => cubit.selectPeriod(LeaderboardPeriod.week),
                ),
                const SizedBox(width: 6),
                PeriodTab(
                  label: context.l10n.periodAllTime,
                  selected: s.period == LeaderboardPeriod.allTime,
                  onTap: () => cubit.selectPeriod(LeaderboardPeriod.allTime),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: switch (s.status) {
                LeaderboardStatus.loading => Center(
                  child: SizedBox.square(
                    dimension: 26,
                    child: CircularProgressIndicator(strokeWidth: 3, color: context.colors.accent),
                  ),
                ),
                LeaderboardStatus.notConfigured => LeaderboardMessage(
                  icon: Icons.schedule_rounded,
                  text: context.l10n.lbComingSoon,
                ),
                LeaderboardStatus.notSignedIn => LeaderboardMessage(
                  icon: Icons.person_outline_rounded,
                  text: context.l10n.lbSignInHint,
                  action: context.l10n.lbSignIn,
                  onAction: cubit.signIn,
                ),
                LeaderboardStatus.offline => LeaderboardMessage(
                  icon: Icons.wifi_off_rounded,
                  text: context.l10n.lbOffline,
                  action: context.l10n.retry,
                  onAction: cubit.signIn,
                ),
                LeaderboardStatus.unavailable => LeaderboardMessage(
                  icon: Icons.error_outline_rounded,
                  text: context.l10n.errorServiceUnavailable,
                  action: context.l10n.retry,
                  onAction: cubit.signIn,
                ),
                LeaderboardStatus.ready =>
                  s.shown.isEmpty
                      ? LeaderboardMessage(icon: Icons.flag_rounded, text: context.l10n.lbEmpty)
                      : LeaderboardList(entries: s.shown),
              },
            ),
          ],
        ),
      ),
    );
  }
}
