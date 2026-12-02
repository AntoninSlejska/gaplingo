import 'unicode_tokenizer.dart';

class TextChunker {
  static List<String> splitIntoParts(
    String body, {
    required int paragraphsPerPart,
  }) {
    final paragraphs = UnicodeTokenizer.splitParagraphs(body);
    if (paragraphs.isEmpty) return const <String>[];
    if (paragraphsPerPart <= 0 || paragraphs.length <= paragraphsPerPart) {
      return [paragraphs.join('\n\n')];
    }

    final parts = <String>[];
    for (var i = 0; i < paragraphs.length; i += paragraphsPerPart) {
      final end = (i + paragraphsPerPart) > paragraphs.length
          ? paragraphs.length
          : i + paragraphsPerPart;
      parts.add(paragraphs.sublist(i, end).join('\n\n'));
    }
    return parts;
  }
}
