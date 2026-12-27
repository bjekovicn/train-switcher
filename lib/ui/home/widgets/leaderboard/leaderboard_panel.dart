import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_panel.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/leaderboard/leaderboard_list.dart';
import '/ui/home/widgets/leaderboard/leaderboard_message.dart';
import '/ui/home/widgets/leaderboard/leaderboard_public_note.dart';
import '/ui/home/widgets/leaderboard/leaderboard_pull.dart';
import '/ui/home/widgets/leaderboard/track_loader.dart';

/// The ride leaderboard: points only, all time, with the top speed of each game. Top 20 and the player's
/// own place.
class LeaderboardPanel extends StatelessWidget {
  const LeaderboardPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeCubit cubit = context.read<HomeCubit>();
    return CommonPanel(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, s) {
          final bool filled = s.status == LeaderboardStatus.ready && (s.top?.entries.isNotEmpty ?? false);
          return Column(
            children: [
              Row(
                children: [
                  Icon(Icons.emoji_events_rounded, size: 20, color: context.colors.accent),
                  const SizedBox(width: 6),
                  Text(context.l10n.leaderboard, style: context.textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    context.l10n.periodAllTime,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                // the list pulls by itself; a message pulls as a whole
                child: LeaderboardPull(
                  scrolls: filled,
                  onRefresh: cubit.reloadLeaderboard,
                  child: Column(
                    children: [
                      Expanded(
                        child: switch (s.status) {
                          LeaderboardStatus.ready when filled => LeaderboardList(top: s.top!),
                          LeaderboardStatus.loading => const Center(
                            child: FittedBox(fit: BoxFit.scaleDown, child: TrackLoader()),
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
                          LeaderboardStatus.ready => LeaderboardMessage(
                            icon: Icons.flag_rounded,
                            text: context.l10n.lbEmpty,
                          ),
                        },
                      ),
                      if (s.status == LeaderboardStatus.ready) const LeaderboardPublicNote(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
