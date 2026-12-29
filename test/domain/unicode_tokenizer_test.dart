import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/nlp/unicode_tokenizer.dart';

void main() {
  group('UnicodeTokenizer', () {
    test('losslessly round-trips German umlauts, eszett, and typographic quotes', () {
      const sample =
          '„Übergrößengeschäft“, sagte Müller-Lüdenscheid.\n\nDas weiß doch ein Bäcker!';
      final tokens = UnicodeTokenizer.tokenize(sample);
      final rebuilt = tokens.map((t) => t.text).join();
      expect(rebuilt, equals(sample));
      expect(tokens.where((t) => t.isWord).map((t) => t.text), [
        'Übergrößengeschäft',
        'sagte',
        'Müller-Lüdenscheid',
        'Das',
        'weiß',
        'doch',
        'ein',
        'Bäcker',
      ]);
    });

    test('losslessly round-trips English contractions and hyphenations', () {
      const sample = "On Tuesday, NASA's probe reached a nine-and-a-half-year goal. It's ready!";
      final tokens = UnicodeTokenizer.tokenize(sample);
      expect(tokens.map((t) => t.text).join(), equals(sample));
      expect(
        tokens.where((t) => t.isWord).map((t) => t.text),
        containsAll(["NASA's", 'nine-and-a-half-year', "It's"]),
      );
    });

    test('splits paragraphs cleanly', () {
      const text = 'First paragraph.\n\nSecond paragraph.\n\n\nThird paragraph.';
      expect(UnicodeTokenizer.splitParagraphs(text), [
        'First paragraph.',
        'Second paragraph.',
        'Third paragraph.',
      ]);
    });

    test('splits sentences while preserving German abbreviations and ordinal dates', () {
      const text =
          'Brüssel, 21.10.2014 – Dr. Müller sprach ca. 10 Minuten, z.B. über Fische. Danach ging er heim.';
      final sentences = UnicodeTokenizer.splitSentences(
        text,
        abbreviations: ['Dr.', 'ca.', 'z.B.'],
      );
      expect(sentences.length, 2);
      expect(sentences[0], contains('Dr. Müller'));
      expect(sentences[1], equals('Danach ging er heim.'));
    });

    test('splitSentencesWithOffsets returns exact raw offsets across paragraphs and CRLF', () {
      const text =
          'Chapter 1\r\n\r\nMany years ago, I contracted an intimacy with a Mr. William Legrand. "Is it true?" he asked! Yes, it is.';
      final ranges = UnicodeTokenizer.splitSentencesWithOffsets(
        text,
        abbreviations: ['Mr.'],
      );
      final sliced = ranges.map((r) => text.substring(r.start, r.end)).toList();
      expect(sliced, [
        'Chapter 1',
        'Many years ago, I contracted an intimacy with a Mr. William Legrand.',
        '"Is it true?"',
        'he asked!',
        'Yes, it is.',
      ]);
      for (final r in ranges) {
        expect(r.start, greaterThanOrEqualTo(0));
        expect(r.end, lessThanOrEqualTo(text.length));
        expect(r.end, greaterThan(r.start));
      }
    });

    test('splitSentencesWithOffsets preserves German abbreviations, ordinals, and closing quotes', () {
      const text =
          'Brüssel, 21.10.2014 – Dr. Müller sprach am 21. März ca. 10 Minuten, z.B. über „Fische.“ Danach ging er heim!';
      final ranges = UnicodeTokenizer.splitSentencesWithOffsets(
        text,
        abbreviations: ['Dr.', 'ca.', 'z.B.'],
      );
      final sliced = ranges.map((r) => text.substring(r.start, r.end)).toList();
      expect(sliced, [
        'Brüssel, 21.10.2014 – Dr. Müller sprach am 21. März ca. 10 Minuten, z.B. über „Fische.“',
        'Danach ging er heim!',
      ]);
    });

    test('splits Czech sentences with typographic quotes and abbreviations', () {
      const text =
          'Prof. Novák řekl: „Toto je např. dobrý příklad.“ Poté tj. za hodinu odešel.';
      final sentences = UnicodeTokenizer.splitSentences(
        text,
        abbreviations: ['prof.', 'např.', 'tj.'],
      );
      expect(sentences, [
        'Prof. Novák řekl: „Toto je např. dobrý příklad.“',
        'Poté tj. za hodinu odešel.',
      ]);
    });

    test('splits French sentences with spaced guillemets and abbreviations', () {
      const text = '« Bonjour ! » M. Dupont et Mme. Martin sourient etc. Ils partent.';
      expect(
        UnicodeTokenizer.splitSentences(
          text,
          abbreviations: const ['M.', 'Mme.', 'etc.'],
        ),
        [
          '« Bonjour ! »',
          'M. Dupont et Mme. Martin sourient etc. Ils partent.',
        ],
      );

      final ranges = UnicodeTokenizer.splitSentencesWithOffsets(
        text,
        abbreviations: const ['M.', 'Mme.', 'etc.'],
      );
      expect(
        ranges.map((r) => text.substring(r.start, r.end)).toList(),
        [
          '« Bonjour ! »',
          'M. Dupont et Mme. Martin sourient etc. Ils partent.',
        ],
      );

      const narrowNbsp = '« Salut\u202F! » Suite.';
      expect(
        UnicodeTokenizer.splitSentences(narrowNbsp),
        ['« Salut\u202F! »', 'Suite.'],
      );
    });
  });
}
