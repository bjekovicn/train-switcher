import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/missions/missions_button.dart';
import '/ui/home/widgets/missions/missions_dialog.dart';
import '/ui/home/widgets/reward/streak_badge.dart';
import '/ui/home/widgets/stash/stash_ad_link.dart';
import '/ui/home/widgets/stash/stash_pick_dialog.dart';
import '/ui/shared/widgets/gifts/stash_slots.dart';
import '/ui/shared/extensions/game_texts.dart';

/// Under Junction, on one sign: the streak of days, today's missions and the stash; below it "Free power-up for your
/// stash" (a rewarded ad for the pick).
class DailyBoard extends StatelessWidget {
  const DailyBoard({super.key});

  Future<void> _stashAd(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    cubit.stashPickOpened();
    final GiftKind? kind = await showDialog<GiftKind>(context: context, builder: (_) => const StashPickDialog());
    if (kind == null) {
      cubit.stashPickClosed();
      return;
    }
    if (!cubit.adReady) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.adUnavailable)));
      return;
    }
    if (await cubit.watchForStash(kind)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.endGiftTaken(l10n.bonusName(kind)))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (a, b) =>
          a.missions != b.missions || a.stash != b.stash || a.streak != b.streak || a.stashAds != b.stashAds,
      builder: (context, s) => Column(
        children: [
          CommonPlate(
            radius: 18,
            child: Column(
              children: [
                SizedBox(
                  height: 54,
                  child: Row(
                    children: [
                      Expanded(flex: 4, child: StreakBadge(day: s.streak)),
                      VerticalDivider(width: 2, thickness: 2, color: context.colors.line),
                      Expanded(
                        flex: 6,
                        child: MissionsButton(
                          missions: s.missions,
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (_) =>
                                BlocProvider.value(value: context.read<HomeCubit>(), child: const MissionsDialog()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 2, thickness: 2, color: context.colors.line),
                SizedBox(height: 42, child: StashSlots(stash: s.stash)),
              ],
            ),
          ),
          if (s.stashAds > 0)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: StashAdLink(left: s.stashAds, onPressed: () => _stashAd(context)),
            ),
        ],
      ),
    );
  }
}
