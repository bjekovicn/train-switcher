import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home/home_cubit.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/home/widgets/bonus_line.dart';
import '/ui/home/widgets/missions_button.dart';
import '/ui/home/widgets/missions_dialog.dart';
import '/ui/home/widgets/shield_ad_link.dart';

/// Under the Play button: today's missions and the bonus waiting for the next game (or, with none
/// waiting, "Start with a shield" for a rewarded ad).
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
          a.missions != b.missions || a.bonus != b.bonus || a.stars != b.stars || a.shieldAds != b.shieldAds,
      builder: (context, s) => Row(
        children: [
          MissionsButton(
            missions: s.missions,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => MissionsDialog(missions: s.missions, stars: s.stars, rewardDay: s.rewardDay),
            ),
          ),
          const SizedBox(width: 14),
          if (s.bonus.isNotEmpty) Flexible(child: BonusLine(bonus: s.bonus)),
          if (s.bonus.isEmpty && s.shieldAds > 0)
            Flexible(
              child: ShieldAdLink(left: s.shieldAds, onPressed: () => _shieldAd(context)),
            ),
        ],
      ),
    );
  }
}
