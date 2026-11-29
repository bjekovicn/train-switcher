import 'package:material_ui/material_ui.dart';

import '/ui/settings/widgets/settings_view.dart';

/// Uses the app-wide SettingsCubit from main.dart.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsView();
}
