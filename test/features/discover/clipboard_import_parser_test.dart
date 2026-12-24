import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/features/discover/data/clipboard_import_parser.dart';

void main() {
  group('ClipboardImportParser', () {
    test('returns empty and tooShort for blank or brief clipboard text', () {
      expect(
        ClipboardImportParser.parse(null).kind,
        ClipboardImportKind.empty,
      );
      expect(
        ClipboardImportParser.parse('   \n\t  ').kind,
        ClipboardImportKind.empty,
      );
      expect(
        ClipboardImportParser.parse('Too short to be an article.').kind,
        ClipboardImportKind.tooShort,
      );
    });

    test('parses pure URL and Chrome title + URL strings', () {
      final pure = ClipboardImportParser.parse('https://www.example.org/essay');
      expect(pure.kind, ClipboardImportKind.url);
      expect(pure.url, 'https://www.example.org/essay');
      expect(pure.sourceName, 'example.org');
      expect(pure.suggestedTitle, isNull);

      final chrome = ClipboardImportParser.parse(
        'Learning Languages Daily - https://blog.example.org/daily',
      );
      expect(chrome.kind, ClipboardImportKind.url);
      expect(chrome.url, 'https://blog.example.org/daily');
      expect(chrome.sourceName, 'blog.example.org');
      expect(chrome.suggestedTitle, 'Learning Languages Daily');
    });

    test('extracts standalone heading and preserves paragraph breaks', () {
      final result = ClipboardImportParser.parse(
        'Morning Reading Habits\r\n\r\n'
        'Short   daily sessions build steady vocabulary over time.\r\n\r\n\r\n'
        'Reading aloud also improves rhythm and sentence intuition.',
      );
      expect(result.kind, ClipboardImportKind.articleText);
      expect(result.suggestedTitle, 'Morning Reading Habits');
      expect(
        result.body,
        'Short daily sessions build steady vocabulary over time.\n\n'
        'Reading aloud also improves rhythm and sentence intuition.',
      );
    });

    test('derives title from opening sentence when no heading exists', () {
      const body =
          'Astronomers spotted a faint signal near the outer ring. '
          'Follow-up measurements confirmed the pattern across two observatories.';
      final result = ClipboardImportParser.parse(body);
      expect(result.kind, ClipboardImportKind.articleText);
      expect(
        result.suggestedTitle,
        'Astronomers spotted a faint signal near the outer ring.',
      );
      expect(result.body, body);
    });

    test('caps derived title length at word boundary for long sentences', () {
      const body =
          'This extraordinarily detailed opening clause continues with many additional descriptive words without stopping for punctuation until far later.';
      final inferred = ClipboardImportParser.inferTitleFromBody(body);
      expect(inferred.body, body);
      expect(inferred.title.length, lessThanOrEqualTo(70));
      expect(inferred.title.split(' ').length, lessThanOrEqualTo(8));
      expect(body.startsWith(inferred.title), isTrue);
    });

    test('keeps source URL and host when clipboard has URL plus article prose',
        () {
      final result = ClipboardImportParser.parse(
        'Public Essay Title\n\n'
        'This paragraph is long enough to be treated as copied article prose rather than a link label.\n\n'
        'https://www.reader.example.org/essay',
      );
      expect(result.kind, ClipboardImportKind.articleText);
      expect(result.url, 'https://www.reader.example.org/essay');
      expect(result.sourceName, 'reader.example.org');
      expect(result.suggestedTitle, 'Public Essay Title');
      expect(result.body, isNot(contains('https://www.reader.example.org/essay')));
    });
  });
}
