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
  static ExercisePayload generate({
    required String text,
    required LanguagePack pack,
    required ExerciseConfig config,
    Random? random,
  }) {
    final rng = random ?? Random();
    return switch (config.type) {
      ExerciseType.articles => _generateWordlistCloze(
          text: text,
          pack: pack,
          type: ExerciseType.articles,
          wordlistKey: 'articles',
          inputMode: config.effectiveInputMode,
          density: config.density,
          random: rng,
        ),
      ExerciseType.prepositions => _generateWordlistCloze(
          text: text,
          pack: pack,
          type: ExerciseType.prepositions,
          wordlistKey: 'prepositions',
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
      ExerciseType.paragraphOrder => _generateParagraphOrder(
          text: text,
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
    switch (type) {
      case ExerciseType.articles:
      case ExerciseType.prepositions:
        final key = type == ExerciseType.articles ? 'articles' : 'prepositions';
        final wordlist = pack.wordlistFor(key);
        final tokens = UnicodeTokenizer.tokenize(text);
        final matchCount = tokens
            .where((t) => t.isWord && wordlist.contains(t.text.toLowerCase()))
            .length;
        return _applyDensitySelection(
          List.generate(matchCount, (i) => i),
          density,
        ).length;

      case ExerciseType.missingWords:
        final tokens = UnicodeTokenizer.tokenize(text);
        final candidates = _collectMissingWordCandidateIndices(tokens);
        return _applyMissingWordDensity(candidates, density).length;

      case ExerciseType.paragraphOrder:
        final paragraphs = UnicodeTokenizer.splitParagraphs(text);
        return paragraphs.length >= 2 ? paragraphs.length : 0;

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
    final tokens = UnicodeTokenizer.tokenize(text);
    final matchingTokenIndices = <int>[];

    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (token.isWord && wordlist.contains(token.text.toLowerCase())) {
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
          sentenceContext: _extractSentenceContext(tokens, tokenIdx),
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
          sentenceContext: _extractSentenceContext(tokens, tokenIdx),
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

  static List<String> _buildMultipleChoiceOptions({
    required String expected,
    required List<String> pool,
    required Random random,
  }) {
    final isCapitalized = _startsWithUpperCase(expected);
    final expectedLower = expected.toLowerCase();
    final distractors = pool
        .where((w) => w.toLowerCase() != expectedLower)
        .toList()
      ..shuffle(random);

    final options = <String>[expected];
    for (final raw in distractors) {
      if (options.length >= 4) break;
      final formatted = isCapitalized ? _capitalizeFirst(raw) : raw;
      if (!options.contains(formatted)) {
        options.add(formatted);
      }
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

  static String _extractSentenceContext(List<TextToken> tokens, int tokenIdx) {
    const startIdxOffset = 7;
    const endIdxOffset = 7;
    final start = max(0, tokenIdx - startIdxOffset);
    final end = min(tokens.length, tokenIdx + endIdxOffset + 1);
    final buffer = StringBuffer();
    for (var i = start; i < end; i++) {
      if (i == tokenIdx) {
        buffer.write('_____');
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

    final indices = List<int>.generate(paragraphs.length, (i) => i);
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

    return ParagraphOrderExercise(
      originalParagraphs: paragraphs,
      shuffledOrder: indices,
    );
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
