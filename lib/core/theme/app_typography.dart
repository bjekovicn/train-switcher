import 'package:material_ui/material_ui.dart';

/// Text scale by Material role. The game uses Fredoka (bundled, so the game works offline).
abstract final class AppTypography {
  static const String family = 'Fredoka';

  static TextStyle _w(TextStyle? s, double size, double weight, {double spacing = 0}) =>
      (s ?? const TextStyle()).copyWith(
        fontFamily: family,
        fontSize: size,
        fontVariations: [FontVariation.weight(weight)],
        fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
        letterSpacing: spacing,
        height: 1.15,
      );

  /// [s] with tight letter spacing, for small text in narrow tiles (the daily reward).
  static TextStyle? tight(TextStyle? s) => s?.letterSpacing == 0 ? s : s?.copyWith(letterSpacing: 0.4);

  /// [t] for Arabic: its letters are joined, and spacing would tear them apart.
  static TextTheme joined(TextTheme t) => t.copyWith(labelSmall: t.labelSmall?.copyWith(letterSpacing: 0));

  static TextTheme build(TextTheme base) => base.copyWith(
    displayMedium: _w(base.displayMedium, 46, 700),
    displaySmall: _w(base.displaySmall, 40, 700),
    headlineMedium: _w(base.headlineMedium, 30, 700),
    headlineSmall: _w(base.headlineSmall, 28, 700),
    titleLarge: _w(base.titleLarge, 22, 700),
    titleMedium: _w(base.titleMedium, 19, 600),
    titleSmall: _w(base.titleSmall, 15, 600),
    bodyLarge: _w(base.bodyLarge, 16, 500),
    bodyMedium: _w(base.bodyMedium, 14, 400),
    bodySmall: _w(base.bodySmall, 13, 400),
    labelLarge: _w(base.labelLarge, 20, 600),
    labelMedium: _w(base.labelMedium, 16, 600),
    labelSmall: _w(base.labelSmall, 11, 500, spacing: 1.3),
  );
}
