import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/state/home_tab.dart';
import '/ui/home/widgets/home_banner.dart';
import '/ui/home/widgets/home_page.dart';
import '/ui/home/widgets/leaderboard/leaderboard_panel.dart';
import '/ui/home/widgets/menu/home_nav_bar.dart';
import '/ui/home/widgets/reward/daily_reward_dialog.dart';
import '/ui/home/widgets/scene/home_scene.dart';
import '/ui/home/widgets/scene/home_scene_clip.dart';
import '/ui/shared/widgets/layout/menu_stage.dart';

/// Home, in portrait: the scene behind, the open tab, the navigation bar and the banner under it. The daily reward pops up once
/// a day.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  /// What stands under the line of the scene on the home tab: the gap (20), Play (88), Junction (68), today's board
  /// (112) with the link for a free power-up (60), the two gaps between them (24), and 8 to spare.
  static const double _below = 380;

  /// The line of the scene is never higher than this: the logo and the train need the room.
  static const double _lowest = 204;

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
      child: BlocSelector<HomeCubit, HomeState, HomeTab>(
        selector: (s) => s.tab,
        builder: (context, tab) => PopScope(
          // back from the leaderboard is home, not out of the game
          canPop: tab == HomeTab.home,
          onPopInvokedWithResult: (popped, _) => popped ? null : context.read<HomeCubit>().showTab(HomeTab.home),
          child: MenuStage(
            child: LayoutBuilder(
              builder: (context, box) {
                final bool home = tab == HomeTab.home;
                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        // Home fits the screen without scrolling (Nick, 26.12.): the scene takes what is left over
                        // the buttons, so it is lower when the banner is there (it glides to its new height when the
                        // banner comes). Only on a phone too short even for the lowest scene does the whole screen
                        // above the navigation bar scroll as one. The leaderboard scrolls its own list.
                        builder: (context, area) => TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: home ? (area.maxHeight - _below).clamp(_lowest, 370) : 84),
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOut,
                          builder: (context, rail, _) => ClipRect(
                            clipper: HomeSceneClip(below: box.maxHeight - area.maxHeight),
                            child: SingleChildScrollView(
                              clipBehavior: Clip.none,
                              physics: home ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(),
                              child: ConstrainedBox(
                                constraints: home
                                    ? BoxConstraints(minHeight: area.maxHeight)
                                    : BoxConstraints.tightFor(height: area.maxHeight),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    // the scene also lies behind the navigation bar and the banner
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      top: 0,
                                      bottom: area.maxHeight - box.maxHeight,
                                      child: BlocSelector<HomeCubit, HomeState, Locomotive>(
                                        selector: (s) => s.loco,
                                        builder: (context, loco) => HomeScene(loco: loco, rail: rail),
                                      ),
                                    ),
                                    if (home)
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                                        child: HomePage(rail: rail - 12),
                                      )
                                    else
                                      Positioned.fill(
                                        child: Padding(
                                          padding: EdgeInsets.fromLTRB(16, rail + 16, 16, 0),
                                          child: const LeaderboardPanel(),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const HomeNavBar(),
                          // 12 above the banner; what is left when the scene is at its lowest
                          HomeBanner(maxHeight: box.maxHeight - HomeNavBar.height - 22 - 12 - _below - _lowest),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
