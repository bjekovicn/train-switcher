import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/widgets/menu/garage_button.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/widgets/buttons/round_icon_button.dart';

/// One row of buttons across the top: garage, achievements, statistics, how to play, suggestions and settings.
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final NavigatorState nav = context.nav;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const GarageButton(),
        RoundIconButton(
          icon: Icons.emoji_events_rounded,
          label: context.l10n.achievementsTitle,
          onPressed: () async {
            final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
            final String soon = context.l10n.achievementsSoon;
            if (!await context.read<HomeCubit>().showAchievements()) {
              messenger.showSnackBar(SnackBar(content: Text(soon)));
            }
          },
        ),
        RoundIconButton(
          icon: Icons.bar_chart_rounded,
          label: context.l10n.statsTitle,
          onPressed: () => nav.go(const StatsRoute()),
        ),
        RoundIconButton(
          icon: Icons.info_outline_rounded,
          label: context.l10n.infoTitle,
          onPressed: () => nav.go(const InfoRoute()),
        ),
        RoundIconButton(
          icon: Icons.lightbulb_outline_rounded,
          label: context.l10n.suggestTitle,
          onPressed: () => nav.go(const SuggestionsRoute()),
        ),
        RoundIconButton(
          icon: Icons.settings_rounded,
          label: context.l10n.settingsTitle,
          onPressed: () => nav.go(const SettingsRoute()),
        ),
      ],
    );
  }
}
