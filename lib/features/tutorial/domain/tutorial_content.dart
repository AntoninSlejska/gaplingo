import '../../../domain/models/exercise_config.dart';

class TutorialLaunchArgs {
  const TutorialLaunchArgs({
    this.fromOnboarding = false,
    this.targetLanguageCode,
    this.cefrLevel,
    this.exerciseMode,
  });

  final bool fromOnboarding;
  final String? targetLanguageCode;
  final String? cefrLevel;
  final ExerciseMode? exerciseMode;
}

class TutorialWordEntry {
  const TutorialWordEntry({
    required this.word,
    required this.partOfSpeechEn,
    required this.partOfSpeechDe,
    required this.partOfSpeechCs,
    required this.ipa,
    required this.definitionEn,
    required this.definitionDe,
    required this.definitionCs,
    required this.example,
  });

  final String word;
  final String partOfSpeechEn;
  final String partOfSpeechDe;
  final String partOfSpeechCs;
  final String ipa;
  final String definitionEn;
  final String definitionDe;
  final String definitionCs;
  final String example;

  String partOfSpeechForLocale(String localeCode) => switch (localeCode) {
        'de' => partOfSpeechDe,
        'cs' => partOfSpeechCs,
        _ => partOfSpeechEn,
      };

  String definitionForLocale(String localeCode) => switch (localeCode) {
        'de' => definitionDe,
        'cs' => definitionCs,
        _ => definitionEn,
      };
}

class TutorialClozeBlank {
  const TutorialClozeBlank({
    required this.index,
    required this.expected,
    required this.options,
    required this.hint,
  });

  final int index;
  final String expected;
  final List<String> options;
  final String hint;
}

class TutorialClozeSegment {
  const TutorialClozeSegment.text(this.text) : blankIndex = null;
  const TutorialClozeSegment.blank(this.blankIndex) : text = null;

  final String? text;
  final int? blankIndex;
}

class TutorialDemoPack {
  const TutorialDemoPack({
    required this.languageCode,
    required this.clozeSegments,
    required this.clozeBlanks,
    required this.clozeOriginalSentence,
    required this.flashcardEntry,
  });

  final String languageCode;
  final List<TutorialClozeSegment> clozeSegments;
  final List<TutorialClozeBlank> clozeBlanks;
  final String clozeOriginalSentence;
  final TutorialWordEntry flashcardEntry;
}

class TutorialContent {
  const TutorialContent._();

  static TutorialDemoPack forTargetLanguage(String code) {
    final normalized = code.trim().toLowerCase();
    return switch (normalized) {
      'de' => _germanPack,
      'cs' => _czechPack,
      _ => _englishPack,
    };
  }

  static const TutorialDemoPack _germanPack = TutorialDemoPack(
    languageCode: 'de',
    clozeSegments: [
      TutorialClozeSegment.blank(0),
      TutorialClozeSegment.text('kleine Katze schläft'),
      TutorialClozeSegment.blank(1),
      TutorialClozeSegment.text('dem warmen Sofa.'),
    ],
    clozeBlanks: [
      TutorialClozeBlank(
        index: 0,
        expected: 'Die',
        options: ['Der', 'Die', 'Das'],
        hint: 'D...',
      ),
      TutorialClozeBlank(
        index: 1,
        expected: 'auf',
        options: ['auf', 'aus', 'mit'],
        hint: 'a...',
      ),
    ],
    clozeOriginalSentence: 'Die kleine Katze schläft auf dem warmen Sofa.',
    flashcardEntry: TutorialWordEntry(
      word: 'Fuchs',
      partOfSpeechEn: 'Noun',
      partOfSpeechDe: 'Substantiv',
      partOfSpeechCs: 'Podstatné jméno',
      ipa: '/fʊks/',
      definitionEn: 'Small wild mammal with a bushy tail, often a red fox.',
      definitionDe: 'Kleines Raubtier mit buschigem Schwanz, oft ein Rotfuchs.',
      definitionCs: 'Malá divoká šelma s huňatým ocasem, často liška obecná.',
      example: 'Der Fuchs läuft schnell durch den Wald.',
    ),
  );

  static const TutorialDemoPack _czechPack = TutorialDemoPack(
    languageCode: 'cs',
    clozeSegments: [
      TutorialClozeSegment.text('Malá kočka spí'),
      TutorialClozeSegment.blank(0),
      TutorialClozeSegment.text('teplém gauči a'),
      TutorialClozeSegment.blank(1),
      TutorialClozeSegment.text('úplně klidná.'),
    ],
    clozeBlanks: [
      TutorialClozeBlank(
        index: 0,
        expected: 'na',
        options: ['na', 'do', 'bez'],
        hint: 'n...',
      ),
      TutorialClozeBlank(
        index: 1,
        expected: 'je',
        options: ['je', 'jsou', 'jsem'],
        hint: 'j...',
      ),
    ],
    clozeOriginalSentence: 'Malá kočka spí na teplém gauči a je úplně klidná.',
    flashcardEntry: TutorialWordEntry(
      word: 'liška',
      partOfSpeechEn: 'Noun',
      partOfSpeechDe: 'Substantiv',
      partOfSpeechCs: 'Podstatné jméno',
      ipa: '/ˈlɪʃka/',
      definitionEn: 'A small wild mammal with a bushy tail, often a red fox.',
      definitionDe: 'Kleines Raubtier mit buschigem Schwanz, oft ein Rotfuchs.',
      definitionCs: 'Malá divoká šelma s huňatým ocasem, často liška obecná.',
      example: 'Liška tiše běží lesem.',
    ),
  );

  static const TutorialDemoPack _englishPack = TutorialDemoPack(
    languageCode: 'en',
    clozeSegments: [
      TutorialClozeSegment.text('She bought'),
      TutorialClozeSegment.blank(0),
      TutorialClozeSegment.text('umbrella and walked'),
      TutorialClozeSegment.blank(1),
      TutorialClozeSegment.text('the park.'),
    ],
    clozeBlanks: [
      TutorialClozeBlank(
        index: 0,
        expected: 'an',
        options: ['a', 'an', 'the'],
        hint: 'a...',
      ),
      TutorialClozeBlank(
        index: 1,
        expected: 'through',
        options: ['through', 'between', 'under'],
        hint: 'th...',
      ),
    ],
    clozeOriginalSentence: 'She bought an umbrella and walked through the park.',
    flashcardEntry: TutorialWordEntry(
      word: 'fox',
      partOfSpeechEn: 'Noun',
      partOfSpeechDe: 'Substantiv',
      partOfSpeechCs: 'Podstatné jméno',
      ipa: '/fɒks/',
      definitionEn: 'A small wild mammal with a bushy tail, often a red fox.',
      definitionDe: 'Kleines Raubtier mit buschigem Schwanz, oft ein Rotfuchs.',
      definitionCs: 'Malá divoká šelma s huňatým ocasem, často liška obecná.',
      example: 'The fox runs quietly through the forest.',
    ),
  );
}
