import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/engines/exercise_generator.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/language_pack.dart';

void main() {
  late LanguagePack dePack;
  late LanguagePack enPack;

  setUpAll(() {
    dePack = LanguagePack.fromJsonString(
      File('assets/language_packs/de.json').readAsStringSync(),
    );
    enPack = LanguagePack.fromJsonString(
      File('assets/language_packs/en.json').readAsStringSync(),
    );
  });

  const deSample =
      'Am Morgen geht Lena zum Bäcker. Sie kauft ein frisches Brot und eine Brezel.\n\n'
      'Auf dem Weg sieht sie einen kleinen Hund vor dem Laden. Der Hund wartet ruhig.\n\n'
      'Zu Hause liest sie die Zeitung am Tisch.';

  const enSample =
      'Every morning, Mia walks to a small park near her home. She sits on an old bench under the tree.\n\n'
      'Birds sing in the branches above her head. A dog runs across the grass after a ball.';

  group('ExerciseGenerator', () {
    test('generates German articles with multiple choice preserving capitalization', () {
      final payload = ExerciseGenerator.generate(
        text: deSample,
        pack: dePack,
        config: const ExerciseConfig(
          type: ExerciseType.articles,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(42),
      );

      expect(payload, isA<ClozeExercise>());
      final cloze = payload as ClozeExercise;
      expect(cloze.blanks, isNotEmpty);

      final capitalizedBlank = cloze.blanks.firstWhere((b) => b.expected == 'Der');
      expect(capitalizedBlank.choices.length, 4);
      expect(capitalizedBlank.choices, contains('Der'));
      expect(
        capitalizedBlank.choices.every((c) => c[0] == c[0].toUpperCase()),
        isTrue,
      );
    });

    test('generates English prepositions without legacy typo exceptą', () {
      expect(enPack.wordlistFor('prepositions'), isNot(contains('exceptą')));
      expect(enPack.wordlistFor('prepositions'), contains('except'));

      final payload = ExerciseGenerator.generate(
        text: enSample,
        pack: enPack,
        config: const ExerciseConfig(
          type: ExerciseType.prepositions,
          inputMode: ClozeInputMode.wordBank,
          density: GapDensity.full,
        ),
        random: Random(1),
      ) as ClozeExercise;

      expect(payload.blanks.map((b) => b.expected.toLowerCase()),
          containsAll(['to', 'near', 'on', 'under', 'in', 'across']));
      expect(payload.wordBank.length, payload.blanks.length);
    });

    test('respects GapDensity light vs full for missingWords', () {
      final longText = List.generate(
        6,
        (i) => 'Sentence number $i contains wonderful vocabulary learning opportunities and thoughtful reading practice.',
      ).join(' ');

      final lightCount = ExerciseGenerator.previewItemCount(
        text: longText,
        pack: enPack,
        type: ExerciseType.missingWords,
        density: GapDensity.light,
      );
      final fullCount = ExerciseGenerator.previewItemCount(
        text: longText,
        pack: enPack,
        type: ExerciseType.missingWords,
        density: GapDensity.full,
      );

      expect(lightCount, lessThanOrEqualTo(8));
      expect(fullCount, greaterThanOrEqualTo(lightCount));
    });

    test('paragraphOrder shuffles >=2 paragraphs and guards single-paragraph text', () {
      final singleCount = ExerciseGenerator.previewItemCount(
        text: 'Just one single paragraph without breaks.',
        pack: enPack,
        type: ExerciseType.paragraphOrder,
        density: GapDensity.standard,
      );
      expect(singleCount, 0);

      expect(
        () => ExerciseGenerator.generate(
          text: 'Single paragraph.',
          pack: enPack,
          config: const ExerciseConfig(type: ExerciseType.paragraphOrder),
        ),
        throwsA(isA<ExerciseGenerationException>()),
      );

      final para = ExerciseGenerator.generate(
        text: deSample,
        pack: dePack,
        config: const ExerciseConfig(type: ExerciseType.paragraphOrder),
        random: Random(7),
      ) as ParagraphOrderExercise;

      expect(para.originalParagraphs.length, 3);
      expect(para.shuffledOrder.toSet(), {0, 1, 2});
      expect(para.shuffledOrder, isNot(equals([0, 1, 2])));
    });

    test('wordOrder creates sentence-by-sentence challenges', () {
      final words = ExerciseGenerator.generate(
        text: enSample,
        pack: enPack,
        config: const ExerciseConfig(type: ExerciseType.wordOrder),
        random: Random(3),
      ) as WordOrderExercise;

      expect(words.sentences.length, 4);
      for (final s in words.sentences) {
        expect(s.shuffledWords.length, s.expectedWords.length);
        expect(s.shuffledWords, isNot(equals(s.expectedWords)));
      }
    });

    test('checkAnswer supports case-insensitive and case-sensitive modes', () {
      expect(ExerciseGenerator.checkAnswer(' der ', 'Der'), isTrue);
      expect(
        ExerciseGenerator.checkAnswer('der', 'Der', caseSensitive: true),
        isFalse,
      );
      expect(
        ExerciseGenerator.checkAnswer('Der', 'Der', caseSensitive: true),
        isTrue,
      );
    });
  });
}
