import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/nlp/text_chunker.dart';

void main() {
  group('TextChunker', () {
    const sample = 'Para 1.\n\nPara 2.\n\nPara 3.\n\nPara 4.\n\nPara 5.';

    test('splits into parts of N paragraphs with remainder chunk', () {
      final parts = TextChunker.splitIntoParts(sample, paragraphsPerPart: 2);
      expect(parts.length, 3);
      expect(parts[0], 'Para 1.\n\nPara 2.');
      expect(parts[1], 'Para 3.\n\nPara 4.');
      expect(parts[2], 'Para 5.');
    });

    test('returns single joined part when paragraphsPerPart is 0 or >= paragraph count', () {
      expect(
        TextChunker.splitIntoParts(sample, paragraphsPerPart: 0),
        ['Para 1.\n\nPara 2.\n\nPara 3.\n\nPara 4.\n\nPara 5.'],
      );
      expect(
        TextChunker.splitIntoParts(sample, paragraphsPerPart: 10),
        ['Para 1.\n\nPara 2.\n\nPara 3.\n\nPara 4.\n\nPara 5.'],
      );
    });

    test('returns empty list for empty or whitespace text', () {
      expect(TextChunker.splitIntoParts('   \n\n  ', paragraphsPerPart: 3), isEmpty);
    });
  });
}
