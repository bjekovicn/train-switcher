import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home/home_cubit.dart';
import '/ui/shared/widgets/round_icon_button.dart';

/// Title on the left; achievements, statistics, how to play, suggestions and settings on the right.
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final NavigatorState nav = Navigator.of(context);
    return Row(
      children: [
        Icon(Icons.train_rounded, color: context.colors.accent, size: 28),
        const SizedBox(width: 8),
        Text(context.l10n.appTitle, style: context.textTheme.headlineSmall),
        const Spacer(),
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
        const SizedBox(width: 10),
        RoundIconButton(
          icon: Icons.bar_chart_rounded,
          label: context.l10n.statsTitle,
          onPressed: () => nav.pushNamed(AppRoutes.stats),
        ),
        const SizedBox(width: 10),
        RoundIconButton(
          icon: Icons.info_outline_rounded,
          label: context.l10n.infoTitle,
          onPressed: () => nav.pushNamed(AppRoutes.info),
        ),
        const SizedBox(width: 10),
        RoundIconButton(
          icon: Icons.lightbulb_outline_rounded,
          label: context.l10n.suggestTitle,
          onPressed: () => nav.pushNamed(AppRoutes.suggestions),
        ),
        const SizedBox(width: 10),
        RoundIconButton(
          icon: Icons.settings_rounded,
          label: context.l10n.settingsTitle,
          onPressed: () => nav.pushNamed(AppRoutes.settings),
        ),
      ],
    );
  }
}
