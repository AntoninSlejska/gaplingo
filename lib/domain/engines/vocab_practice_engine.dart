import 'dart:math' as math;

import 'vocab_scheduler.dart';

enum VocabPracticeMode { flashcards, multipleChoice, typeIn }

enum VocabPracticeDirection { wordToDefinition, definitionToWord }

enum VocabPracticeScope { dueOnly, allWords, favoritesOnly, learningOnly }

class VocabPracticeConfig {
  const VocabPracticeConfig({
    required this.languageCode,
    this.mode = VocabPracticeMode.flashcards,
    this.direction = VocabPracticeDirection.wordToDefinition,
    this.scope = VocabPracticeScope.dueOnly,
    this.maxItems,
    this.caseSensitive = false,
    this.fixedWordIds,
  });

  final String languageCode;
  final VocabPracticeMode mode;
  final VocabPracticeDirection direction;
  final VocabPracticeScope scope;
  final int? maxItems;
  final bool caseSensitive;
  final List<int>? fixedWordIds;

  VocabPracticeConfig copyWith({
    String? languageCode,
    VocabPracticeMode? mode,
    VocabPracticeDirection? direction,
    VocabPracticeScope? scope,
    int? maxItems,
    bool clearMaxItems = false,
    bool? caseSensitive,
    List<int>? fixedWordIds,
    bool clearFixedWordIds = false,
  }) {
    return VocabPracticeConfig(
      languageCode: languageCode ?? this.languageCode,
      mode: mode ?? this.mode,
      direction: direction ?? this.direction,
      scope: scope ?? this.scope,
      maxItems: clearMaxItems ? null : (maxItems ?? this.maxItems),
      caseSensitive: caseSensitive ?? this.caseSensitive,
      fixedWordIds:
          clearFixedWordIds ? null : (fixedWordIds ?? this.fixedWordIds),
    );
  }
}

class VocabPracticeCard {
  const VocabPracticeCard({
    required this.wordId,
    required this.headword,
    required this.normalizedWord,
    required this.languageCode,
    required this.primaryDefinition,
    required this.reviewState,
    required this.createdAt,
    this.partOfSpeech,
    this.ipa,
    this.personalNote,
    this.exampleSentence,
    this.audioUrls = const [],
    this.isFavorite = false,
  });

  final int wordId;
  final String headword;
  final String normalizedWord;
  final String languageCode;
  final String? partOfSpeech;
  final String? ipa;
  final String primaryDefinition;
  final String? personalNote;
  final String? exampleSentence;
  final List<String> audioUrls;
  final bool isFavorite;
  final VocabReviewState reviewState;
  final DateTime createdAt;

  bool get hasAudio => audioUrls.isNotEmpty;
}

class VocabPracticeQuestion {
  const VocabPracticeQuestion({
    required this.card,
    required this.prompt,
    required this.expectedAnswer,
    this.choices = const [],
    this.maskedExample,
  });

  final VocabPracticeCard card;
  final String prompt;
  final String expectedAnswer;
  final List<String> choices;
  final String? maskedExample;
}

class VocabPracticeEngine {
  static final RegExp _multiWhitespaceRegex = RegExp(r'\s+');
  static final RegExp _letterOrDigitRegex = RegExp(r'[\p{L}\p{N}]', unicode: true);

  static List<VocabPracticeCard> filterAndPrioritize(
    List<VocabPracticeCard> all, {
    required VocabPracticeScope scope,
    DateTime? now,
    int? maxItems,
    List<int>? fixedWordIds,
  }) {
    if (fixedWordIds != null) {
      final byId = {for (final card in all) card.wordId: card};
      final ordered = <VocabPracticeCard>[];
      final seen = <int>{};
      for (final id in fixedWordIds) {
        final card = byId[id];
        if (card != null && seen.add(id)) {
          ordered.add(card);
        }
      }
      if (maxItems != null && maxItems > 0 && ordered.length > maxItems) {
        return ordered.sublist(0, maxItems);
      }
      return ordered;
    }

    final current = now ?? DateTime.now();
    final filtered = all.where((card) {
      return switch (scope) {
        VocabPracticeScope.dueOnly => card.reviewState.isDue(current),
        VocabPracticeScope.favoritesOnly => card.isFavorite,
        VocabPracticeScope.learningOnly =>
          card.reviewState.mastery != VocabMastery.mastered,
        VocabPracticeScope.allWords => true,
      };
    }).toList();

    filtered.sort((a, b) {
      final aDue = a.reviewState.isDue(current);
      final bDue = b.reviewState.isDue(current);
      if (aDue != bDue) {
        return aDue ? -1 : 1;
      }

      final aNext = a.reviewState.nextReviewAt;
      final bNext = b.reviewState.nextReviewAt;
      if (aDue && bDue) {
        if (aNext != null && bNext != null) {
          final cmp = aNext.compareTo(bNext);
          if (cmp != 0) return cmp;
        } else if (aNext != null || bNext != null) {
          // Overdue scheduled items come before never-reviewed items.
          return aNext != null ? -1 : 1;
        }
      } else if (aNext != null && bNext != null) {
        final cmp = aNext.compareTo(bNext);
        if (cmp != 0) return cmp;
      }

      final createdCmp = b.createdAt.compareTo(a.createdAt);
      if (createdCmp != 0) return createdCmp;
      return b.wordId.compareTo(a.wordId);
    });

    if (maxItems != null && maxItems > 0 && filtered.length > maxItems) {
      return filtered.sublist(0, maxItems);
    }
    return filtered;
  }

  static List<VocabPracticeQuestion> buildQuestions({
    required List<VocabPracticeCard> selected,
    required List<VocabPracticeCard> distractorPool,
    required VocabPracticeConfig config,
    math.Random? random,
  }) {
    final rng = random ?? math.Random();
    final effectiveDirection = config.mode == VocabPracticeMode.typeIn
        ? VocabPracticeDirection.definitionToWord
        : config.direction;

    return selected.map((card) {
      final isWordToDef =
          effectiveDirection == VocabPracticeDirection.wordToDefinition;
      final prompt = isWordToDef ? card.headword : card.primaryDefinition;
      final expected = isWordToDef ? card.primaryDefinition : card.headword;

      var choices = const <String>[];
      if (config.mode == VocabPracticeMode.multipleChoice) {
        final seenLower = <String>{expected.trim().toLowerCase()};
        final candidates = <String>[];
        for (final other in distractorPool) {
          if (other.wordId == card.wordId) continue;
          final answer = isWordToDef ? other.primaryDefinition : other.headword;
          final trimmed = answer.trim();
          if (trimmed.isEmpty) continue;
          if (seenLower.add(trimmed.toLowerCase())) {
            candidates.add(trimmed);
          }
        }
        candidates.shuffle(rng);
        choices = [expected, ...candidates.take(3)]..shuffle(rng);
      }

      String? maskedExample;
      if (config.mode == VocabPracticeMode.typeIn) {
        maskedExample = maskHeadwordInExample(
          example: card.exampleSentence,
          headword: card.headword,
        );
      }

      return VocabPracticeQuestion(
        card: card,
        prompt: prompt,
        expectedAnswer: expected,
        choices: choices,
        maskedExample: maskedExample,
      );
    }).toList();
  }

  static String? maskHeadwordInExample({
    required String? example,
    required String headword,
  }) {
    final cleanExample = example?.trim();
    final cleanHeadword = headword.trim();
    if (cleanExample == null || cleanExample.isEmpty || cleanHeadword.isEmpty) {
      return null;
    }

    final escaped = RegExp.escape(cleanHeadword);
    final pattern = RegExp(
      '(?<![\\p{L}\\p{M}])$escaped(?![\\p{L}\\p{M}])',
      caseSensitive: false,
      unicode: true,
    );
    if (!pattern.hasMatch(cleanExample)) {
      return cleanExample;
    }
    return cleanExample.replaceAll(pattern, '____');
  }

  static String _normalizeAnswer(String input, {required bool caseSensitive}) {
    final collapsed = input.trim().replaceAll(_multiWhitespaceRegex, ' ');
    return caseSensitive ? collapsed : collapsed.toLowerCase();
  }

  static bool checkTypedAnswer(
    String userInput,
    String expected, {
    bool caseSensitive = false,
  }) {
    return _normalizeAnswer(userInput, caseSensitive: caseSensitive) ==
        _normalizeAnswer(expected, caseSensitive: caseSensitive);
  }

  static String buildHintText(String expected, int revealedChars) {
    final buffer = StringBuffer();
    var revealed = 0;
    for (final rune in expected.runes) {
      final ch = String.fromCharCode(rune);
      if (!_letterOrDigitRegex.hasMatch(ch)) {
        buffer.write(ch);
      } else if (revealed < revealedChars) {
        buffer.write(ch);
        revealed++;
      } else {
        buffer.write('_');
      }
    }
    return buffer.toString();
  }
}
