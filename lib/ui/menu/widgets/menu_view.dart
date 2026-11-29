import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/menu/state/menu/menu_cubit.dart';
import '/ui/menu/state/menu/menu_state.dart';
import '/ui/menu/widgets/menu_art.dart';
import '/ui/menu/widgets/mode_card.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/shared/state/settings/settings_state.dart';
import '/ui/shared/widgets/game_stage.dart';
import '/ui/shared/widgets/round_icon_button.dart';

/// Main menu: the two ways to play, each with its best score.
class MenuView extends StatelessWidget {
  const MenuView({super.key});

  Future<void> _open(BuildContext context, String route) async {
    final MenuCubit cubit = context.read<MenuCubit>();
    await Navigator.of(context).pushNamed(route);
    cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return GameStage(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          children: [
            Row(
              children: [
                const Spacer(),
                BlocBuilder<SettingsCubit, SettingsState>(
                  builder: (context, s) => RoundIconButton(
                    icon: s.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                    label: s.soundOn ? context.l10n.muteSound : context.l10n.unmuteSound,
                    onPressed: context.read<SettingsCubit>().toggleSound,
                  ),
                ),
              ],
            ),
            Text(context.l10n.appTitle, style: context.textTheme.displayMedium),
            Text(
              context.l10n.menuSubtitle,
              style: context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
            ),
            const Expanded(child: Center(child: MenuArt())),
            BlocBuilder<MenuCubit, MenuState>(
              builder: (context, s) => Row(
                children: [
                  Expanded(
                    child: ModeCard(
                      title: context.l10n.modeEndless,
                      text: context.l10n.modeEndlessHint,
                      best: s.bestEndless,
                      onPlay: () => _open(context, AppRoutes.endless),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ModeCard(
                      title: context.l10n.modeRide,
                      text: context.l10n.modeRideHint,
                      best: s.bestRide,
                      onPlay: () => _open(context, AppRoutes.ride),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
