import '../engines/exercise_generator.dart';
import '../nlp/unicode_tokenizer.dart';
import 'exercise_model.dart';

class ClozeMistakeSentence {
  const ClozeMistakeSentence({
    required this.beforeText,
    required this.targetText,
    required this.afterText,
    this.visiblePrefix = '',
  });

  final String beforeText;
  final String visiblePrefix;
  final String targetText;
  final String afterText;

  String get fullSentence => '$beforeText$visiblePrefix$targetText$afterText';
}

class WordOrderMistakeReview {
  const WordOrderMistakeReview({
    required this.originalSentence,
    required this.expectedWords,
    required this.userWords,
    required this.mismatchedIndices,
  });

  final String originalSentence;
  final List<String> expectedWords;
  final List<String> userWords;
  final Set<int> mismatchedIndices;
}

class MistakeReviewResolver {
  static ExercisePayload? tryParsePayload(String snapshotJson) {
    if (snapshotJson.trim().isEmpty) return null;
    try {
      return ExercisePayload.fromJsonString(snapshotJson);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } catch (_) {
      return null;
    }
  }

  static ClozeMistakeSentence? resolveClozeSentence(
    ClozeExercise exercise,
    int itemIndex, {
    List<String> abbreviations = const [],
  }) {
    ClozeBlank? blank;
    for (final candidate in exercise.blanks) {
      if (candidate.index == itemIndex) {
        blank = candidate;
        break;
      }
    }
    if (blank == null) return null;

    if (blank.tokenIndex >= 0 &&
        blank.tokenIndex < exercise.tokens.length &&
        exercise.originalText.isNotEmpty) {
      final token = exercise.tokens[blank.tokenIndex];
      final text = exercise.originalText;
      if (token.start >= 0 &&
          token.end <= text.length &&
          token.start <= token.end) {
        final sentenceRange = _findContainingRange(
          UnicodeTokenizer.splitSentencesWithOffsets(
            text,
            abbreviations: abbreviations,
          ),
          token.start,
          token.end,
        ) ??
            _findContainingRange(
              UnicodeTokenizer.splitParagraphsWithOffsets(text),
              token.start,
              token.end,
            );

        if (sentenceRange != null) {
          final prefix = blank.visiblePrefix;
          final tokenText = text.substring(token.start, token.end);
          final targetText = prefix.isNotEmpty &&
                  tokenText.toLowerCase().startsWith(prefix.toLowerCase()) &&
                  tokenText.length >= prefix.length
              ? tokenText.substring(prefix.length)
              : blank.expected;
          return ClozeMistakeSentence(
            beforeText: text
                .substring(sentenceRange.start, token.start)
                .replaceAll(RegExp(r'\s*\n\s*'), ' '),
            visiblePrefix: prefix,
            targetText: targetText,
            afterText: text
                .substring(token.end, sentenceRange.end)
                .replaceAll(RegExp(r'\s*\n\s*'), ' '),
          );
        }
      }
    }

    final context = blank.sentenceContext;
    if (context.isEmpty) return null;
    final marker = '${blank.visiblePrefix}_____';
    final markerIdx = context.indexOf(marker);
    if (markerIdx != -1) {
      return ClozeMistakeSentence(
        beforeText: context.substring(0, markerIdx),
        visiblePrefix: blank.visiblePrefix,
        targetText: blank.expected,
        afterText: context.substring(markerIdx + marker.length),
      );
    }

    final genericIdx = context.indexOf('_____');
    if (genericIdx != -1) {
      return ClozeMistakeSentence(
        beforeText: context.substring(0, genericIdx),
        visiblePrefix: blank.visiblePrefix,
        targetText: blank.expected,
        afterText: context.substring(genericIdx + 5),
      );
    }

    return null;
  }

  static ({int start, int end})? _findContainingRange(
    List<({int start, int end})> ranges,
    int start,
    int end,
  ) {
    for (final range in ranges) {
      if (start >= range.start && end <= range.end) {
        return range;
      }
    }
    return null;
  }

  static WordOrderMistakeReview? resolveWordOrderReview(
    WordOrderExercise exercise,
    int itemIndex,
    String userAnswer,
  ) {
    WordOrderSentence? sentence;
    for (final candidate in exercise.sentences) {
      if (candidate.index == itemIndex) {
        sentence = candidate;
        break;
      }
    }
    if (sentence == null) return null;

    final userWords = userAnswer.trim().isEmpty
        ? const <String>[]
        : userAnswer.trim().split(RegExp(r'\s+'));
    final mismatched = <int>{};
    for (var i = 0; i < sentence.expectedWords.length; i++) {
      if (i >= userWords.length ||
          userWords[i].toLowerCase() !=
              sentence.expectedWords[i].toLowerCase()) {
        mismatched.add(i);
      }
    }

    return WordOrderMistakeReview(
      originalSentence: sentence.originalSentence,
      expectedWords: sentence.expectedWords,
      userWords: userWords,
      mismatchedIndices: mismatched,
    );
  }

  static bool hasDistinctWrongAnswer({
    required String expectedAnswer,
    required String userAnswer,
    required bool isCorrect,
  }) {
    final trimmedUser = userAnswer.trim();
    if (trimmedUser.isEmpty) return true;
    if (!isCorrect) return true;
    return trimmedUser != expectedAnswer.trim();
  }

  static String formatClozeAnswerReport({
    required String rawAnswer,
    required ClozeBlank blank,
    required bool caseSensitive,
  }) {
    final trimmed = rawAnswer.trim();
    if (blank.visiblePrefix.isEmpty || trimmed.isEmpty) {
      return trimmed;
    }
    final expectedReport = '${blank.visiblePrefix}${blank.expected}';
    if (ExerciseGenerator.checkAnswer(
      trimmed,
      expectedReport,
      caseSensitive: caseSensitive,
    )) {
      return trimmed;
    }
    if (ExerciseGenerator.checkAnswer(
      trimmed,
      blank.expected,
      caseSensitive: caseSensitive,
    )) {
      return '${blank.visiblePrefix}$trimmed';
    }
    final prefixLower = blank.visiblePrefix.toLowerCase();
    final trimmedLower = trimmed.toLowerCase();
    if (trimmedLower.startsWith(prefixLower) &&
        trimmed.length > blank.visiblePrefix.length) {
      return trimmed;
    }
    return '${blank.visiblePrefix}$trimmed';
  }
}
