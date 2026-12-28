import '../models/exercise_model.dart';

class UnicodeTokenizer {
  static final RegExp _wordRegex = RegExp(
    r"[\p{L}\p{M}]+(?:['’-][\p{L}\p{M}]+)*",
    unicode: true,
  );

  static final RegExp _ordinalOrNumberEnd = RegExp(r'\d+\.$');

  /// Tokenizes [text] losslessly into alternating word and non-word tokens
  /// while preserving paragraph indices.
  static List<TextToken> tokenize(String text) {
    final tokens = <TextToken>[];
    if (text.isEmpty) return tokens;

    final paragraphs = splitParagraphsWithOffsets(text);
    for (var pIdx = 0; pIdx < paragraphs.length; pIdx++) {
      final pRange = paragraphs[pIdx];
      if (pIdx > 0) {
        final gapStart = paragraphs[pIdx - 1].end;
        final gapEnd = pRange.start;
        if (gapEnd > gapStart) {
          tokens.add(
            TextToken(
              text: text.substring(gapStart, gapEnd),
              isWord: false,
              start: gapStart,
              end: gapEnd,
              paragraphIndex: pIdx - 1,
            ),
          );
        }
      }

      final segment = text.substring(pRange.start, pRange.end);
      var cursor = 0;
      for (final match in _wordRegex.allMatches(segment)) {
        if (match.start > cursor) {
          tokens.add(
            TextToken(
              text: segment.substring(cursor, match.start),
              isWord: false,
              start: pRange.start + cursor,
              end: pRange.start + match.start,
              paragraphIndex: pIdx,
            ),
          );
        }
        tokens.add(
          TextToken(
            text: match.group(0)!,
            isWord: true,
            start: pRange.start + match.start,
            end: pRange.start + match.end,
            paragraphIndex: pIdx,
          ),
        );
        cursor = match.end;
      }
      if (cursor < segment.length) {
        tokens.add(
          TextToken(
            text: segment.substring(cursor),
            isWord: false,
            start: pRange.start + cursor,
            end: pRange.end,
            paragraphIndex: pIdx,
          ),
        );
      }
    }

    return tokens;
  }

  static List<String> splitParagraphs(String text) {
    return text
        .replaceAll('\r\n', '\n')
        .split(RegExp(r'\n\s*\n+|\n+'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
  }

  static List<({int start, int end})> splitParagraphsWithOffsets(String text) {
    final ranges = <({int start, int end})>[];
    final sepRegex = RegExp(r'\r?\n+');
    var start = 0;
    for (final match in sepRegex.allMatches(text)) {
      if (match.start > start) {
        ranges.add((start: start, end: match.start));
      }
      start = match.end;
    }
    if (start < text.length) {
      ranges.add((start: start, end: text.length));
    }
    return ranges;
  }

  static int countWords(String text) {
    return _wordRegex.allMatches(text).length;
  }

  static List<String> extractWords(String text) {
    return _wordRegex.allMatches(text).map((m) => m.group(0)!).toList();
  }

  /// Splits [text] into sentences while avoiding breaks at common
  /// abbreviations (e.g. "Dr.", "z.B.") and German ordinal dates ("21.").
  static List<String> splitSentences(
    String text, {
    List<String> abbreviations = const [],
  }) {
    final normalized = text.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) return const [];

    final abbrSet = abbreviations.map((a) => a.toLowerCase()).toSet();
    final sentences = <String>[];
    final boundaryRegex = RegExp(
      r'''([.!?]+)((?:[ \u00A0\u202F]*»|["“”’'\)\]])*)(\s+|$)''',
    );

    var sentenceStart = 0;
    for (final match in boundaryRegex.allMatches(normalized)) {
      final punct = match.group(1)!;
      final endWithQuote = match.start + punct.length + (match.group(2)?.length ?? 0);
      final candidate = normalized.substring(sentenceStart, endWithQuote).trim();
      if (candidate.isEmpty) continue;

      if (punct == '.') {
        final lastToken = candidate.split(RegExp(r'\s+')).last;
        final lowerLast = lastToken.toLowerCase();
        if (abbrSet.contains(lowerLast) ||
            _ordinalOrNumberEnd.hasMatch(lastToken)) {
          continue;
        }
      }

      sentences.add(candidate);
      sentenceStart = match.end;
    }

    if (sentenceStart < normalized.length) {
      final tail = normalized.substring(sentenceStart).trim();
      if (tail.isNotEmpty) {
        sentences.add(tail);
      }
    }

    return sentences;
  }

  /// Splits [text] into sentence `(start, end)` ranges referencing offsets in
  /// the raw [text] without modifying line endings or crossing paragraph breaks.
  static List<({int start, int end})> splitSentencesWithOffsets(
    String text, {
    List<String> abbreviations = const [],
  }) {
    if (text.isEmpty) return const [];

    final abbrSet = abbreviations.map((a) => a.toLowerCase()).toSet();
    final boundaryRegex = RegExp(
      r'''([.!?]+)((?:[ \u00A0\u202F]*»|["“”’'\)\]])*)(\s+|$)''',
    );
    final leadingWrapper = RegExp(r'''^["“„«'\(\[]+''');
    final ranges = <({int start, int end})>[];

    for (final para in splitParagraphsWithOffsets(text)) {
      final segment = text.substring(para.start, para.end);
      var sentenceStart = 0;

      for (final match in boundaryRegex.allMatches(segment)) {
        final punct = match.group(1)!;
        final endWithQuote =
            match.start + punct.length + (match.group(2)?.length ?? 0);
        final trimmed = _trimRange(
          text,
          para.start + sentenceStart,
          para.start + endWithQuote,
        );
        if (trimmed == null) continue;

        if (punct == '.') {
          final candidate = text.substring(trimmed.start, trimmed.end);
          final lastToken = candidate.split(RegExp(r'\s+')).last;
          final cleanLast = lastToken.replaceFirst(leadingWrapper, '');
          final lowerLast = cleanLast.toLowerCase();
          if (abbrSet.contains(lowerLast) ||
              _ordinalOrNumberEnd.hasMatch(cleanLast)) {
            continue;
          }
        }

        ranges.add(trimmed);
        sentenceStart = match.end;
      }

      if (sentenceStart < segment.length) {
        final tail = _trimRange(text, para.start + sentenceStart, para.end);
        if (tail != null) {
          ranges.add(tail);
        }
      }
    }

    return ranges;
  }

  static ({int start, int end})? _trimRange(String text, int start, int end) {
    var s = start;
    var e = end;
    while (s < e && text.codeUnitAt(s) <= 0x20) {
      s++;
    }
    while (e > s && text.codeUnitAt(e - 1) <= 0x20) {
      e--;
    }
    return s < e ? (start: s, end: e) : null;
  }
}
