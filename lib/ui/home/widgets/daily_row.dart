import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/missions/missions_button.dart';
import '/ui/home/widgets/missions/missions_dialog.dart';
import '/ui/home/widgets/reward/streak_badge.dart';
import '/ui/home/widgets/stash/stash_ad_link.dart';
import '/ui/home/widgets/stash/stash_pick_dialog.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/stash_row.dart';

/// Under the Play button: the streak of days, today's missions, the stash, and "Free power-up for your stash" (a
/// rewarded ad for the pick).
class DailyRow extends StatelessWidget {
  const DailyRow({super.key});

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
      builder: (context, s) => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          StreakBadge(day: s.streak),
          MissionsButton(
            missions: s.missions,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => BlocProvider.value(value: context.read<HomeCubit>(), child: const MissionsDialog()),
            ),
          ),
          StashRow(stash: s.stash),
          if (s.stashAds > 0) StashAdLink(left: s.stashAds, onPressed: () => _stashAd(context)),
        ],
      ),
    );
  }
}
