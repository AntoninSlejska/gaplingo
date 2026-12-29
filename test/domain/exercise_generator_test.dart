import 'dart:convert';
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

    test('generates conjunctions cloze for German and English with input modes', () {
      const deText =
          'Ich bleibe zu Hause, weil es regnet und kalt ist. Trotzdem lese ich ein Buch, obwohl ich müde bin.';
      const enText =
          'We stayed indoors because it rained, although the forecast was clear. However, we left after lunch.';

      expect(
        ExerciseGenerator.previewItemCount(
          text: deText,
          pack: dePack,
          type: ExerciseType.conjunctions,
          density: GapDensity.full,
        ),
        greaterThanOrEqualTo(4),
      );
      expect(
        ExerciseGenerator.previewItemCount(
          text: enText,
          pack: enPack,
          type: ExerciseType.conjunctions,
          density: GapDensity.full,
        ),
        greaterThanOrEqualTo(4),
      );

      final deMc = ExerciseGenerator.generate(
        text: deText,
        pack: dePack,
        config: const ExerciseConfig(
          type: ExerciseType.conjunctions,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(5),
      ) as ClozeExercise;
      expect(deMc.blanks.map((b) => b.expected.toLowerCase()),
          containsAll(['weil', 'und', 'trotzdem', 'obwohl']));
      expect(deMc.blanks.every((b) => b.choices.length == 4), isTrue);

      final enBank = ExerciseGenerator.generate(
        text: enText,
        pack: enPack,
        config: const ExerciseConfig(
          type: ExerciseType.conjunctions,
          inputMode: ClozeInputMode.wordBank,
          density: GapDensity.full,
        ),
        random: Random(6),
      ) as ClozeExercise;
      expect(enBank.wordBank.length, enBank.blanks.length);
      expect(enBank.blanks.map((b) => b.expected.toLowerCase()),
          containsAll(['because', 'although', 'however', 'after']));

      final enType = ExerciseGenerator.generate(
        text: enText,
        pack: enPack,
        config: const ExerciseConfig(
          type: ExerciseType.conjunctions,
          inputMode: ClozeInputMode.typeIn,
          density: GapDensity.full,
        ),
        random: Random(6),
      ) as ClozeExercise;
      expect(enType.inputMode, ClozeInputMode.typeIn);
      expect(enType.blanks.first.choices, isEmpty);
    });

    test('generates auxiliaries cloze for German and English including curly apostrophes', () {
      const deText =
          'Sie hat gestern ein Buch gelesen und wird morgen weiterlesen. Wir müssen pünktlich sein.';
      const enText =
          "She was reading when they arrived. We don’t know if he can come or isn't ready.";

      final deAux = ExerciseGenerator.generate(
        text: deText,
        pack: dePack,
        config: const ExerciseConfig(
          type: ExerciseType.auxiliaries,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(11),
      ) as ClozeExercise;
      expect(deAux.blanks.map((b) => b.expected.toLowerCase()),
          containsAll(['hat', 'wird', 'müssen', 'sein']));

      final enAux = ExerciseGenerator.generate(
        text: enText,
        pack: enPack,
        config: const ExerciseConfig(
          type: ExerciseType.auxiliaries,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(12),
      ) as ClozeExercise;
      expect(
        enAux.blanks.map((b) => b.expected.toLowerCase().replaceAll('’', "'")),
        containsAll(['was', "don't", 'can', "isn't"]),
      );
    });

    test('prefers confusionGroups for multiple choice distractors', () {
      const deText = 'Der Hund schläft unter dem Tisch.';
      final deArticles = ExerciseGenerator.generate(
        text: deText,
        pack: dePack,
        config: const ExerciseConfig(
          type: ExerciseType.articles,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(2),
      ) as ClozeExercise;

      const definiteArticles = {'der', 'die', 'das', 'den', 'dem', 'des'};
      final derBlank = deArticles.blanks.firstWhere((b) => b.expected == 'Der');
      expect(
        derBlank.choices.every((c) => definiteArticles.contains(c.toLowerCase())),
        isTrue,
      );

      const enText = 'She was tired, so she rested.';
      final enAux = ExerciseGenerator.generate(
        text: enText,
        pack: enPack,
        config: const ExerciseConfig(
          type: ExerciseType.auxiliaries,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(2),
      ) as ClozeExercise;

      const beForms = {'am', 'is', 'are', 'was', 'were'};
      final wasBlank = enAux.blanks.firstWhere((b) => b.expected == 'was');
      expect(
        wasBlank.choices.every((c) => beForms.contains(c.toLowerCase())),
        isTrue,
      );
    });

    test('cTest keeps first sentence intact, splits Unicode words by runes, and round-trips JSON', () {
      const unicodeDe =
          'Am Morgen geht Lena. Sie kauft frisches Brot beim Bäcker in der Straße.';
      final cTestConfig = const ExerciseConfig(
        type: ExerciseType.cTest,
        inputMode: ClozeInputMode.multipleChoice,
        density: GapDensity.full,
      );
      expect(cTestConfig.effectiveInputMode, ClozeInputMode.typeIn);

      final cTest = ExerciseGenerator.generate(
        text: unicodeDe,
        pack: dePack,
        config: cTestConfig,
        random: Random(1),
      ) as ClozeExercise;

      expect(cTest.inputMode, ClozeInputMode.typeIn);
      expect(cTest.blanks, isNotEmpty);

      // First sentence ('Am Morgen geht Lena.') must remain completely unblanked.
      final firstSentenceWordEnd = 4; // tokens for Am, Morgen, geht, Lena
      final firstSentenceTokenLimit = cTest.tokens
          .indexWhere((t) => t.isWord && t.text == 'Sie');
      expect(
        cTest.blanks.every((b) => b.tokenIndex >= firstSentenceTokenLimit),
        isTrue,
      );
      expect(firstSentenceWordEnd, 4);

      // Every blanked word must be pure letters >= 4 runes and split at runes.length ~/ 2.
      for (final b in cTest.blanks) {
        final full = '${b.visiblePrefix}${b.expected}';
        final runes = full.runes.toList();
        expect(runes.length, greaterThanOrEqualTo(4));
        expect(b.visiblePrefix.runes.length, runes.length ~/ 2);
        expect(b.sentenceContext, contains('${b.visiblePrefix}_____'));
      }

      // Verify specific Unicode split behavior & checkBlankAnswer
      final sampleBlank = ClozeBlank(
        index: 0,
        tokenIndex: 0,
        expected: 'ches',
        choices: const [],
        paragraphIndex: 0,
        sentenceContext: 'fris_____',
        visiblePrefix: 'fris',
      );
      expect(ExerciseGenerator.checkBlankAnswer('ches', sampleBlank), isTrue);
      expect(ExerciseGenerator.checkBlankAnswer('frisches', sampleBlank), isTrue);
      expect(
        ExerciseGenerator.checkBlankAnswer('FRISCHES', sampleBlank, caseSensitive: true),
        isFalse,
      );
      expect(
        ExerciseGenerator.checkBlankAnswer('frisches', sampleBlank, caseSensitive: true),
        isTrue,
      );

      // Single-sentence fallback skips first 2 words
      const singleSentence = 'Heute kaufen Kinder frisches Obst beim Markt.';
      final singleCTest = ExerciseGenerator.generate(
        text: singleSentence,
        pack: dePack,
        config: const ExerciseConfig(type: ExerciseType.cTest, density: GapDensity.full),
      ) as ClozeExercise;
      expect(singleCTest.blanks, isNotEmpty);
      expect(
        singleCTest.blanks.every((b) => '${b.visiblePrefix}${b.expected}' != 'Heute'),
        isTrue,
      );
      expect(
        singleCTest.blanks.every((b) => '${b.visiblePrefix}${b.expected}' != 'kaufen'),
        isTrue,
      );

      // Density limits
      final manyWords =
          'First sentence stays intact here. ${List.generate(30, (i) => 'wonderful reading').join(' ')}.';
      expect(
        ExerciseGenerator.previewItemCount(
          text: manyWords,
          pack: enPack,
          type: ExerciseType.cTest,
          density: GapDensity.light,
        ),
        lessThanOrEqualTo(10),
      );
      expect(
        ExerciseGenerator.previewItemCount(
          text: manyWords,
          pack: enPack,
          type: ExerciseType.cTest,
          density: GapDensity.standard,
        ),
        lessThanOrEqualTo(20),
      );

      // JSON round-trip preserves visiblePrefix
      final decoded = ExercisePayload.fromJsonString(cTest.toJsonString()) as ClozeExercise;
      expect(decoded.type, ExerciseType.cTest);
      expect(decoded.blanks.first.visiblePrefix, cTest.blanks.first.visiblePrefix);
      expect(decoded.blanks.first.expected, cTest.blanks.first.expected);
    });

    test('sentenceOrder shuffles 2..8 sentences, caps above 8, and guards single-sentence text', () {
      expect(
        ExerciseGenerator.previewItemCount(
          text: 'Only one sentence here.',
          pack: enPack,
          type: ExerciseType.sentenceOrder,
          density: GapDensity.standard,
        ),
        0,
      );
      expect(
        () => ExerciseGenerator.generate(
          text: 'Only one sentence here.',
          pack: enPack,
          config: const ExerciseConfig(type: ExerciseType.sentenceOrder),
        ),
        throwsA(isA<ExerciseGenerationException>()),
      );

      final manySentences = List.generate(
        10,
        (i) => 'Sentence number ${i + 1} tells part of the story.',
      ).join(' ');

      expect(
        ExerciseGenerator.previewItemCount(
          text: manySentences,
          pack: enPack,
          type: ExerciseType.sentenceOrder,
          density: GapDensity.standard,
        ),
        8,
      );

      final sentOrder = ExerciseGenerator.generate(
        text: manySentences,
        pack: enPack,
        config: const ExerciseConfig(type: ExerciseType.sentenceOrder),
        random: Random(9),
      ) as SentenceOrderExercise;

      expect(sentOrder.originalSentences.length, 8);
      expect(sentOrder.shuffledOrder.toSet(), {0, 1, 2, 3, 4, 5, 6, 7});
      expect(sentOrder.shuffledOrder, isNot(equals([0, 1, 2, 3, 4, 5, 6, 7])));

      final decoded =
          ExercisePayload.fromJsonString(sentOrder.toJsonString()) as SentenceOrderExercise;
      expect(decoded.originalSentences, sentOrder.originalSentences);
      expect(decoded.shuffledOrder, sentOrder.shuffledOrder);
    });

    test('pickRandomEligibleType selects randomly from eligible enabled types and returns null if none', () {
      const oneParagraph =
          'Every morning, Mia walks to a small park near her home. She sits on an old bench under the tree.';

      // paragraphOrder is ineligible on single-paragraph text
      final picked = ExerciseGenerator.pickRandomEligibleType(
        text: oneParagraph,
        pack: enPack,
        enabledTypes: const [
          ExerciseType.paragraphOrder,
          ExerciseType.articles,
          ExerciseType.prepositions,
        ],
        density: GapDensity.standard,
        random: Random(0),
      );
      expect(picked, isIn([ExerciseType.articles, ExerciseType.prepositions]));

      // Returns null when no enabled types can generate items
      final none = ExerciseGenerator.pickRandomEligibleType(
        text: 'One sentence only.',
        pack: enPack,
        enabledTypes: const [
          ExerciseType.paragraphOrder,
          ExerciseType.sentenceOrder,
        ],
        density: GapDensity.standard,
      );
      expect(none, isNull);

      // Produces multiple distinct enabled types across seeds instead of always picking the first
      final seen = <ExerciseType>{};
      for (var seed = 0; seed < 20; seed++) {
        final t = ExerciseGenerator.pickRandomEligibleType(
          text: enSample,
          pack: enPack,
          enabledTypes: const [
            ExerciseType.articles,
            ExerciseType.prepositions,
            ExerciseType.wordOrder,
          ],
          density: GapDensity.standard,
          random: Random(seed),
        );
        if (t != null) seen.add(t);
      }
      expect(seen.length, greaterThan(1));
      expect(
        seen.every(
          {
            ExerciseType.articles,
            ExerciseType.prepositions,
            ExerciseType.wordOrder,
          }.contains,
        ),
        isTrue,
      );
    });

    test('supports Czech language pack without articles and generates supported exercises', () {
      final csPack = LanguagePack.fromJsonString(
        File('assets/language_packs/cs.json').readAsStringSync(),
      );
      expect(csPack.code, 'cs');
      expect(csPack.supportsExercise(ExerciseType.articles), isFalse);
      expect(csPack.supportsExercise(ExerciseType.prepositions), isTrue);
      expect(csPack.supportsExercise(ExerciseType.conjunctions), isTrue);
      expect(csPack.supportsExercise(ExerciseType.auxiliaries), isTrue);

      final filteredFallback =
          csPack.filterSupportedExercises(const [ExerciseType.articles]);
      expect(filteredFallback, isNotEmpty);
      expect(filteredFallback, isNot(contains(ExerciseType.articles)));

      const csSample =
          'Ráno jde Jana v parku ke starému mostu, ze kterého vidí řeku. '
          'Ve městě není zima, protože svítí slunce a lidé se procházejí.\n\n'
          'Ona nemůže zapomenout na knihu, kterou má s sebou v tašce. '
          'Kdyby měla více času, zůstala by tady déle.';

      final preps = ExerciseGenerator.generate(
        text: csSample,
        pack: csPack,
        config: const ExerciseConfig(
          type: ExerciseType.prepositions,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(1),
      ) as ClozeExercise;
      expect(
        preps.blanks.map((b) => b.expected.toLowerCase()),
        containsAll(['v', 'ke', 'ze', 've', 'na', 's']),
      );

      final conjs = ExerciseGenerator.generate(
        text: csSample,
        pack: csPack,
        config: const ExerciseConfig(
          type: ExerciseType.conjunctions,
          inputMode: ClozeInputMode.wordBank,
          density: GapDensity.full,
        ),
        random: Random(2),
      ) as ClozeExercise;
      expect(
        conjs.blanks.map((b) => b.expected.toLowerCase()),
        containsAll(['protože', 'a', 'kdyby']),
      );

      final aux = ExerciseGenerator.generate(
        text: csSample,
        pack: csPack,
        config: const ExerciseConfig(
          type: ExerciseType.auxiliaries,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(3),
      ) as ClozeExercise;
      expect(
        aux.blanks.map((b) => b.expected.toLowerCase()),
        containsAll(['není', 'nemůže', 'má', 'by']),
      );

      final missing = ExerciseGenerator.generate(
        text: csSample,
        pack: csPack,
        config: const ExerciseConfig(
          type: ExerciseType.missingWords,
          density: GapDensity.full,
        ),
        random: Random(4),
      ) as ClozeExercise;
      expect(missing.blanks, isNotEmpty);

      final cTest = ExerciseGenerator.generate(
        text: csSample,
        pack: csPack,
        config: const ExerciseConfig(
          type: ExerciseType.cTest,
          density: GapDensity.full,
        ),
        random: Random(5),
      ) as ClozeExercise;
      expect(cTest.blanks, isNotEmpty);

      final wordOrder = ExerciseGenerator.generate(
        text: csSample,
        pack: csPack,
        config: const ExerciseConfig(
          type: ExerciseType.wordOrder,
        ),
        random: Random(6),
      ) as WordOrderExercise;
      expect(wordOrder.sentences, isNotEmpty);
    });

    test('supports French language pack and generates all 9 exercises for starter corpus', () {
      final frPack = LanguagePack.fromJsonString(
        File('assets/language_packs/fr.json').readAsStringSync(),
      );
      expect(frPack.code, 'fr');
      for (final type in ExerciseType.values) {
        expect(
          frPack.supportsExercise(type),
          isTrue,
          reason: 'Expected French pack to support $type',
        );
      }

      final starters = jsonDecode(
        File('assets/starter_corpus/fr_starter.json').readAsStringSync(),
      ) as List<dynamic>;
      expect(starters.length, 12);

      for (final item in starters) {
        final map = item as Map<String, dynamic>;
        final body = map['body'] as String;
        final title = map['title'] as String;
        for (final type in ExerciseType.values) {
          final count = ExerciseGenerator.previewItemCount(
            text: body,
            pack: frPack,
            type: type,
            density: GapDensity.full,
          );
          expect(
            count,
            greaterThan(0),
            reason: 'Expected $title to support $type',
          );
        }
      }

      final firstBody = (starters.first as Map<String, dynamic>)['body'] as String;
      final articles = ExerciseGenerator.generate(
        text: firstBody,
        pack: frPack,
        config: const ExerciseConfig(
          type: ExerciseType.articles,
          inputMode: ClozeInputMode.multipleChoice,
          density: GapDensity.full,
        ),
        random: Random(7),
      ) as ClozeExercise;
      expect(articles.blanks, isNotEmpty);
    });
  });
}
