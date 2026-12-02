import '../models/language_pack.dart';
import 'unicode_tokenizer.dart';

class ReadabilityEstimator {
  static final RegExp _enVowelGroups = RegExp(r'[aeiouy]+', caseSensitive: false);
  static final RegExp _deVowelGroups = RegExp(r'[aeiouyäöü]+', caseSensitive: false);

  static CefrLevel estimateCefr(
    String text, {
    required String metric,
    List<String> abbreviations = const [],
  }) {
    final words = UnicodeTokenizer.extractWords(text);
    if (words.isEmpty) return CefrLevel.a1;

    final sentences = UnicodeTokenizer.splitSentences(
      text,
      abbreviations: abbreviations,
    );
    final sentenceCount = sentences.isEmpty ? 1 : sentences.length;
    final avgSentenceLength = words.length / sentenceCount;

    switch (metric) {
      case 'flesch_kincaid_en':
        final syllables = words.fold<int>(
          0,
          (sum, w) => sum + _countEnglishSyllables(w),
        );
        final avgSyllablesPerWord = syllables / words.length;
        final grade =
            (0.39 * avgSentenceLength) + (11.8 * avgSyllablesPerWord) - 15.59;
        return _mapEnglishGrade(grade);

      case 'amstad_de':
        final syllables = words.fold<int>(
          0,
          (sum, w) => sum + _countGermanSyllables(w),
        );
        final avgSyllablesPerWord = syllables / words.length;
        final amstad =
            180.0 - avgSentenceLength - (58.5 * avgSyllablesPerWord);
        return _mapAmstadDe(amstad);

      default:
        final longWords = words.where((w) => w.length > 6).length;
        final lix = avgSentenceLength + ((longWords * 100.0) / words.length);
        return _mapLix(lix);
    }
  }

  static CefrLevel _mapEnglishGrade(double grade) {
    if (grade < 3.5) return CefrLevel.a1;
    if (grade < 5.5) return CefrLevel.a2;
    if (grade < 7.8) return CefrLevel.b1;
    if (grade < 10.2) return CefrLevel.b2;
    if (grade < 12.8) return CefrLevel.c1;
    return CefrLevel.c2;
  }

  static CefrLevel _mapAmstadDe(double score) {
    if (score >= 75) return CefrLevel.a1;
    if (score >= 64) return CefrLevel.a2;
    if (score >= 52) return CefrLevel.b1;
    if (score >= 40) return CefrLevel.b2;
    if (score >= 28) return CefrLevel.c1;
    return CefrLevel.c2;
  }

  static CefrLevel _mapLix(double lix) {
    if (lix < 25) return CefrLevel.a1;
    if (lix < 34) return CefrLevel.a2;
    if (lix < 43) return CefrLevel.b1;
    if (lix < 52) return CefrLevel.b2;
    if (lix < 60) return CefrLevel.c1;
    return CefrLevel.c2;
  }

  static int _countEnglishSyllables(String word) {
    var clean = word.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (clean.length <= 3) return 1;
    if (clean.endsWith('e') && !clean.endsWith('le')) {
      clean = clean.substring(0, clean.length - 1);
    }
    final count = _enVowelGroups.allMatches(clean).length;
    return count < 1 ? 1 : count;
  }

  static int _countGermanSyllables(String word) {
    final clean = word.toLowerCase().replaceAll(RegExp(r'[^a-zäöüß]'), '');
    if (clean.length <= 3) return 1;
    final count = _deVowelGroups.allMatches(clean).length;
    return count < 1 ? 1 : count;
  }
}
