import '../nlp/unicode_tokenizer.dart';
import 'exercise_model.dart';

class WordOrderSegment {
  const WordOrderSegment.word(int this.wordIndex) : text = '';

  const WordOrderSegment.literal(this.text) : wordIndex = null;

  final int? wordIndex;
  final String text;

  bool get isWordSlot => wordIndex != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordOrderSegment &&
          runtimeType == other.runtimeType &&
          wordIndex == other.wordIndex &&
          text == other.text;

  @override
  int get hashCode => Object.hash(wordIndex, text);

  @override
  String toString() =>
      isWordSlot ? 'WordOrderSegment.word($wordIndex)' : 'WordOrderSegment.literal("$text")';
}

class WordOrderTemplate {
  const WordOrderTemplate({
    required this.segments,
    required this.wordSlotCount,
  });

  factory WordOrderTemplate.fromSentence(WordOrderSentence sentence) {
    final expectedCount = sentence.expectedWords.length;
    final tokens = UnicodeTokenizer.tokenize(sentence.originalSentence);
    final segments = <WordOrderSegment>[];
    var wordIndex = 0;

    for (final token in tokens) {
      if (token.isWord) {
        segments.add(WordOrderSegment.word(wordIndex));
        wordIndex++;
      } else {
        final normalized = token.text.replaceAll(_lineBreakPattern, ' ');
        if (normalized.isNotEmpty) {
          if (segments.isNotEmpty && !segments.last.isWordSlot) {
            final prev = segments.removeLast();
            segments.add(WordOrderSegment.literal('${prev.text}$normalized'));
          } else {
            segments.add(WordOrderSegment.literal(normalized));
          }
        }
      }
    }

    if (wordIndex == 0 || wordIndex != expectedCount) {
      final fallback = <WordOrderSegment>[];
      for (var i = 0; i < expectedCount; i++) {
        if (i > 0) {
          fallback.add(const WordOrderSegment.literal(' '));
        }
        fallback.add(WordOrderSegment.word(i));
      }
      return WordOrderTemplate(
        segments: fallback,
        wordSlotCount: expectedCount,
      );
    }

    return WordOrderTemplate(
      segments: segments,
      wordSlotCount: wordIndex,
    );
  }

  static final RegExp _lineBreakPattern = RegExp(r'\s*\n\s*');

  final List<WordOrderSegment> segments;
  final int wordSlotCount;

  static List<int?> moveWordInSlots(
    List<int?> slots, {
    required int fromSlot,
    required int toSlot,
  }) {
    final next = List<int?>.from(slots);
    if (fromSlot < 0 ||
        fromSlot >= next.length ||
        toSlot < 0 ||
        toSlot >= next.length ||
        fromSlot == toSlot) {
      return next;
    }

    final moved = next[fromSlot];
    if (moved == null) return next;

    if (next[toSlot] == null) {
      next[toSlot] = moved;
      next[fromSlot] = null;
      return next;
    }

    final start = fromSlot < toSlot ? fromSlot : toSlot;
    final end = fromSlot < toSlot ? toSlot : fromSlot;
    var allFilled = true;
    for (var i = start; i <= end; i++) {
      if (next[i] == null) {
        allFilled = false;
        break;
      }
    }

    if (allFilled) {
      next.removeAt(fromSlot);
      next.insert(toSlot, moved);
    } else {
      final target = next[toSlot];
      next[toSlot] = moved;
      next[fromSlot] = target;
    }

    return next;
  }
}
