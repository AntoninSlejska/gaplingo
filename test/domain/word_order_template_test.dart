import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/word_order_template.dart';

void main() {
  group('WordOrderTemplate.fromSentence', () {
    test('preserves comma and period as literal segments around word slots',
        () {
      const sentence = WordOrderSentence(
        index: 0,
        originalSentence: 'Every morning, Mia walks.',
        expectedWords: ['Every', 'morning', 'Mia', 'walks'],
        shuffledWords: ['walks', 'Every', 'Mia', 'morning'],
      );

      final template = WordOrderTemplate.fromSentence(sentence);

      expect(template.wordSlotCount, 4);
      expect(template.segments, [
        const WordOrderSegment.word(0),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(1),
        const WordOrderSegment.literal(', '),
        const WordOrderSegment.word(2),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(3),
        const WordOrderSegment.literal('.'),
      ]);
    });

    test('preserves German quotation marks, exclamation, comma, and period',
        () {
      const sentence = WordOrderSentence(
        index: 0,
        originalSentence: '„Unverschämter!“, war die Antwort.',
        expectedWords: ['Unverschämter', 'war', 'die', 'Antwort'],
        shuffledWords: ['die', 'Antwort', 'war', 'Unverschämter'],
      );

      final template = WordOrderTemplate.fromSentence(sentence);

      expect(template.wordSlotCount, 4);
      expect(template.segments, [
        const WordOrderSegment.literal('„'),
        const WordOrderSegment.word(0),
        const WordOrderSegment.literal('!“, '),
        const WordOrderSegment.word(1),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(2),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(3),
        const WordOrderSegment.literal('.'),
      ]);
    });

    test('normalizes internal line breaks to single spaces', () {
      const sentence = WordOrderSentence(
        index: 0,
        originalSentence: 'Ruhe ist viel wert,\nsagte das Nilpferd.',
        expectedWords: [
          'Ruhe',
          'ist',
          'viel',
          'wert',
          'sagte',
          'das',
          'Nilpferd',
        ],
        shuffledWords: [
          'wert',
          'Ruhe',
          'das',
          'ist',
          'sagte',
          'Nilpferd',
          'viel',
        ],
      );

      final template = WordOrderTemplate.fromSentence(sentence);

      expect(template.wordSlotCount, 7);
      expect(template.segments, [
        const WordOrderSegment.word(0),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(1),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(2),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(3),
        const WordOrderSegment.literal(', '),
        const WordOrderSegment.word(4),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(5),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(6),
        const WordOrderSegment.literal('.'),
      ]);
    });

    test('keeps numbers and hyphenated digits as prefilled literals', () {
      const sentence = WordOrderSentence(
        index: 0,
        originalSentence: 'England won 1-0 in 2015.',
        expectedWords: ['England', 'won', 'in'],
        shuffledWords: ['in', 'England', 'won'],
      );

      final template = WordOrderTemplate.fromSentence(sentence);

      expect(template.wordSlotCount, 3);
      expect(template.segments, [
        const WordOrderSegment.word(0),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(1),
        const WordOrderSegment.literal(' 1-0 '),
        const WordOrderSegment.word(2),
        const WordOrderSegment.literal(' 2015.'),
      ]);
    });

    test('falls back to space-separated word slots when counts mismatch', () {
      const sentence = WordOrderSentence(
        index: 0,
        originalSentence: 'Different word count here.',
        expectedWords: ['One', 'two', 'three'],
        shuffledWords: ['three', 'One', 'two'],
      );

      final template = WordOrderTemplate.fromSentence(sentence);

      expect(template.wordSlotCount, 3);
      expect(template.segments, [
        const WordOrderSegment.word(0),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(1),
        const WordOrderSegment.literal(' '),
        const WordOrderSegment.word(2),
      ]);
    });
  });

  group('WordOrderTemplate.moveWordInSlots', () {
    test('moves placed word onto an empty slot without disturbing others', () {
      final result = WordOrderTemplate.moveWordInSlots(
        const [10, 20, null, 30],
        fromSlot: 0,
        toSlot: 2,
      );

      expect(result, [null, 20, 10, 30]);
    });

    test('swaps adjacent occupied slots', () {
      final forward = WordOrderTemplate.moveWordInSlots(
        const [10, 20, 30],
        fromSlot: 0,
        toSlot: 1,
      );
      final backward = WordOrderTemplate.moveWordInSlots(
        const [10, 20, 30],
        fromSlot: 2,
        toSlot: 1,
      );

      expect(forward, [20, 10, 30]);
      expect(backward, [10, 30, 20]);
    });

    test('shifts contiguous filled range when moving across occupied slots',
        () {
      final backward = WordOrderTemplate.moveWordInSlots(
        const [0, 1, 2, 3],
        fromSlot: 3,
        toSlot: 0,
      );
      final forward = WordOrderTemplate.moveWordInSlots(
        const [0, 1, 2, 3],
        fromSlot: 0,
        toSlot: 2,
      );

      expect(backward, [3, 0, 1, 2]);
      expect(forward, [1, 2, 0, 3]);
    });

    test('swaps when range between occupied slots contains an empty slot', () {
      final result = WordOrderTemplate.moveWordInSlots(
        const [0, null, 2, 3],
        fromSlot: 0,
        toSlot: 2,
      );

      expect(result, [2, null, 0, 3]);
    });

    test('no-ops on same slot, out-of-bounds, or empty source slot', () {
      const initial = [0, null, 2];

      expect(
        WordOrderTemplate.moveWordInSlots(initial, fromSlot: 0, toSlot: 0),
        initial,
      );
      expect(
        WordOrderTemplate.moveWordInSlots(initial, fromSlot: -1, toSlot: 2),
        initial,
      );
      expect(
        WordOrderTemplate.moveWordInSlots(initial, fromSlot: 0, toSlot: 3),
        initial,
      );
      expect(
        WordOrderTemplate.moveWordInSlots(initial, fromSlot: 1, toSlot: 2),
        initial,
      );
    });
  });
}
