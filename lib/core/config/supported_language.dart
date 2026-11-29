/// Languages of the app. Each one has an `app_<code>.arb` file; the label is the language's own name.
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
  zh('zh', '中文'),
  ja('ja', '日本語'),
  ko('ko', '한국어'),
  hi('hi', 'हिन्दी');

  const SupportedLanguage(this.code, this.label);

  final String code;
  final String label;

  static SupportedLanguage? fromCode(String? code) {
    for (final SupportedLanguage l in values) {
      if (l.code == code) {
        return l;
      }
    }
    return null;
  }
}
