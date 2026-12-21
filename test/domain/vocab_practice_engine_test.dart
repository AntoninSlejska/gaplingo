import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/engines/vocab_practice_engine.dart';
import 'package:gaplingo/domain/engines/vocab_scheduler.dart';

VocabPracticeCard _card({
  required int id,
  required String word,
  required String def,
  String? example,
  bool isFavorite = false,
  VocabReviewState reviewState = const VocabReviewState(),
  DateTime? createdAt,
}) {
  return VocabPracticeCard(
    wordId: id,
    headword: word,
    normalizedWord: word.toLowerCase(),
    languageCode: 'en',
    primaryDefinition: def,
    exampleSentence: example,
    isFavorite: isFavorite,
    reviewState: reviewState,
    createdAt: createdAt ?? DateTime.utc(2026, 6, 1, 10, id),
  );
}

void main() {
  final now = DateTime.utc(2026, 6, 10, 12, 0);

  test('filterAndPrioritize sorts overdue before new before future and honors scopes', () {
    final overdue = _card(
      id: 1,
      word: 'overdue',
      def: 'past due',
      reviewState: VocabReviewState(
        repetitions: 1,
        intervalDays: 1,
        correctCount: 1,
        nextReviewAt: now.subtract(const Duration(days: 2)),
      ),
    );
    final newWord = _card(id: 2, word: 'fresh', def: 'brand new', isFavorite: true);
    final mastered = _card(
      id: 3,
      word: 'mastered',
      def: 'well known',
      isFavorite: true,
      reviewState: VocabReviewState(
        repetitions: 4,
        intervalDays: 20,
        correctCount: 4,
        nextReviewAt: now.add(const Duration(days: 10)),
      ),
    );
    final all = [mastered, newWord, overdue];

    final due = VocabPracticeEngine.filterAndPrioritize(
      all,
      scope: VocabPracticeScope.dueOnly,
      now: now,
    );
    expect(due.map((c) => c.wordId), [1, 2]);

    final allSorted = VocabPracticeEngine.filterAndPrioritize(
      all,
      scope: VocabPracticeScope.allWords,
      now: now,
    );
    expect(allSorted.map((c) => c.wordId), [1, 2, 3]);

    final favs = VocabPracticeEngine.filterAndPrioritize(
      all,
      scope: VocabPracticeScope.favoritesOnly,
      now: now,
    );
    expect(favs.map((c) => c.wordId), [2, 3]);

    final learning = VocabPracticeEngine.filterAndPrioritize(
      all,
      scope: VocabPracticeScope.learningOnly,
      now: now,
    );
    expect(learning.map((c) => c.wordId), [1, 2]);

    final capped = VocabPracticeEngine.filterAndPrioritize(
      all,
      scope: VocabPracticeScope.allWords,
      now: now,
      maxItems: 2,
    );
    expect(capped.length, 2);

    final fixed = VocabPracticeEngine.filterAndPrioritize(
      all,
      scope: VocabPracticeScope.dueOnly,
      now: now,
      fixedWordIds: [3, 1],
    );
    expect(fixed.map((c) => c.wordId), [3, 1]);
  });

  test('buildQuestions creates up to 4 distinct choices and handles fewer than 4 words', () {
    final c1 = _card(id: 1, word: 'cat', def: 'A small feline');
    final c2 = _card(id: 2, word: 'dog', def: 'A loyal canine');
    final c3 = _card(id: 3, word: 'bird', def: 'A winged animal');
    final c4 = _card(id: 4, word: 'fish', def: 'An aquatic creature');
    final c5 = _card(id: 5, word: 'bear', def: 'A large mammal');

    final qFull = VocabPracticeEngine.buildQuestions(
      selected: [c1],
      distractorPool: [c1, c2, c3, c4, c5],
      config: const VocabPracticeConfig(
        languageCode: 'en',
        mode: VocabPracticeMode.multipleChoice,
        direction: VocabPracticeDirection.wordToDefinition,
      ),
      random: math.Random(42),
    ).single;
    expect(qFull.prompt, 'cat');
    expect(qFull.expectedAnswer, 'A small feline');
    expect(qFull.choices.length, 4);
    expect(qFull.choices.toSet().length, 4);
    expect(qFull.choices, contains('A small feline'));

    final qSmall = VocabPracticeEngine.buildQuestions(
      selected: [c1],
      distractorPool: [c1, c2],
      config: const VocabPracticeConfig(
        languageCode: 'en',
        mode: VocabPracticeMode.multipleChoice,
        direction: VocabPracticeDirection.definitionToWord,
      ),
      random: math.Random(1),
    ).single;
    expect(qSmall.prompt, 'A small feline');
    expect(qSmall.expectedAnswer, 'cat');
    expect(qSmall.choices.toSet(), {'cat', 'dog'});
  });

  test('typeIn masks example sentence, validates answers, and builds progressive hints', () {
    final card = _card(
      id: 1,
      word: 'Straße',
      def: 'Street or road',
      example: 'Die Straße ist heute ruhig.',
    );

    final q = VocabPracticeEngine.buildQuestions(
      selected: [card],
      distractorPool: [card],
      config: const VocabPracticeConfig(
        languageCode: 'de',
        mode: VocabPracticeMode.typeIn,
      ),
    ).single;

    expect(q.prompt, 'Street or road');
    expect(q.expectedAnswer, 'Straße');
    expect(q.maskedExample, 'Die ____ ist heute ruhig.');

    expect(
      VocabPracticeEngine.checkTypedAnswer('  straße  ', 'Straße'),
      isTrue,
    );
    expect(
      VocabPracticeEngine.checkTypedAnswer('straße', 'Straße', caseSensitive: true),
      isFalse,
    );
    expect(
      VocabPracticeEngine.checkTypedAnswer('Straße', 'Straße', caseSensitive: true),
      isTrue,
    );

    expect(VocabPracticeEngine.buildHintText('auf jeden Fall', 0), '___ _____ ____');
    expect(VocabPracticeEngine.buildHintText('auf jeden Fall', 4), 'auf j____ ____');
  });
}
