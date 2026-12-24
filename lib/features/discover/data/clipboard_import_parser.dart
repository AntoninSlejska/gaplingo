import 'bookmarklet_import.dart';

enum ClipboardImportKind {
  url,
  articleText,
  empty,
  tooShort,
}

class ClipboardImportResult {
  const ClipboardImportResult({
    required this.kind,
    this.url,
    this.body,
    this.suggestedTitle,
    this.sourceName,
  });

  final ClipboardImportKind kind;
  final String? url;
  final String? body;
  final String? suggestedTitle;
  final String? sourceName;
}

/// Pure-Dart parser for one-tap clipboard imports and article title inference.
class ClipboardImportParser {
  ClipboardImportParser._();

  static const int minArticleChars = 40;
  static const int _maxHeadingLength = 100;
  static const int _maxDerivedTitleLength = 70;
  static const int _maxDerivedTitleWords = 8;

  static final RegExp _trailingTitlePunctuation = RegExp(r'[\s\-|:;,]+$');
  static final RegExp _sentenceBreakRegex = RegExp(r'[.!?]\s');

  static ClipboardImportResult parse(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return const ClipboardImportResult(kind: ClipboardImportKind.empty);
    }

    final shared = BookmarkletImport.extractUrlFromSharedInput(text: trimmed);
    if (shared.url != null) {
      final host = Uri.tryParse(shared.url!)
          ?.host
          .replaceFirst(RegExp(r'^www\.'), '');
      final sourceName = (host != null && host.isNotEmpty) ? host : null;

      if (shared.text != null && shared.text!.length >= minArticleChars) {
        final inferred = inferTitleFromBody(shared.text!);
        return ClipboardImportResult(
          kind: ClipboardImportKind.articleText,
          url: shared.url,
          body: inferred.body,
          suggestedTitle: inferred.title,
          sourceName: sourceName,
        );
      }

      final titleCandidate = trimmed
          .replaceFirst(shared.url!, '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll(_trailingTitlePunctuation, '')
          .trim();
      final suggestedTitle = (titleCandidate.isNotEmpty &&
              titleCandidate.length <= 120 &&
              titleCandidate != shared.url)
          ? titleCandidate
          : null;

      return ClipboardImportResult(
        kind: ClipboardImportKind.url,
        url: shared.url,
        suggestedTitle: suggestedTitle,
        sourceName: sourceName,
      );
    }

    final normalized = _normalizeParagraphs(trimmed);
    if (normalized.length < minArticleChars) {
      return const ClipboardImportResult(kind: ClipboardImportKind.tooShort);
    }

    final inferred = inferTitleFromBody(normalized);
    return ClipboardImportResult(
      kind: ClipboardImportKind.articleText,
      body: inferred.body,
      suggestedTitle: inferred.title,
    );
  }

  /// Extracts a standalone heading when present, otherwise derives a short title
  /// from the opening sentence or words without modifying [rawBody].
  static ({String title, String body}) inferTitleFromBody(String rawBody) {
    final normalized = _normalizeParagraphs(rawBody);
    final paragraphs = normalized
        .split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    if (paragraphs.length >= 2) {
      final first = paragraphs.first;
      final remaining = paragraphs.skip(1).join('\n\n');
      final isHeading = !first.contains('\n') &&
          first.length >= 3 &&
          first.length <= _maxHeadingLength &&
          !first.endsWith('.') &&
          !first.endsWith(';');
      if (isHeading && remaining.length >= minArticleChars) {
        return (title: first, body: remaining);
      }
    }

    final firstLine = normalized
        .split('\n')
        .map((l) => l.trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => normalized);

    final sentenceMatch = _sentenceBreakRegex.firstMatch(firstLine);
    if (sentenceMatch != null && sentenceMatch.start + 1 <= _maxDerivedTitleLength) {
      final sentence = firstLine.substring(0, sentenceMatch.start + 1).trim();
      if (sentence.isNotEmpty) {
        return (title: sentence, body: normalized);
      }
    }

    final words = firstLine.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final buffer = StringBuffer();
    var count = 0;
    for (final word in words) {
      if (count >= _maxDerivedTitleWords) break;
      final nextLen = buffer.isEmpty ? word.length : buffer.length + 1 + word.length;
      if (buffer.isNotEmpty && nextLen > _maxDerivedTitleLength) break;
      if (buffer.isNotEmpty) buffer.write(' ');
      buffer.write(word);
      count++;
      if (buffer.length >= _maxDerivedTitleLength) break;
    }

    final derived = buffer
        .toString()
        .replaceAll(_trailingTitlePunctuation, '')
        .trim();
    return (
      title: derived.isNotEmpty ? derived : firstLine.trim(),
      body: normalized,
    );
  }

  static String _normalizeParagraphs(String input) {
    final normalizedNewlines =
        input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final cleanedLines = normalizedNewlines
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim());
    return cleanedLines
        .join('\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
