import '../models/exercise_model.dart';
import 'exercise_generator.dart';

class ClozeHintHelper {
  static final RegExp _letterOrDigitRegex = RegExp(
    r'[\p{L}\p{N}]',
    unicode: true,
  );

  /// Builds a non-solving clue for [expected] by revealing only the first
  /// letter/digit rune for multi-character words and masking the rest with `_`.
  /// Non-letter punctuation such as hyphens or apostrophes is preserved.
  static String buildMaskedClue(String expected) {
    final totalLetters = _letterOrDigitRegex.allMatches(expected).length;
    final revealCount = totalLetters <= 1 ? 0 : 1;

    final buffer = StringBuffer();
    var revealed = 0;
    for (final rune in expected.runes) {
      final ch = String.fromCharCode(rune);
      if (!_letterOrDigitRegex.hasMatch(ch)) {
        buffer.write(ch);
      } else if (revealed < revealCount) {
        buffer.write(ch);
        revealed++;
      } else {
        buffer.write('_');
      }
    }
    return buffer.toString();
  }

  /// Deterministically eliminates distractor choices so at most two choices
  /// (the expected answer and one distractor) remain active.
  /// Returns an empty set when fewer than two wrong choices exist.
  static Set<int> eliminatedChoiceIndices({
    required ClozeBlank blank,
    required bool caseSensitive,
  }) {
    final wrongIndices = <int>[];
    for (var i = 0; i < blank.choices.length; i++) {
      final isMatch = ExerciseGenerator.checkAnswer(
        blank.choices[i],
        blank.expected,
        caseSensitive: caseSensitive,
      );
      if (!isMatch) {
        wrongIndices.add(i);
      }
    }
    if (wrongIndices.length < 2) {
      return const <int>{};
    }

    final keptWrongIdx = wrongIndices[blank.index % wrongIndices.length];
    return {
      for (final idx in wrongIndices)
        if (idx != keptWrongIdx) idx,
    };
  }

  /// Returns whether a word-bank [candidate] matches the progressive hint clue
  /// for [expected] (same starting letter/digit, case-insensitive; or single
  /// letter/digit when [expected] has only one).
  static bool matchesWordBankHint({
    required String candidate,
    required String expected,
  }) {
    final cleanCandidate = candidate.trim();
    final cleanExpected = expected.trim();
    if (cleanCandidate.isEmpty || cleanExpected.isEmpty) {
      return false;
    }

    final expectedLetters = _extractLetterOrDigitRunes(cleanExpected);
    final candidateLetters = _extractLetterOrDigitRunes(cleanCandidate);
    if (expectedLetters.isEmpty || candidateLetters.isEmpty) {
      return false;
    }
    if (expectedLetters.length <= 1) {
      return candidateLetters.length == 1;
    }
    return candidateLetters.first.toLowerCase() ==
        expectedLetters.first.toLowerCase();
  }

  static List<String> _extractLetterOrDigitRunes(String value) {
    final result = <String>[];
    for (final rune in value.runes) {
      final ch = String.fromCharCode(rune);
      if (_letterOrDigitRegex.hasMatch(ch)) {
        result.add(ch);
      }
    }
    return result;
  }
}
