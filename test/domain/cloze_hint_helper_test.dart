import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/engines/cloze_hint_helper.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';

void main() {
  group('ClozeHintHelper.buildMaskedClue', () {
    test('reveals only the first letter for multi-letter words', () {
      expect(ClozeHintHelper.buildMaskedClue('United'), 'U_____');
      expect(ClozeHintHelper.buildMaskedClue('ches'), 'c___');
    });

    test('preserves hyphens and masks remaining letters', () {
      expect(ClozeHintHelper.buildMaskedClue('phase-out'), 'p____-___');
    });

    test('does not solve single-letter words on first hint', () {
      expect(ClozeHintHelper.buildMaskedClue('a'), '_');
      expect(ClozeHintHelper.buildMaskedClue('v'), '_');
    });

    test('handles accented Unicode characters properly', () {
      expect(ClozeHintHelper.buildMaskedClue('über'), 'ü___');
      expect(ClozeHintHelper.buildMaskedClue('česky'), 'č____');
    });
  });

  group('ClozeHintHelper.eliminatedChoiceIndices', () {
    test('deterministically eliminates 2 of 3 wrong choices for 4-choice blanks',
        () {
      const blank0 = ClozeBlank(
        index: 0,
        tokenIndex: 0,
        expected: 'the',
        choices: ['a', 'the', 'an', 'some'],
        paragraphIndex: 0,
        sentenceContext: '_____ dog.',
      );
      final eliminated = ClozeHintHelper.eliminatedChoiceIndices(
        blank: blank0,
        caseSensitive: false,
      );
      expect(eliminated.length, 2);
      // Expected index (1) must remain active.
      expect(eliminated.contains(1), isFalse);
      // wrongIndices = [0, 2, 3]; index 0 % 3 keeps index 0 ('a').
      expect(eliminated, {2, 3});
    });

    test('eliminates 1 wrong choice when 3 choices exist', () {
      const blank = ClozeBlank(
        index: 1,
        tokenIndex: 0,
        expected: 'in',
        choices: ['on', 'in', 'at'],
        paragraphIndex: 0,
        sentenceContext: '_____ London.',
      );
      final eliminated = ClozeHintHelper.eliminatedChoiceIndices(
        blank: blank,
        caseSensitive: false,
      );
      expect(eliminated.length, 1);
      expect(eliminated.contains(1), isFalse);
    });

    test('returns empty set when fewer than 2 wrong choices exist', () {
      const blank = ClozeBlank(
        index: 0,
        tokenIndex: 0,
        expected: 'the',
        choices: ['the', 'a'],
        paragraphIndex: 0,
        sentenceContext: '_____ dog.',
      );
      expect(
        ClozeHintHelper.eliminatedChoiceIndices(
          blank: blank,
          caseSensitive: false,
        ),
        isEmpty,
      );
    });

    test('respects case sensitivity when matching expected choice', () {
      const blank = ClozeBlank(
        index: 0,
        tokenIndex: 0,
        expected: 'The',
        choices: ['the', 'a', 'an', 'some'],
        paragraphIndex: 0,
        sentenceContext: '_____ dog.',
      );
      final insensitive = ClozeHintHelper.eliminatedChoiceIndices(
        blank: blank,
        caseSensitive: false,
      );
      expect(insensitive.contains(0), isFalse);
      expect(insensitive.length, 2);

      final sensitive = ClozeHintHelper.eliminatedChoiceIndices(
        blank: blank,
        caseSensitive: true,
      );
      // None strictly matches 'The', so 3 of 4 wrong indices are eliminated.
      expect(sensitive.length, 3);
    });
  });

  group('ClozeHintHelper.matchesWordBankHint', () {
    test('matches starting letter case-insensitively for multi-letter words',
        () {
      expect(
        ClozeHintHelper.matchesWordBankHint(
          candidate: 'United',
          expected: 'United',
        ),
        isTrue,
      );
      expect(
        ClozeHintHelper.matchesWordBankHint(
          candidate: 'under',
          expected: 'United',
        ),
        isTrue,
      );
      expect(
        ClozeHintHelper.matchesWordBankHint(
          candidate: 'Denmark',
          expected: 'United',
        ),
        isFalse,
      );
    });

    test('matches single-letter candidates for single-letter expected words',
        () {
      expect(
        ClozeHintHelper.matchesWordBankHint(candidate: 'a', expected: 'I'),
        isTrue,
      );
      expect(
        ClozeHintHelper.matchesWordBankHint(candidate: 'an', expected: 'a'),
        isFalse,
      );
    });
  });
}
