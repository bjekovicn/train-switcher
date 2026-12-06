import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home/home_cubit.dart';
import '/ui/home/widgets/garage_button.dart';
import '/ui/shared/widgets/round_icon_button.dart';

/// One row of buttons across the top: garage, achievements, statistics, how to play, suggestions and settings.
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final NavigatorState nav = Navigator.of(context);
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
          onPressed: () => nav.pushNamed(AppRoutes.stats),
        ),
        RoundIconButton(
          icon: Icons.info_outline_rounded,
          label: context.l10n.infoTitle,
          onPressed: () => nav.pushNamed(AppRoutes.info),
        ),
        RoundIconButton(
          icon: Icons.lightbulb_outline_rounded,
          label: context.l10n.suggestTitle,
          onPressed: () => nav.pushNamed(AppRoutes.suggestions),
        ),
        RoundIconButton(
          icon: Icons.settings_rounded,
          label: context.l10n.settingsTitle,
          onPressed: () => nav.pushNamed(AppRoutes.settings),
        ),
      ],
    );
  }
}
