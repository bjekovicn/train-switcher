import 'package:material_ui/material_ui.dart';

import '/core/theme/app_colors.dart';
import '/core/theme/app_palette.dart';
import '/core/theme/app_typography.dart';
import '/core/theme/loco_colors.dart';
import '/core/theme/scene_colors.dart';

/// The game has one dark look (as in the prototype).
abstract final class AppTheme {
  static ThemeData get dark {
    final ThemeData base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    final TextTheme text = AppTypography.build(Typography.englishLike2021.merge(base.textTheme))
        .apply(bodyColor: AppPalette.cream, displayColor: AppPalette.cream);
    return base.copyWith(
      scaffoldBackgroundColor: AppPalette.night,
      colorScheme: const ColorScheme.dark(
        primary: AppPalette.yellow,
        onPrimary: AppPalette.night,
        surface: AppPalette.night,
        onSurface: AppPalette.cream,
        error: AppPalette.red,
      ),
      textTheme: text,
      extensions: const [AppColors.dark, LocoColors.standard, SceneColors.standard],
    );
  }

  /// [base] with the colours of print on a paper ticket.
  static ThemeData ticket(ThemeData base) => base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: AppPalette.ink, displayColor: AppPalette.ink),
    extensions: [AppColors.ticket, LocoColors.standard, SceneColors.standard],
  );
}
