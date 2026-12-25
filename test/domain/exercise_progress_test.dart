import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/exercise_progress.dart';
import 'package:gaplingo/domain/models/mistake_review.dart';

void main() {
  test('ClozeProgressSnapshot round-trips inside ExerciseSessionSnapshot', () {
    const payload = ClozeExercise(
      type: ExerciseType.articles,
      inputMode: ClozeInputMode.wordBank,
      originalText: 'The dog saw a cat.',
      tokens: [
        TextToken(text: 'The', isWord: true, start: 0, end: 3, paragraphIndex: 0),
        TextToken(text: ' ', isWord: false, start: 3, end: 4, paragraphIndex: 0),
        TextToken(text: 'dog', isWord: true, start: 4, end: 7, paragraphIndex: 0),
      ],
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: 0,
          expected: 'The',
          choices: ['The', 'A'],
          paragraphIndex: 0,
          sentenceContext: '_____ dog saw a cat.',
        ),
      ],
      wordBank: ['The', 'a'],
    );
    const progress = ClozeProgressSnapshot(
      answers: ['The'],
      states: ['correct'],
      attempts: [2],
      usedHints: [true],
      firstTryCorrect: [false],
      firstWrongAnswers: ['A'],
      placedBankIndex: [0],
      activeBlankIndex: 0,
      checkedAll: true,
      doneCount: 1,
      hintLevels: [1],
    );
    const config = ExerciseConfig(
      type: ExerciseType.articles,
      inputMode: ClozeInputMode.wordBank,
      density: GapDensity.full,
      caseSensitive: true,
      instantFeedback: false,
      partIndex: 2,
    );
    final updatedAt = DateTime.utc(2026, 12, 21, 18, 30);

    final encoded = ExerciseSessionSnapshot.encode(
      payload: payload,
      partIndex: 2,
      partCount: 4,
      config: config,
      originalViewed: true,
      doneCount: 1,
      progress: progress,
      updatedAt: updatedAt,
    );

    // Remains compatible with MistakeReviewResolver.tryParsePayload
    final parsedPayload = MistakeReviewResolver.tryParsePayload(encoded);
    expect(parsedPayload, isA<ClozeExercise>());

    final snapshot = ExerciseSessionSnapshot.parse(encoded);
    expect(snapshot.partIndex, 2);
    expect(snapshot.partCount, 4);
    expect(snapshot.caseSensitive, isTrue);
    expect(snapshot.instantFeedback, isFalse);
    expect(snapshot.originalViewed, isTrue);
    expect(snapshot.doneCount, 1);
    expect(snapshot.updatedAt, updatedAt);

    final restoredConfig = snapshot.toExerciseConfig(
      exerciseType: ExerciseType.articles.name,
      inputMode: ClozeInputMode.wordBank.name,
      density: GapDensity.full.name,
    );
    expect(restoredConfig.type, ExerciseType.articles);
    expect(restoredConfig.inputMode, ClozeInputMode.wordBank);
    expect(restoredConfig.density, GapDensity.full);
    expect(restoredConfig.caseSensitive, isTrue);
    expect(restoredConfig.instantFeedback, isFalse);
    expect(restoredConfig.partIndex, 2);

    final restored = snapshot.progress! as ClozeProgressSnapshot;
    expect(restored.matchesLength(1), isTrue);
    expect(restored.matchesLength(2), isFalse);
    expect(restored.answers, ['The']);
    expect(restored.states, ['correct']);
    expect(restored.attempts, [2]);
    expect(restored.usedHints, [true]);
    expect(restored.firstTryCorrect, [false]);
    expect(restored.firstWrongAnswers, ['A']);
    expect(restored.placedBankIndex, [0]);
    expect(restored.activeBlankIndex, 0);
    expect(restored.checkedAll, isTrue);
    expect(restored.doneCount, 1);
    expect(restored.hintLevels, [1]);
  });

  test('ClozeProgressSnapshot parses legacy JSON without hintLevels', () {
    final legacy = ClozeProgressSnapshot.fromJson({
      'kind': 'cloze',
      'answers': [''],
      'states': ['empty'],
      'attempts': [0],
      'usedHints': [false],
      'firstTryCorrect': [null],
      'firstWrongAnswers': [null],
      'placedBankIndex': [null],
      'activeBlankIndex': 0,
      'checkedAll': false,
      'doneCount': 0,
    });
    expect(legacy.hintLevels, isNull);
    expect(legacy.matchesLength(1), isTrue);
    expect(legacy.toJson().containsKey('hintLevels'), isFalse);
  });

  test('SequenceOrderProgressSnapshot round-trips and validates permutations', () {
    const payload = ParagraphOrderExercise(
      originalParagraphs: ['First.', 'Second.', 'Third.'],
      shuffledOrder: [2, 0, 1],
    );
    const progress = SequenceOrderProgressSnapshot(
      currentOrder: [1, 0, 2],
      checkResults: [false, false, true],
      checkCount: 1,
      firstCheckCorrect: {0: false, 1: false, 2: true},
      firstWrongAtPos: {0: 'Second.', 1: 'First.'},
    );

    final encoded = ExerciseSessionSnapshot.encode(
      payload: payload,
      partIndex: 0,
      partCount: 1,
      config: const ExerciseConfig(type: ExerciseType.paragraphOrder),
      originalViewed: false,
      doneCount: progress.doneCount,
      progress: progress,
    );

    final snapshot = ExerciseSessionSnapshot.parse(encoded);
    final restored = snapshot.progress! as SequenceOrderProgressSnapshot;
    expect(restored.currentOrder, [1, 0, 2]);
    expect(restored.checkResults, [false, false, true]);
    expect(restored.checkCount, 1);
    expect(restored.firstCheckCorrect, {0: false, 1: false, 2: true});
    expect(restored.firstWrongAtPos, {0: 'Second.', 1: 'First.'});
    expect(restored.doneCount, 1);
    expect(restored.matchesLength(3), isTrue);
    expect(restored.matchesLength(2), isFalse);

    const duplicateOrder = SequenceOrderProgressSnapshot(
      currentOrder: [0, 0, 1],
      checkResults: null,
      checkCount: 0,
      firstCheckCorrect: {},
      firstWrongAtPos: {},
    );
    expect(duplicateOrder.matchesLength(3), isFalse);
  });

  test('WordOrderProgressSnapshot round-trips with recorded attempts', () {
    const payload = WordOrderExercise(
      sentences: [
        WordOrderSentence(
          index: 0,
          originalSentence: 'The cat sleeps.',
          expectedWords: ['The', 'cat', 'sleeps.'],
          shuffledWords: ['cat', 'The', 'sleeps.'],
        ),
        WordOrderSentence(
          index: 1,
          originalSentence: 'Dogs bark loudly.',
          expectedWords: ['Dogs', 'bark', 'loudly.'],
          shuffledWords: ['loudly.', 'Dogs', 'bark'],
        ),
      ],
    );
    const progress = WordOrderProgressSnapshot(
      currentSentenceIdx: 1,
      placedChipIndices: [1],
      currentSentenceCorrect: false,
      hintsUsed: 2,
      currentUsedHint: true,
      currentAttempts: 1,
      currentFirstWrongAnswer: 'Dogs',
      firstTryCount: 1,
      finalCount: 1,
      recordedAttempts: [
        SavedWordOrderAttempt(
          itemIndex: 0,
          expectedAnswer: 'The cat sleeps.',
          userAnswer: 'The cat sleeps.',
          isCorrect: true,
          usedHint: false,
          attemptsCount: 1,
        ),
      ],
    );

    final encoded = ExerciseSessionSnapshot.encode(
      payload: payload,
      partIndex: 0,
      partCount: 1,
      config: const ExerciseConfig(type: ExerciseType.wordOrder),
      originalViewed: false,
      doneCount: progress.doneCount,
      progress: progress,
    );

    final snapshot = ExerciseSessionSnapshot.parse(encoded);
    final restored = snapshot.progress! as WordOrderProgressSnapshot;
    expect(restored.currentSentenceIdx, 1);
    expect(restored.placedChipIndices, [1]);
    expect(restored.currentSentenceCorrect, isFalse);
    expect(restored.hintsUsed, 2);
    expect(restored.currentUsedHint, isTrue);
    expect(restored.currentAttempts, 1);
    expect(restored.currentFirstWrongAnswer, 'Dogs');
    expect(restored.firstTryCount, 1);
    expect(restored.finalCount, 1);
    expect(restored.doneCount, 1);
    expect(restored.recordedAttempts.length, 1);
    expect(restored.recordedAttempts.first.expectedAnswer, 'The cat sleeps.');
    expect(restored.recordedAttempts.first.isCorrect, isTrue);
    expect(restored.placedSlotIndices, isNull);
  });

  test('WordOrderProgressSnapshot round-trips sparse placedSlotIndices', () {
    const payload = WordOrderExercise(
      sentences: [
        WordOrderSentence(
          index: 0,
          originalSentence: 'Every morning, Mia walks.',
          expectedWords: ['Every', 'morning', 'Mia', 'walks'],
          shuffledWords: ['walks', 'Every', 'Mia', 'morning'],
        ),
      ],
    );
    const progress = WordOrderProgressSnapshot(
      currentSentenceIdx: 0,
      placedChipIndices: [2, 0],
      placedSlotIndices: [null, 2, null, 0],
      currentSentenceCorrect: null,
      hintsUsed: 0,
      currentUsedHint: false,
      currentAttempts: 0,
      currentFirstWrongAnswer: null,
      firstTryCount: 0,
      finalCount: 0,
      recordedAttempts: [],
    );

    final encoded = ExerciseSessionSnapshot.encode(
      payload: payload,
      partIndex: 0,
      partCount: 1,
      config: const ExerciseConfig(type: ExerciseType.wordOrder),
      originalViewed: false,
      doneCount: progress.doneCount,
      progress: progress,
    );

    final restored =
        ExerciseSessionSnapshot.parse(encoded).progress! as WordOrderProgressSnapshot;
    expect(restored.placedChipIndices, [2, 0]);
    expect(restored.placedSlotIndices, [null, 2, null, 0]);

    // Legacy snapshot without placedSlotIndices still parses cleanly.
    final legacy = ExerciseProgressSnapshot.tryFromJson({
      'kind': 'wordOrder',
      'currentSentenceIdx': 0,
      'placedChipIndices': [1, 2],
    })! as WordOrderProgressSnapshot;
    expect(legacy.placedChipIndices, [1, 2]);
    expect(legacy.placedSlotIndices, isNull);
  });

  test('parse gracefully falls back on empty, legacy, or malformed JSON', () {
    for (final raw in ['', '{}', 'not-json', '[]', '{"partIndex": 1}']) {
      final snapshot = ExerciseSessionSnapshot.parse(raw);
      expect(snapshot.payload, isNull);
      expect(snapshot.progress, isNull);
      expect(snapshot.doneCount, 0);
    }
    expect(ExerciseSessionSnapshot.parse('{"partIndex": 3}').partIndex, 3);
    expect(ExerciseProgressSnapshot.tryFromJson({'kind': 'unknown'}), isNull);
    expect(
      ExerciseProgressSnapshot.tryFromJson({
        'kind': 'cloze',
        'answers': [123],
        'states': ['empty'],
        'attempts': [0],
        'usedHints': [false],
        'firstTryCorrect': [null],
        'firstWrongAnswers': [null],
        'placedBankIndex': [null],
      }),
      isNull,
    );
    expect(
      ExerciseProgressSnapshot.tryFromJson({
        'kind': 'sequenceOrder',
        'currentOrder': [0, 1],
        'checkResults': ['not-a-bool', true],
      }),
      isNull,
    );
  });
}
