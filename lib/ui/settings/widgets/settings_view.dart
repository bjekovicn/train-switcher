import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/reminder/domain/reminder_repository.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/settings/widgets/language_row.dart';
import '/ui/settings/widgets/settings_action_row.dart';
import '/ui/settings/widgets/settings_toggle_row.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/shared/state/settings/settings_state.dart';
import '/ui/shared/widgets/app_snack_bar.dart';
import '/ui/shared/widgets/page_frame.dart';
import '/ui/shared/widgets/panel_card.dart';

/// Music, sound effects, vibration, the daily reminder, language, replaying the tutorial, and ad privacy
/// when consent rules require it.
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
                SettingsToggleRow(
                  icon: Icons.vibration_rounded,
                  label: context.l10n.settingsVibration,
                  value: s.vibrationOn,
                  onChanged: cubit.setVibration,
                ),
                Divider(color: context.colors.line, height: 1),
                SettingsToggleRow(
                  icon: Icons.notifications_rounded,
                  label: context.l10n.settingsReminder,
                  value: s.reminderOn,
                  onChanged: (on) => cubit.setReminder(
                    on,
                    ReminderText(
                      title: context.l10n.reminderTitle,
                      body: context.l10n.reminderBody,
                      channel: context.l10n.reminderChannel,
                    ),
                  ),
                ),
                Divider(color: context.colors.line, height: 1),
                LanguageRow(code: s.languageCode, onChanged: cubit.setLanguage),
                Divider(color: context.colors.line, height: 1),
                SettingsActionRow(
                  icon: Icons.replay_rounded,
                  label: context.l10n.settingsReplayTutorial,
                  onTap: () {
                    cubit.replayTutorial();
                    AppSnackBar.show(ScaffoldMessenger.of(context), context, context.l10n.settingsReplayTutorialDone);
                  },
                  // hidden for testers: a long press turns test mode on
                  onLongPress: () => cubit.setTestMode(true),
                ),
                if (s.testMode) ...[
                  Divider(color: context.colors.line, height: 1),
                  SettingsToggleRow(
                    icon: Icons.bug_report_rounded,
                    label: context.l10n.settingsTestMode,
                    value: true,
                    onChanged: cubit.setTestMode,
                  ),
                ],
                if (s.adPrivacy) ...[
                  Divider(color: context.colors.line, height: 1),
                  SettingsActionRow(
                    icon: Icons.privacy_tip_rounded,
                    label: context.l10n.settingsAdPrivacy,
                    onTap: cubit.showAdPrivacy,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
