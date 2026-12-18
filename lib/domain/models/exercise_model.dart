import 'dart:convert';

import 'exercise_config.dart';

class TextToken {
  const TextToken({
    required this.text,
    required this.isWord,
    required this.start,
    required this.end,
    required this.paragraphIndex,
  });

  factory TextToken.fromJson(Map<String, dynamic> json) {
    return TextToken(
      text: json['t'] as String,
      isWord: json['w'] as bool,
      start: json['s'] as int,
      end: json['e'] as int,
      paragraphIndex: json['p'] as int,
    );
  }

  final String text;
  final bool isWord;
  final int start;
  final int end;
  final int paragraphIndex;

  Map<String, dynamic> toJson() => {
        't': text,
        'w': isWord,
        's': start,
        'e': end,
        'p': paragraphIndex,
      };
}

class ClozeBlank {
  const ClozeBlank({
    required this.index,
    required this.tokenIndex,
    required this.expected,
    required this.choices,
    required this.paragraphIndex,
    required this.sentenceContext,
    this.visiblePrefix = '',
  });

  factory ClozeBlank.fromJson(Map<String, dynamic> json) {
    return ClozeBlank(
      index: json['i'] as int,
      tokenIndex: json['ti'] as int,
      expected: json['ex'] as String,
      choices: (json['ch'] as List<dynamic>? ?? const []).cast<String>(),
      paragraphIndex: json['p'] as int,
      sentenceContext: json['sc'] as String? ?? '',
      visiblePrefix: json['vp'] as String? ?? '',
    );
  }

  final int index;
  final int tokenIndex;
  final String expected;
  final List<String> choices;
  final int paragraphIndex;
  final String sentenceContext;
  final String visiblePrefix;

  Map<String, dynamic> toJson() => {
        'i': index,
        'ti': tokenIndex,
        'ex': expected,
        'ch': choices,
        'p': paragraphIndex,
        'sc': sentenceContext,
        if (visiblePrefix.isNotEmpty) 'vp': visiblePrefix,
      };
}

class WordOrderSentence {
  const WordOrderSentence({
    required this.index,
    required this.originalSentence,
    required this.expectedWords,
    required this.shuffledWords,
  });

  factory WordOrderSentence.fromJson(Map<String, dynamic> json) {
    return WordOrderSentence(
      index: json['i'] as int,
      originalSentence: json['orig'] as String,
      expectedWords: (json['exp'] as List<dynamic>).cast<String>(),
      shuffledWords: (json['shuf'] as List<dynamic>).cast<String>(),
    );
  }

  final int index;
  final String originalSentence;
  final List<String> expectedWords;
  final List<String> shuffledWords;

  Map<String, dynamic> toJson() => {
        'i': index,
        'orig': originalSentence,
        'exp': expectedWords,
        'shuf': shuffledWords,
      };
}

sealed class ExercisePayload {
  const ExercisePayload();

  ExerciseType get type;
  int get itemCount;
  String toJsonString();

  static ExercisePayload fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final kind = map['kind'] as String;
    return switch (kind) {
      'cloze' => ClozeExercise.fromJson(map),
      'paragraphOrder' => ParagraphOrderExercise.fromJson(map),
      'sentenceOrder' => SentenceOrderExercise.fromJson(map),
      'wordOrder' => WordOrderExercise.fromJson(map),
      _ => throw FormatException('Unknown exercise payload kind: $kind'),
    };
  }
}

class ClozeExercise extends ExercisePayload {
  const ClozeExercise({
    required this.type,
    required this.inputMode,
    required this.originalText,
    required this.tokens,
    required this.blanks,
    required this.wordBank,
  });

  factory ClozeExercise.fromJson(Map<String, dynamic> json) {
    return ClozeExercise(
      type: ExerciseType.fromName(json['type'] as String?),
      inputMode: ClozeInputMode.fromName(json['inputMode'] as String?),
      originalText: json['originalText'] as String,
      tokens: (json['tokens'] as List<dynamic>)
          .map((e) => TextToken.fromJson(e as Map<String, dynamic>))
          .toList(),
      blanks: (json['blanks'] as List<dynamic>)
          .map((e) => ClozeBlank.fromJson(e as Map<String, dynamic>))
          .toList(),
      wordBank: (json['wordBank'] as List<dynamic>).cast<String>(),
    );
  }

  @override
  final ExerciseType type;
  final ClozeInputMode inputMode;
  final String originalText;
  final List<TextToken> tokens;
  final List<ClozeBlank> blanks;
  final List<String> wordBank;

  @override
  int get itemCount => blanks.length;

  @override
  String toJsonString() => jsonEncode({
        'kind': 'cloze',
        'type': type.name,
        'inputMode': inputMode.name,
        'originalText': originalText,
        'tokens': tokens.map((t) => t.toJson()).toList(),
        'blanks': blanks.map((b) => b.toJson()).toList(),
        'wordBank': wordBank,
      });
}

class ParagraphOrderExercise extends ExercisePayload {
  const ParagraphOrderExercise({
    required this.originalParagraphs,
    required this.shuffledOrder,
  });

  factory ParagraphOrderExercise.fromJson(Map<String, dynamic> json) {
    return ParagraphOrderExercise(
      originalParagraphs:
          (json['originalParagraphs'] as List<dynamic>).cast<String>(),
      shuffledOrder: (json['shuffledOrder'] as List<dynamic>).cast<int>(),
    );
  }

  final List<String> originalParagraphs;
  final List<int> shuffledOrder;

  @override
  ExerciseType get type => ExerciseType.paragraphOrder;

  @override
  int get itemCount => originalParagraphs.length;

  @override
  String toJsonString() => jsonEncode({
        'kind': 'paragraphOrder',
        'originalParagraphs': originalParagraphs,
        'shuffledOrder': shuffledOrder,
      });
}

class SentenceOrderExercise extends ExercisePayload {
  const SentenceOrderExercise({
    required this.originalSentences,
    required this.shuffledOrder,
  });

  factory SentenceOrderExercise.fromJson(Map<String, dynamic> json) {
    return SentenceOrderExercise(
      originalSentences:
          (json['originalSentences'] as List<dynamic>).cast<String>(),
      shuffledOrder: (json['shuffledOrder'] as List<dynamic>).cast<int>(),
    );
  }

  final List<String> originalSentences;
  final List<int> shuffledOrder;

  @override
  ExerciseType get type => ExerciseType.sentenceOrder;

  @override
  int get itemCount => originalSentences.length;

  @override
  String toJsonString() => jsonEncode({
        'kind': 'sentenceOrder',
        'originalSentences': originalSentences,
        'shuffledOrder': shuffledOrder,
      });
}

class WordOrderExercise extends ExercisePayload {
  const WordOrderExercise({
    required this.sentences,
  });

  factory WordOrderExercise.fromJson(Map<String, dynamic> json) {
    return WordOrderExercise(
      sentences: (json['sentences'] as List<dynamic>)
          .map((e) => WordOrderSentence.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<WordOrderSentence> sentences;

  @override
  ExerciseType get type => ExerciseType.wordOrder;

  @override
  int get itemCount => sentences.length;

  @override
  String toJsonString() => jsonEncode({
        'kind': 'wordOrder',
        'sentences': sentences.map((s) => s.toJson()).toList(),
      });
}
