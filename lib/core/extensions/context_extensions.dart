import 'package:material_ui/material_ui.dart';

import '/core/gen/l10n/app_localizations.dart';
import '/core/theme/app_colors.dart';

extension ContextExtensions on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  TextTheme get textTheme => Theme.of(this).textTheme;

  AppLocalizations get l10n => AppLocalizations.of(this);
}
