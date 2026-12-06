import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home/home_cubit.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/home/widgets/missions_button.dart';
import '/ui/home/widgets/missions_dialog.dart';
import '/ui/home/widgets/shield_ad_link.dart';
import '/ui/home/widgets/stash_row.dart';
import '/ui/home/widgets/streak_badge.dart';

/// Under the Play button: the streak of days, today's missions, the stash, and "Start with a shield" for a rewarded
/// ad.
class DailyRow extends StatelessWidget {
  const DailyRow({super.key});

  Future<void> _shieldAd(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    final NavigatorState nav = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (!cubit.adReady) {
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.adUnavailable)));
      return;
    }
    final bonus = await cubit.watchForShield();
    if (bonus == null) {
      return;
    }
    await nav.pushNamed(AppRoutes.ride, arguments: bonus);
    await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (a, b) =>
          a.missions != b.missions || a.stash != b.stash || a.streak != b.streak || a.shieldAds != b.shieldAds,
      builder: (context, s) => Row(
        children: [
          StreakBadge(day: s.streak),
          const SizedBox(width: 10),
          MissionsButton(
            missions: s.missions,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => BlocProvider.value(value: context.read<HomeCubit>(), child: const MissionsDialog()),
            ),
          ),
          const SizedBox(width: 10),
          StashRow(stash: s.stash),
          const SizedBox(width: 10),
          if (s.shieldAds > 0)
            Flexible(
              child: ShieldAdLink(left: s.shieldAds, onPressed: () => _shieldAd(context)),
            ),
        ],
      ),
    );
  }
}
