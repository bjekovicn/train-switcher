import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home/home_cubit.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/home/widgets/daily_reward_dialog.dart';
import '/ui/home/widgets/daily_row.dart';
import '/ui/home/widgets/garage_button.dart';
import '/ui/home/widgets/home_app_bar.dart';
import '/ui/home/widgets/leaderboard_panel.dart';
import '/ui/home/widgets/play_button.dart';
import '/ui/shared/widgets/game_stage.dart';

/// Home: app bar, the Play button, today's missions and the leaderboard under it. The daily reward
/// pops up once a day.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  Future<void> _play(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    await Navigator.of(context).pushNamed(AppRoutes.ride);
    await cubit.refresh();
  }

  // "Double the items": the dialog stays open when no ad could play, so "Take it" still works
  Future<void> _double(BuildContext context, BuildContext dialog) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    final NavigatorState nav = Navigator.of(dialog);
    if (!cubit.adReady) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.adUnavailable)));
      return;
    }
    if (await cubit.doubleReward()) {
      nav.pop();
    }
  }

  // "Save my streak": after the ad the dialog shows the next day of the streak to take
  Future<void> _save(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    if (!cubit.adReady) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.adUnavailable)));
      return;
    }
    await cubit.saveStreak();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeCubit, HomeState>(
      // only when a reward appears: a saved streak changes the day while the dialog is open
      listenWhen: (a, b) => b.rewardDue != null && a.rewardDue == null,
      listener: (context, s) {
        final HomeCubit cubit = context.read<HomeCubit>();
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialog) => BlocProvider.value(
            value: cubit,
            child: DailyRewardDialog(
              onTake: () {
                Navigator.of(dialog).pop();
                cubit.claimReward();
              },
              onDouble: s.adsOn ? () => _double(context, dialog) : null,
              onSave: s.adsOn ? () => _save(context) : null,
            ),
          ),
        );
      },
      child: GameStage(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          child: Column(
            children: [
              const HomeAppBar(),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BlocSelector<HomeCubit, HomeState, int>(
                    selector: (s) => s.best,
                    builder: (context, best) => PlayButton(
                      label: context.l10n.play,
                      subtitle: best > 0 ? context.l10n.bestScore(best) : null,
                      onPressed: () => _play(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const GarageButton(),
                ],
              ),
              const SizedBox(height: 10),
              const DailyRow(),
              const SizedBox(height: 10),
              const Expanded(child: LeaderboardPanel()),
            ],
          ),
        ),
      ),
    );
  }
}
