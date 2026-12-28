import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/features/tutorial/domain/tutorial_content.dart';

void main() {
  group('TutorialContent', () {
    for (final lang in ['en', 'fr', 'de', 'cs']) {
      test('provides valid cloze and flashcard demo pack for $lang', () {
        final pack = TutorialContent.forTargetLanguage(lang);

        expect(pack.languageCode, lang);
        expect(pack.clozeBlanks.length, 2);
        expect(pack.clozeOriginalSentence, isNotEmpty);

        final blankSegmentIndices = pack.clozeSegments
            .where((s) => s.blankIndex != null)
            .map((s) => s.blankIndex!)
            .toList();
        expect(blankSegmentIndices, [0, 1]);

        for (final blank in pack.clozeBlanks) {
          expect(blank.expected, isNotEmpty);
          expect(blank.options.toSet().length, greaterThanOrEqualTo(3));
          expect(blank.options, contains(blank.expected));
          expect(blank.hint, isNotEmpty);
          expect(pack.clozeOriginalSentence, contains(blank.expected));
        }

        final entry = pack.flashcardEntry;
        expect(entry.word, isNotEmpty);
        expect(entry.partOfSpeechEn, isNotEmpty);
        expect(entry.partOfSpeechFr, isNotEmpty);
        expect(entry.partOfSpeechDe, isNotEmpty);
        expect(entry.partOfSpeechCs, isNotEmpty);
        expect(entry.ipa, isNotEmpty);
        expect(entry.definitionEn, isNotEmpty);
        expect(entry.definitionFr, isNotEmpty);
        expect(entry.definitionDe, isNotEmpty);
        expect(entry.definitionCs, isNotEmpty);
        expect(entry.example, isNotEmpty);
        expect(entry.partOfSpeechForLocale('en'), entry.partOfSpeechEn);
        expect(entry.partOfSpeechForLocale('fr'), entry.partOfSpeechFr);
        expect(entry.partOfSpeechForLocale('de'), entry.partOfSpeechDe);
        expect(entry.partOfSpeechForLocale('cs'), entry.partOfSpeechCs);
        expect(entry.definitionForLocale('en'), entry.definitionEn);
        expect(entry.definitionForLocale('fr'), entry.definitionFr);
        expect(entry.definitionForLocale('de'), entry.definitionDe);
        expect(entry.definitionForLocale('cs'), entry.definitionCs);
      });
    }

    test('falls back to English pack for unknown language codes', () {
      expect(TutorialContent.forTargetLanguage('es').languageCode, 'en');
      expect(TutorialContent.forTargetLanguage('').languageCode, 'en');
    });
  });
}
