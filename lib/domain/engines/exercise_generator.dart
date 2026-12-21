import 'dart:math';

import '../models/exercise_config.dart';
import '../models/exercise_model.dart';
import '../models/language_pack.dart';
import '../nlp/unicode_tokenizer.dart';

class ExerciseGenerationException implements Exception {
  const ExerciseGenerationException(this.message);
  final String message;

  @override
  String toString() => 'ExerciseGenerationException: $message';
}

class ExerciseGenerator {
  static const int maxSentenceOrderItems = 8;

  static final RegExp _pureLetterWord = RegExp(
    r'^[\p{L}\p{M}]+$',
    unicode: true,
  );

  static String _normalizeWord(String word) =>
      word.toLowerCase().replaceAll('’', "'");

  static ExercisePayload generate({
    required String text,
    required LanguagePack pack,
    required ExerciseConfig config,
    Random? random,
  }) {
    final rng = random ?? Random();
    return switch (config.type) {
      ExerciseType.articles ||
      ExerciseType.prepositions ||
      ExerciseType.conjunctions ||
      ExerciseType.auxiliaries =>
        _generateWordlistCloze(
          text: text,
          pack: pack,
          type: config.type,
          wordlistKey: config.type.wordlistKey!,
          inputMode: config.effectiveInputMode,
          density: config.density,
          random: rng,
        ),
      ExerciseType.missingWords => _generateMissingWordsCloze(
          text: text,
          pack: pack,
          density: config.density,
          random: rng,
        ),
      ExerciseType.cTest => _generateCTestCloze(
          text: text,
          pack: pack,
          density: config.density,
        ),
      ExerciseType.paragraphOrder => _generateParagraphOrder(
          text: text,
          random: rng,
        ),
      ExerciseType.sentenceOrder => _generateSentenceOrder(
          text: text,
          pack: pack,
          random: rng,
        ),
      ExerciseType.wordOrder => _generateWordOrder(
          text: text,
          pack: pack,
          random: rng,
        ),
    };
  }

  /// Estimates how many interactive items an exercise configuration will create
  /// for [text], returning `0` when the text does not support that exercise.
  static int previewItemCount({
    required String text,
    required LanguagePack pack,
    required ExerciseType type,
    required GapDensity density,
  }) {
    final wordlistKey = type.wordlistKey;
    if (wordlistKey != null) {
      final wordlist = pack.wordlistFor(wordlistKey);
      final tokens = UnicodeTokenizer.tokenize(text);
      final matchCount = tokens
          .where((t) => t.isWord && wordlist.contains(_normalizeWord(t.text)))
          .length;
      return _applyDensitySelection(
        List.generate(matchCount, (i) => i),
        density,
      ).length;
    }

    switch (type) {
      case ExerciseType.articles:
      case ExerciseType.prepositions:
      case ExerciseType.conjunctions:
      case ExerciseType.auxiliaries:
        return 0;

      case ExerciseType.missingWords:
        final tokens = UnicodeTokenizer.tokenize(text);
        final candidates = _collectMissingWordCandidateIndices(tokens);
        return _applyMissingWordDensity(candidates, density).length;

      case ExerciseType.cTest:
        final tokens = UnicodeTokenizer.tokenize(text);
        final candidates = _collectCTestCandidateIndices(text, tokens, pack);
        return _applyDensitySelection(candidates, density).length;

      case ExerciseType.paragraphOrder:
        final paragraphs = UnicodeTokenizer.splitParagraphs(text);
        return paragraphs.length >= 2 ? paragraphs.length : 0;

      case ExerciseType.sentenceOrder:
        final sentences = UnicodeTokenizer.splitSentences(
          text,
          abbreviations: pack.abbreviations,
        );
        return sentences.length >= 2
            ? min(sentences.length, maxSentenceOrderItems)
            : 0;

      case ExerciseType.wordOrder:
        final sentences = UnicodeTokenizer.splitSentences(
          text,
          abbreviations: pack.abbreviations,
        );
        return sentences
            .where((s) => UnicodeTokenizer.extractWords(s).length >= 2)
            .length;
    }
  }

  /// Picks a random exercise type from [enabledTypes] that can generate at
  /// least one item for [text], or returns `null` if none are eligible.
  static ExerciseType? pickRandomEligibleType({
    required String text,
    required LanguagePack pack,
    required List<ExerciseType> enabledTypes,
    required GapDensity density,
    Random? random,
  }) {
    final eligible = <ExerciseType>[];
    for (final type in enabledTypes) {
      final count = previewItemCount(
        text: text,
        pack: pack,
        type: type,
        density: density,
      );
      if (count > 0) {
        eligible.add(type);
      }
    }
    if (eligible.isEmpty) return null;
    final rng = random ?? Random();
    return eligible[rng.nextInt(eligible.length)];
  }

  static bool checkAnswer(
    String userInput,
    String expected, {
    bool caseSensitive = false,
  }) {
    final cleanUser = userInput.trim();
    final cleanExpected = expected.trim();
    if (caseSensitive) {
      return cleanUser == cleanExpected;
    }
    return cleanUser.toLowerCase() == cleanExpected.toLowerCase();
  }

  static bool checkBlankAnswer(
    String userInput,
    ClozeBlank blank, {
    bool caseSensitive = false,
  }) {
    if (checkAnswer(userInput, blank.expected, caseSensitive: caseSensitive)) {
      return true;
    }
    if (blank.visiblePrefix.isNotEmpty) {
      return checkAnswer(
        userInput,
        '${blank.visiblePrefix}${blank.expected}',
        caseSensitive: caseSensitive,
      );
    }
    return false;
  }

  static ClozeExercise _generateWordlistCloze({
    required String text,
    required LanguagePack pack,
    required ExerciseType type,
    required String wordlistKey,
    required ClozeInputMode inputMode,
    required GapDensity density,
    required Random random,
  }) {
    final wordlist = pack.wordlistFor(wordlistKey);
    final confusionGroups = pack.confusionGroupsFor(wordlistKey);
    final tokens = UnicodeTokenizer.tokenize(text);
    final matchingTokenIndices = <int>[];

    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (token.isWord && wordlist.contains(_normalizeWord(token.text))) {
        matchingTokenIndices.add(i);
      }
    }

    final selectedIndices = _applyDensitySelection(matchingTokenIndices, density);
    if (selectedIndices.isEmpty) {
      throw const ExerciseGenerationException(
        'Not enough matching words to create this exercise.',
      );
    }

    final blanks = <ClozeBlank>[];
    final wordListPool = wordlist.toList()..sort();

    for (var i = 0; i < selectedIndices.length; i++) {
      final tokenIdx = selectedIndices[i];
      final expected = tokens[tokenIdx].text;
      final choices = inputMode == ClozeInputMode.multipleChoice
          ? _buildMultipleChoiceOptions(
              expected: expected,
              pool: wordListPool,
              confusionGroups: confusionGroups,
              random: random,
            )
          : const <String>[];

      blanks.add(
        ClozeBlank(
          index: i,
          tokenIndex: tokenIdx,
          expected: expected,
          choices: choices,
          paragraphIndex: tokens[tokenIdx].paragraphIndex,
          sentenceContext: _extractSentenceContext(
            text,
            tokens,
            tokenIdx,
            abbreviations: pack.abbreviations,
          ),
        ),
      );
    }

    final bank = inputMode == ClozeInputMode.wordBank
        ? (blanks.map((b) => b.expected).toList()..shuffle(random))
        : const <String>[];

    return ClozeExercise(
      type: type,
      inputMode: inputMode,
      originalText: text,
      tokens: tokens,
      blanks: blanks,
      wordBank: bank,
    );
  }

  static ClozeExercise _generateMissingWordsCloze({
    required String text,
    required LanguagePack pack,
    required GapDensity density,
    required Random random,
  }) {
    final tokens = UnicodeTokenizer.tokenize(text);
    final candidates = _collectMissingWordCandidateIndices(tokens);
    final selected = _applyMissingWordDensity(candidates, density);

    if (selected.isEmpty) {
      throw const ExerciseGenerationException(
        'Not enough unique words to create a Missing Words exercise.',
      );
    }

    final blanks = <ClozeBlank>[];
    for (var i = 0; i < selected.length; i++) {
      final tokenIdx = selected[i];
      blanks.add(
        ClozeBlank(
          index: i,
          tokenIndex: tokenIdx,
          expected: tokens[tokenIdx].text,
          choices: const [],
          paragraphIndex: tokens[tokenIdx].paragraphIndex,
          sentenceContext: _extractSentenceContext(
            text,
            tokens,
            tokenIdx,
            abbreviations: pack.abbreviations,
          ),
        ),
      );
    }

    final bank = blanks.map((b) => b.expected).toList()..shuffle(random);
    return ClozeExercise(
      type: ExerciseType.missingWords,
      inputMode: ClozeInputMode.wordBank,
      originalText: text,
      tokens: tokens,
      blanks: blanks,
      wordBank: bank,
    );
  }

  static List<int> _collectMissingWordCandidateIndices(List<TextToken> tokens) {
    final seenLower = <String>{};
    final result = <int>[];
    var wordGapCounter = 0;

    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (!token.isWord) continue;
      final lower = token.text.toLowerCase();
      if (token.text.length >= 5 &&
          wordGapCounter >= 3 &&
          !seenLower.contains(lower)) {
        seenLower.add(lower);
        result.add(i);
        wordGapCounter = 0;
      } else {
        wordGapCounter++;
      }
    }
    return result;
  }

  static List<int> _applyMissingWordDensity(
    List<int> candidates,
    GapDensity density,
  ) {
    if (candidates.isEmpty) return const [];
    return switch (density) {
      GapDensity.light => _sampleEvenly(candidates, maxCount: 8),
      GapDensity.standard => _sampleEvenly(candidates, maxCount: 16),
      GapDensity.full => candidates,
    };
  }

  static List<int> _applyDensitySelection(
    List<int> indices,
    GapDensity density,
  ) {
    if (indices.isEmpty) return const [];
    return switch (density) {
      GapDensity.light => _sampleEvenly(indices, maxCount: 10),
      GapDensity.standard => _sampleEvenly(indices, maxCount: 20),
      GapDensity.full => indices,
    };
  }

  static List<int> _sampleEvenly(List<int> items, {required int maxCount}) {
    if (items.length <= maxCount) return List<int>.from(items);
    final result = <int>[];
    final step = items.length / maxCount;
    for (var i = 0; i < maxCount; i++) {
      final idx = (i * step).floor().clamp(0, items.length - 1);
      if (result.isEmpty || result.last != items[idx]) {
        result.add(items[idx]);
      }
    }
    return result;
  }

  static ClozeExercise _generateCTestCloze({
    required String text,
    required LanguagePack pack,
    required GapDensity density,
  }) {
    final tokens = UnicodeTokenizer.tokenize(text);
    final candidates = _collectCTestCandidateIndices(text, tokens, pack);
    final selected = _applyDensitySelection(candidates, density);

    if (selected.isEmpty) {
      throw const ExerciseGenerationException(
        'Not enough eligible words to create a C-Test exercise.',
      );
    }

    final blanks = <ClozeBlank>[];
    for (var i = 0; i < selected.length; i++) {
      final tokenIdx = selected[i];
      final word = tokens[tokenIdx].text;
      final runes = word.runes.toList();
      final prefixLen = runes.length ~/ 2;
      final prefix = String.fromCharCodes(runes.sublist(0, prefixLen));
      final suffix = String.fromCharCodes(runes.sublist(prefixLen));
      blanks.add(
        ClozeBlank(
          index: i,
          tokenIndex: tokenIdx,
          expected: suffix,
          choices: const [],
          paragraphIndex: tokens[tokenIdx].paragraphIndex,
          sentenceContext: _extractSentenceContext(
            text,
            tokens,
            tokenIdx,
            visiblePrefix: prefix,
            abbreviations: pack.abbreviations,
          ),
          visiblePrefix: prefix,
        ),
      );
    }

    return ClozeExercise(
      type: ExerciseType.cTest,
      inputMode: ClozeInputMode.typeIn,
      originalText: text,
      tokens: tokens,
      blanks: blanks,
      wordBank: const [],
    );
  }

  static List<int> _collectCTestCandidateIndices(
    String text,
    List<TextToken> tokens,
    LanguagePack pack,
  ) {
    final sentences = UnicodeTokenizer.splitSentences(
      text,
      abbreviations: pack.abbreviations,
    );
    final skipWords = sentences.length >= 2
        ? UnicodeTokenizer.extractWords(sentences.first).length
        : 2;

    var candidates = _scanCTestCandidates(tokens, skipWordCount: skipWords);
    if (candidates.isEmpty && skipWords > 2) {
      candidates = _scanCTestCandidates(tokens, skipWordCount: 2);
    }
    return candidates;
  }

  static List<int> _scanCTestCandidates(
    List<TextToken> tokens, {
    required int skipWordCount,
  }) {
    final candidates = <int>[];
    var wordCount = 0;
    var eligibleCount = 0;

    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (!token.isWord) continue;
      if (wordCount < skipWordCount) {
        wordCount++;
        continue;
      }
      wordCount++;

      if (_pureLetterWord.hasMatch(token.text) && token.text.runes.length >= 4) {
        if (eligibleCount.isEven) {
          candidates.add(i);
        }
        eligibleCount++;
      }
    }

    return candidates;
  }

  static List<String> _buildMultipleChoiceOptions({
    required String expected,
    required List<String> pool,
    List<List<String>> confusionGroups = const [],
    required Random random,
  }) {
    final isCapitalized = _startsWithUpperCase(expected);
    final expectedNorm = _normalizeWord(expected);

    final groupMatches = <String>[];
    for (final group in confusionGroups) {
      if (group.any((w) => _normalizeWord(w) == expectedNorm)) {
        for (final candidate in group) {
          if (_normalizeWord(candidate) != expectedNorm &&
              !groupMatches.contains(candidate)) {
            groupMatches.add(candidate);
          }
        }
      }
    }
    groupMatches.shuffle(random);

    final fallbackPool = pool
        .where((w) => _normalizeWord(w) != expectedNorm)
        .toList()
      ..shuffle(random);

    final options = <String>[expected];
    final seenNormalized = <String>{expectedNorm};

    for (final raw in [...groupMatches, ...fallbackPool]) {
      if (options.length >= 4) break;
      final norm = _normalizeWord(raw);
      if (seenNormalized.contains(norm)) continue;
      seenNormalized.add(norm);
      final formatted = isCapitalized ? _capitalizeFirst(raw) : raw;
      options.add(formatted);
    }

    options.shuffle(random);
    return options;
  }

  static bool _startsWithUpperCase(String value) {
    if (value.isEmpty) return false;
    final first = value[0];
    return first == first.toUpperCase() && first != first.toLowerCase();
  }

  static String _capitalizeFirst(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  static String _extractSentenceContext(
    String text,
    List<TextToken> tokens,
    int tokenIdx, {
    String visiblePrefix = '',
    List<String> abbreviations = const [],
  }) {
    if (tokenIdx >= 0 && tokenIdx < tokens.length && text.isNotEmpty) {
      final token = tokens[tokenIdx];
      final sentenceRanges = UnicodeTokenizer.splitSentencesWithOffsets(
        text,
        abbreviations: abbreviations,
      );
      for (final range in sentenceRanges) {
        if (token.start >= range.start && token.end <= range.end) {
          final before =
              text.substring(range.start, token.start).replaceAll('\n', ' ');
          final after =
              text.substring(token.end, range.end).replaceAll('\n', ' ');
          return '$before${visiblePrefix}_____$after'.trim();
        }
      }
    }

    const startIdxOffset = 7;
    const endIdxOffset = 7;
    final start = max(0, tokenIdx - startIdxOffset);
    final end = min(tokens.length, tokenIdx + endIdxOffset + 1);
    final buffer = StringBuffer();
    for (var i = start; i < end; i++) {
      if (i == tokenIdx) {
        buffer.write('${visiblePrefix}_____');
      } else {
        buffer.write(tokens[i].text.replaceAll('\n', ' '));
      }
    }
    final snippet = buffer.toString().trim();
    return '${start > 0 ? '…' : ''}$snippet${end < tokens.length ? '…' : ''}';
  }

  static ParagraphOrderExercise _generateParagraphOrder({
    required String text,
    required Random random,
  }) {
    final paragraphs = UnicodeTokenizer.splitParagraphs(text);
    if (paragraphs.length < 2) {
      throw const ExerciseGenerationException(
        'Paragraph Sequence requires at least 2 paragraphs.',
      );
    }

    final indices = _shuffledNonIdentityIndices(paragraphs.length, random);

    return ParagraphOrderExercise(
      originalParagraphs: paragraphs,
      shuffledOrder: indices,
    );
  }

  static SentenceOrderExercise _generateSentenceOrder({
    required String text,
    required LanguagePack pack,
    required Random random,
  }) {
    final sentences = UnicodeTokenizer.splitSentences(
      text,
      abbreviations: pack.abbreviations,
    );
    if (sentences.length < 2) {
      throw const ExerciseGenerationException(
        'Sentence Order requires at least 2 sentences.',
      );
    }

    final selected = sentences.length <= maxSentenceOrderItems
        ? sentences
        : sentences.sublist(0, maxSentenceOrderItems);
    final indices = _shuffledNonIdentityIndices(selected.length, random);

    return SentenceOrderExercise(
      originalSentences: selected,
      shuffledOrder: indices,
    );
  }

  static List<int> _shuffledNonIdentityIndices(int length, Random random) {
    final indices = List<int>.generate(length, (i) => i);
    var attempts = 0;
    do {
      indices.shuffle(random);
      attempts++;
    } while (_isIdentityOrder(indices) && attempts < 10);

    // Guarantee non-identity order even if RNG happened to match.
    if (_isIdentityOrder(indices)) {
      final first = indices.removeAt(0);
      indices.add(first);
    }
    return indices;
  }

  static bool _isIdentityOrder(List<int> list) {
    for (var i = 0; i < list.length; i++) {
      if (list[i] != i) return false;
    }
    return true;
  }

  static WordOrderExercise _generateWordOrder({
    required String text,
    required LanguagePack pack,
    required Random random,
  }) {
    final rawSentences = UnicodeTokenizer.splitSentences(
      text,
      abbreviations: pack.abbreviations,
    );
    final sentences = <WordOrderSentence>[];

    for (final raw in rawSentences) {
      final words = UnicodeTokenizer.extractWords(raw);
      if (words.length < 2) continue;
      final shuffled = List<String>.from(words);
      var attempts = 0;
      do {
        shuffled.shuffle(random);
        attempts++;
      } while (_listEquals(shuffled, words) && attempts < 10);

      if (_listEquals(shuffled, words)) {
        final first = shuffled.removeAt(0);
        shuffled.add(first);
      }

      sentences.add(
        WordOrderSentence(
          index: sentences.length,
          originalSentence: raw,
          expectedWords: words,
          shuffledWords: shuffled,
        ),
      );
    }

    if (sentences.isEmpty) {
      throw const ExerciseGenerationException(
        'Word Order requires at least one multi-word sentence.',
      );
    }

    return WordOrderExercise(sentences: sentences);
  }

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
