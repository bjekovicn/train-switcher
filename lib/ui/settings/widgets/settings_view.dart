import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/settings/widgets/language_row.dart';
import '/ui/settings/widgets/settings_toggle_row.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/shared/state/settings/settings_state.dart';
import '/ui/shared/widgets/page_frame.dart';
import '/ui/shared/widgets/panel_card.dart';

/// Music, sound effects and language.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsCubit cubit = context.read<SettingsCubit>();
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, s) => PageFrame(
        title: context.l10n.settingsTitle,
        children: [
          PanelCard(
            child: Column(
              children: [
                SettingsToggleRow(
                  icon: Icons.music_note_rounded,
                  label: context.l10n.settingsMusic,
                  value: s.musicOn,
                  onChanged: cubit.setMusic,
                ),
                Divider(color: context.colors.line, height: 1),
                SettingsToggleRow(
                  icon: Icons.volume_up_rounded,
                  label: context.l10n.settingsEffects,
                  value: s.effectsOn,
                  onChanged: cubit.setEffects,
                ),
                Divider(color: context.colors.line, height: 1),
                LanguageRow(code: s.languageCode, onChanged: cubit.setLanguage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
