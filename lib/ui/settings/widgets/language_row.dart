import 'package:material_ui/material_ui.dart';

import '/core/config/supported_language.dart';
import '/core/extensions/context_extensions.dart';

/// Language picker: the phone's language or one of the app's languages, each in its own name.
class LanguageRow extends StatelessWidget {
  const LanguageRow({required this.code, required this.onChanged, super.key});

  final String? code;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final String? current = SupportedLanguage.fromCode(code)?.code;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(Icons.language_rounded, size: 22, color: context.colors.textMuted),
          const SizedBox(width: 12),
          Expanded(child: Text(context.l10n.settingsLanguage, style: context.textTheme.bodyLarge)),
          DropdownButton<String?>(
            value: current,
            dropdownColor: context.colors.panel,
            borderRadius: BorderRadius.circular(12),
            underline: const SizedBox.shrink(),
            iconEnabledColor: context.colors.accent,
            style: context.textTheme.bodyLarge,
            menuMaxHeight: 320,
            onChanged: onChanged,
            items: [
              DropdownMenuItem<String?>(child: Text(context.l10n.languageSystem)),
              for (final SupportedLanguage l in SupportedLanguage.values)
                DropdownMenuItem<String?>(value: l.code, child: Text(l.label)),
            ],
          ),
        ],
      ),
    );
  }
}
