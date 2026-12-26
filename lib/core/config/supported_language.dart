import 'dart:ui';

/// Languages of the app. Each one has an `app_<code>.arb` file; the label is the language's own name. A code with a
/// script (`zh_Hant`) is the same language in other characters.
enum SupportedLanguage {
  en('en', 'English'),
  sr('sr', 'Srpski'),
  es('es', 'Español'),
  pt('pt', 'Português'),
  fr('fr', 'Français'),
  de('de', 'Deutsch'),
  it('it', 'Italiano'),
  ru('ru', 'Русский'),
  tr('tr', 'Türkçe'),
  zh('zh', '简体中文'),
  zhHant('zh_Hant', '繁體中文'),
  ja('ja', '日本語'),
  ko('ko', '한국어'),
  hi('hi', 'हिन्दी'),
  nl('nl', 'Nederlands'),
  sv('sv', 'Svenska'),
  da('da', 'Dansk'),
  nb('nb', 'Norsk'),
  fi('fi', 'Suomi'),
  pl('pl', 'Polski'),
  cs('cs', 'Čeština'),
  he('he', 'עברית'),
  ar('ar', 'العربية');

  const SupportedLanguage(this.code, this.label);

  final String code;
  final String label;

  Locale get locale {
    final List<String> parts = code.split('_');
    return Locale.fromSubtags(languageCode: parts.first, scriptCode: parts.length > 1 ? parts.last : null);
  }

  static SupportedLanguage? fromCode(String? code) {
    for (final SupportedLanguage l in values) {
      if (l.code == code) {
        return l;
      }
    }
    return null;
  }
}
