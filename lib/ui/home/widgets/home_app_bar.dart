import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/round_icon_button.dart';

/// Title on the left; how to play, suggestions and settings on the right.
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
