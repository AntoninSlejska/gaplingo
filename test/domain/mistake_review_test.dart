import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/mistake_review.dart';
import 'package:gaplingo/domain/nlp/unicode_tokenizer.dart';

void main() {
  group('MistakeReviewResolver', () {
    test('tryParsePayload returns payload for valid JSON and null for invalid or legacy JSON', () {
      expect(MistakeReviewResolver.tryParsePayload('{}'), isNull);
      expect(MistakeReviewResolver.tryParsePayload('not json'), isNull);
      expect(
        MistakeReviewResolver.tryParsePayload('{"kind":"unknown"}'),
        isNull,
      );

      const sentenceOrder = SentenceOrderExercise(
        originalSentences: ['First.', 'Second.'],
        shuffledOrder: [1, 0],
      );
      final parsed =
          MistakeReviewResolver.tryParsePayload(sentenceOrder.toJsonString());
      expect(parsed, isA<SentenceOrderExercise>());
    });

    test('resolveClozeSentence extracts complete sentence around blank including abbreviations', () {
      const text =
          'Chapter 1\n\nMany years ago, I contracted an intimacy with a Mr. William Legrand. He lived on an island.';
      final tokens = UnicodeTokenizer.tokenize(text);
      final aIndex = tokens.indexWhere((t) => t.isWord && t.text == 'a');
      final exercise = ClozeExercise(
        type: ExerciseType.articles,
        inputMode: ClozeInputMode.multipleChoice,
        originalText: text,
        tokens: tokens,
        blanks: [
          ClozeBlank(
            index: 0,
            tokenIndex: aIndex,
            expected: 'a',
            choices: const ['a', 'an', 'the'],
            paragraphIndex: tokens[aIndex].paragraphIndex,
            sentenceContext: '',
          ),
        ],
        wordBank: const [],
      );

      final result = MistakeReviewResolver.resolveClozeSentence(
        exercise,
        0,
        abbreviations: const ['Mr.'],
      );
      expect(result, isNotNull);
      expect(
        result!.beforeText,
        'Many years ago, I contracted an intimacy with ',
      );
      expect(result.visiblePrefix, isEmpty);
      expect(result.targetText, 'a');
      expect(result.afterText, ' Mr. William Legrand.');
      expect(
        result.fullSentence,
        'Many years ago, I contracted an intimacy with a Mr. William Legrand.',
      );
    });

    test('resolveClozeSentence marks exact occurrence when target word repeats in one sentence', () {
      const text = 'The cat chased the mouse near the door.';
      final tokens = UnicodeTokenizer.tokenize(text);
      final wordIndices = <int>[];
      for (var i = 0; i < tokens.length; i++) {
        if (tokens[i].isWord && tokens[i].text.toLowerCase() == 'the') {
          wordIndices.add(i);
        }
      }
      final secondThe = wordIndices[1];
      final exercise = ClozeExercise(
        type: ExerciseType.articles,
        inputMode: ClozeInputMode.multipleChoice,
        originalText: text,
        tokens: tokens,
        blanks: [
          ClozeBlank(
            index: 0,
            tokenIndex: secondThe,
            expected: 'the',
            choices: const ['the', 'a'],
            paragraphIndex: 0,
            sentenceContext: '',
          ),
        ],
        wordBank: const [],
      );

      final result = MistakeReviewResolver.resolveClozeSentence(exercise, 0);
      expect(result, isNotNull);
      expect(result!.beforeText, 'The cat chased ');
      expect(result.targetText, 'the');
      expect(result.afterText, ' mouse near the door.');
    });

    test('resolveClozeSentence handles blanks at sentence start and end', () {
      const text = 'The sun rose bright.';
      final tokens = UnicodeTokenizer.tokenize(text);
      final startIdx = tokens.indexWhere((t) => t.isWord && t.text == 'The');
      final endIdx = tokens.indexWhere((t) => t.isWord && t.text == 'bright');
      final exercise = ClozeExercise(
        type: ExerciseType.missingWords,
        inputMode: ClozeInputMode.wordBank,
        originalText: text,
        tokens: tokens,
        blanks: [
          ClozeBlank(
            index: 0,
            tokenIndex: startIdx,
            expected: 'The',
            choices: const [],
            paragraphIndex: 0,
            sentenceContext: '',
          ),
          ClozeBlank(
            index: 1,
            tokenIndex: endIdx,
            expected: 'bright',
            choices: const [],
            paragraphIndex: 0,
            sentenceContext: '',
          ),
        ],
        wordBank: const [],
      );

      final first = MistakeReviewResolver.resolveClozeSentence(exercise, 0);
      expect(first, isNotNull);
      expect(first!.beforeText, '');
      expect(first.targetText, 'The');
      expect(first.afterText, ' sun rose bright.');

      final last = MistakeReviewResolver.resolveClozeSentence(exercise, 1);
      expect(last, isNotNull);
      expect(last!.beforeText, 'The sun rose ');
      expect(last.targetText, 'bright');
      expect(last.afterText, '.');
    });

    test('resolveClozeSentence preserves visiblePrefix for C-Test blanks', () {
      const text = 'Sie kauft frisches Brot.';
      final tokens = UnicodeTokenizer.tokenize(text);
      final idx = tokens.indexWhere((t) => t.isWord && t.text == 'frisches');
      final exercise = ClozeExercise(
        type: ExerciseType.cTest,
        inputMode: ClozeInputMode.typeIn,
        originalText: text,
        tokens: tokens,
        blanks: [
          ClozeBlank(
            index: 0,
            tokenIndex: idx,
            expected: 'ches',
            choices: const [],
            paragraphIndex: 0,
            sentenceContext: 'Sie kauft fris_____ Brot.',
            visiblePrefix: 'fris',
          ),
        ],
        wordBank: const [],
      );

      final result = MistakeReviewResolver.resolveClozeSentence(exercise, 0);
      expect(result, isNotNull);
      expect(result!.beforeText, 'Sie kauft ');
      expect(result.visiblePrefix, 'fris');
      expect(result.targetText, 'ches');
      expect(result.afterText, ' Brot.');
      expect(result.fullSentence, 'Sie kauft frisches Brot.');
    });

    test('resolveClozeSentence falls back to sentenceContext when tokens are empty', () {
      const exercise = ClozeExercise(
        type: ExerciseType.articles,
        inputMode: ClozeInputMode.multipleChoice,
        originalText: '',
        tokens: [],
        blanks: [
          ClozeBlank(
            index: 0,
            tokenIndex: 0,
            expected: 'the',
            choices: ['the', 'a'],
            paragraphIndex: 0,
            sentenceContext: 'I saw _____ dog.',
          ),
        ],
        wordBank: [],
      );

      final result = MistakeReviewResolver.resolveClozeSentence(exercise, 0);
      expect(result, isNotNull);
      expect(result!.beforeText, 'I saw ');
      expect(result.targetText, 'the');
      expect(result.afterText, ' dog.');
    });

    test('formatClozeAnswerReport avoids duplicating visiblePrefix', () {
      const blank = ClozeBlank(
        index: 0,
        tokenIndex: 0,
        expected: 'ches',
        choices: [],
        paragraphIndex: 0,
        sentenceContext: 'Sie kauft fris_____ Brot.',
        visiblePrefix: 'fris',
      );

      expect(
        MistakeReviewResolver.formatClozeAnswerReport(
          rawAnswer: 'frischer',
          blank: blank,
          caseSensitive: false,
        ),
        'frischer',
      );
      expect(
        MistakeReviewResolver.formatClozeAnswerReport(
          rawAnswer: 'cher',
          blank: blank,
          caseSensitive: false,
        ),
        'frischer',
      );
      expect(
        MistakeReviewResolver.formatClozeAnswerReport(
          rawAnswer: '',
          blank: blank,
          caseSensitive: false,
        ),
        '',
      );

      // Suffix starting with visiblePrefix (e.g. 'bon' + 'bons' = 'bonbons').
      const reduplicated = ClozeBlank(
        index: 0,
        tokenIndex: 0,
        expected: 'bons',
        choices: [],
        paragraphIndex: 0,
        sentenceContext: 'Sie mag bon_____.',
        visiblePrefix: 'bon',
      );
      expect(
        MistakeReviewResolver.formatClozeAnswerReport(
          rawAnswer: 'bons',
          blank: reduplicated,
          caseSensitive: false,
        ),
        'bonbons',
      );
    });

    test('resolveWordOrderReview identifies mismatched word indices', () {
      const exercise = WordOrderExercise(
        sentences: [
          WordOrderSentence(
            index: 0,
            originalSentence: 'Birds sing in the morning.',
            expectedWords: ['Birds', 'sing', 'in', 'the', 'morning'],
            shuffledWords: ['morning', 'in', 'sing', 'the', 'Birds'],
          ),
        ],
      );

      final review = MistakeReviewResolver.resolveWordOrderReview(
        exercise,
        0,
        'sing Birds in the morning',
      );
      expect(review, isNotNull);
      expect(review!.originalSentence, 'Birds sing in the morning.');
      expect(review.mismatchedIndices, {0, 1});
    });

    test('hasDistinctWrongAnswer handles empty, wrong, matching legacy, and distinct answers', () {
      expect(
        MistakeReviewResolver.hasDistinctWrongAnswer(
          expectedAnswer: 'the',
          userAnswer: 'a',
          isCorrect: true,
        ),
        isTrue,
      );
      expect(
        MistakeReviewResolver.hasDistinctWrongAnswer(
          expectedAnswer: 'the',
          userAnswer: '',
          isCorrect: false,
        ),
        isTrue,
      );
      expect(
        MistakeReviewResolver.hasDistinctWrongAnswer(
          expectedAnswer: 'the',
          userAnswer: 'the',
          isCorrect: false,
        ),
        isTrue,
      );
      expect(
        MistakeReviewResolver.hasDistinctWrongAnswer(
          expectedAnswer: 'the',
          userAnswer: 'the',
          isCorrect: true,
        ),
        isFalse,
      );
    });
  });
}
