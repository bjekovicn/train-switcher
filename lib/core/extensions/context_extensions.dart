import 'package:material_ui/material_ui.dart';

import '/core/gen/l10n/app_localizations.dart';
import '/core/theme/app_colors.dart';
import '/core/theme/loco_colors.dart';
import '/core/theme/scene_colors.dart';

extension ContextExtensions on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  LocoColors get locoColors => Theme.of(this).extension<LocoColors>()!;

  SceneColors get scenePalette => Theme.of(this).extension<SceneColors>()!;

  TextTheme get textTheme => Theme.of(this).textTheme;

  AppLocalizations get l10n => AppLocalizations.of(this);
}
