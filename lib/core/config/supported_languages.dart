class SupportedLanguageOption {
  const SupportedLanguageOption({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });

  final String code;
  final String nativeName;
  final String englishName;

  String get labelWithCode => '$nativeName (${code.toUpperCase()})';
}

/// Canonical language ordering sorted by global foreign-learner count:
/// English -> French -> German -> Czech.
class SupportedLanguages {
  const SupportedLanguages._();

  static const List<SupportedLanguageOption> uiLocales = [
    SupportedLanguageOption(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    ),
    SupportedLanguageOption(
      code: 'fr',
      nativeName: 'Français',
      englishName: 'French',
    ),
    SupportedLanguageOption(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    ),
    SupportedLanguageOption(
      code: 'cs',
      nativeName: 'Čeština',
      englishName: 'Czech',
    ),
  ];

  static const List<SupportedLanguageOption> targetLanguages = uiLocales;

  static const Set<String> uiLocaleCodes = {'en', 'fr', 'de', 'cs'};
  static const Set<String> fallbackTargetLanguageCodes = {
    'en',
    'fr',
    'de',
    'cs',
  };
}
