import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/ads/ad_banner.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/daily_row.dart';
import '/ui/home/widgets/leaderboard/leaderboard_panel.dart';
import '/ui/home/widgets/menu/home_app_bar.dart';
import '/ui/home/widgets/menu/home_logo.dart';
import '/ui/home/widgets/menu/junction_button.dart';
import '/ui/home/widgets/menu/play_button.dart';
import '/ui/home/widgets/reward/daily_reward_dialog.dart';
import '/ui/home/widgets/scene/home_scene.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/widgets/layout/menu_stage.dart';

/// Home, in portrait: the buttons, the title, the Play button, today's missions and the leaderboard under it. The daily
/// reward pops up once a day.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  Future<void> _play(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    await context.nav.go(const RideRoute());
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
      child: MenuStage(
        child: LayoutBuilder(
          builder: (context, box) {
            // on a short phone the logo and the scene leave more room for the list
            final bool short = box.maxHeight < 760;
            final double logo = short ? 88 : 112;
            final double rail = short ? 216 : 252;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: BlocSelector<HomeCubit, HomeState, Locomotive>(
                    selector: (s) => s.loco,
                    builder: (context, loco) => HomeScene(loco: loco, rail: rail),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    children: [
                      const HomeAppBar(),
                      const SizedBox(height: 8),
                      HomeLogo(height: logo),
                      SizedBox(height: rail + 16 - 12 - 46 - 8 - logo),
                      BlocSelector<HomeCubit, HomeState, int>(
                        selector: (s) => s.best,
                        builder: (context, best) =>
                            PlayButton(label: context.l10n.play, best: best, onPressed: () => _play(context)),
                      ),
                      const SizedBox(height: 10),
                      const JunctionButton(),
                      const SizedBox(height: 12),
                      const DailyRow(),
                      const SizedBox(height: 14),
                      const Expanded(child: LeaderboardPanel()),
                      BlocSelector<HomeCubit, HomeState, String?>(
                        selector: (s) => s.banner,
                        builder: (context, unit) => unit == null
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: AdBanner(
                                  key: ValueKey(unit),
                                  unitId: unit,
                                  onPaid: context.read<HomeCubit>().bannerPaid,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
