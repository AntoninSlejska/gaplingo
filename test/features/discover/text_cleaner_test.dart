import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/nlp/unicode_tokenizer.dart';
import 'package:gaplingo/features/discover/data/text_cleaner.dart';

void main() {
  group('TextCleaner', () {
    test('cleans HTML tags, figure blocks, and named/decimal/hex entities', () {
      const html = '''
        <figure><img src="a.jpg"><figcaption>Caption here</figcaption></figure>
        <p>Berlin &amp; M&uuml;nchen &mdash; &ldquo;Hello&#8217;s world&#x21;&rdquo;</p>
        <p>Second paragraph<br/>next line.</p>
        <script>alert("x");</script>
      ''';
      final cleaned = TextCleaner.cleanHtmlToPlainText(html);
      expect(cleaned, isNot(contains('Caption here')));
      expect(cleaned, isNot(contains('alert')));
      expect(cleaned, contains('Berlin & M'));
      expect(cleaned, contains('— “Hello’s world!”'));
      expect(cleaned, contains('Second paragraph\n\nnext line.'));
    });

    test('strips MediaWiki trailing sections, headings, and footnote brackets', () {
      const raw = '''
Erster Absatz mit Fußnote[1] und Hinweis[bearbeiten].

== Geschichte ==
Zweiter Absatz über Berlin[12].

== Einzelnachweise ==
1. Quelle eins
2. Quelle zwei
''';
      final cleaned = TextCleaner.cleanMediaWikiPlainText(raw);
      expect(cleaned, contains('Erster Absatz mit Fußnote und Hinweis.'));
      expect(cleaned, contains('Zweiter Absatz über Berlin.'));
      expect(cleaned, isNot(contains('== Geschichte ==')));
      expect(cleaned, isNot(contains('Einzelnachweise')));
      expect(cleaned, isNot(contains('Quelle eins')));
    });

    test('makeReadingExcerpt keeps short texts untrimmed and trims long texts at paragraph boundaries', () {
      const shortText = 'First short paragraph.\n\nSecond short paragraph.';
      final shortRes = TextCleaner.makeReadingExcerpt(shortText);
      expect(shortRes.isTrimmed, isFalse);
      expect(shortRes.excerpt, equals(shortText));

      final para1 = List.filled(180, 'word').join(' ');
      final para2 = List.filled(150, 'second').join(' ');
      final para3 = List.filled(200, 'third').join(' ');
      final longText = '$para1.\n\n$para2.\n\n$para3.';

      final longRes = TextCleaner.makeReadingExcerpt(longText);
      expect(longRes.isTrimmed, isTrue);
      expect(longRes.excerpt, contains('second'));
      expect(longRes.excerpt, isNot(contains('third')));
    });

    test('cleanMediaWikiHtml strips metadata tables, sup tags, and ws-noexport divs', () {
      const html = '''
        <div class="mw-parser-output">
          <table><tr><td>Edition info</td></tr></table>
          <div class="notheme noprint ws-noexport">Metadata box</div>
          <p>Es war einmal ein alter Hase<sup>[1]</sup>, der durch den Wald lief.</p>
          <p>Und er traf einen jungen Hasen[2].</p>
        </div>
      ''';
      final cleaned = TextCleaner.cleanMediaWikiHtml(html);
      expect(cleaned, isNot(contains('Edition info')));
      expect(cleaned, isNot(contains('Metadata box')));
      expect(cleaned, isNot(contains('[1]')));
      expect(cleaned, isNot(contains('[2]')));
      expect(cleaned, contains('Es war einmal ein alter Hase, der durch den Wald lief.'));
      expect(cleaned, contains('Und er traf einen jungen Hasen.'));
    });

    test('cleanMediaWikiHtml strips deeply nested ws-noexport headers and publisher front-matter', () {
      const html = '''
        <div class="mw-content-ltr mw-parser-output">
          <div class="ws-noexport">
            <div class="wst-header">
              <div>Papuan Fairy Tales (1910) by Annie Ker</div>
              <div>sister projects: Commons category, Wikidata item</div>
            </div>
          </div>
          <p>PAPUAN FAIRY TALES</p>
          <p>MACMILLAN AND CO., Limited</p>
          <p>LONDON · BOMBAY · CALCUTTA</p>
          <p>Once upon a time, the people of a quiet coastal village gathered by the sea to hear an old story.</p>
          <p>The waves broke gently along the shore while the elders spoke.</p>
        </div>
      ''';
      final cleaned = TextCleaner.cleanMediaWikiHtml(html);
      expect(cleaned, isNot(contains('Annie Ker')));
      expect(cleaned, isNot(contains('sister projects')));
      expect(cleaned, isNot(contains('MACMILLAN')));
      expect(cleaned, isNot(contains('BOMBAY')));
      expect(
        cleaned,
        startsWith('Once upon a time, the people of a quiet coastal village'),
      );
      expect(cleaned, contains('The waves broke gently'));
    });

    test('cleanMediaWikiHtml collapses hard-wrapped Wikisource paragraph newlines and preserves paragraph boundaries', () {
      const html =
          '<div class="mw-parser-output">'
          '<div class="ws-noexport">Header</div>'
          '<p><style>.dropinitial{float:left}</style><span class="dropinitial"><span>S</span></span>'
          '<style>.wst-uppercase{text-transform:uppercase}</style><span class="wst-uppercase">am Wong</span> was in a particularly\n'
          'morose state that night because his\n'
          'beloved canary, Li Po, had died.\n'
          '</p>'
          '<p>The fondness of Chinese for birds is\n'
          'traditional. A child&#32;<span><span class="pagenum ws-pagenum" id="73">'
          '<span class="pagenum-inner ws-noexport">&#8203;</span></span></span>crying\n'
          'in the night.\n'
          '</p>'
          '<p><br />\n'
          'Next section starts here.\n'
          '</p>'
          '</div>';
      final cleaned = TextCleaner.cleanMediaWikiHtml(html);
      final paragraphs = UnicodeTokenizer.splitParagraphs(cleaned);

      expect(paragraphs.length, 3);
      expect(
        paragraphs[0],
        equals(
          'Sam Wong was in a particularly morose state that night because his beloved canary, Li Po, had died.',
        ),
      );
      expect(
        paragraphs[1],
        equals(
          'The fondness of Chinese for birds is traditional. A child crying in the night.',
        ),
      );
      expect(paragraphs[2], equals('Next section starts here.'));
      expect(cleaned, contains('\n\n'));
      expect(
        cleaned.split('\n\n').every((p) => !p.contains('\n')),
        isTrue,
      );
    });

    test('cleanHtmlToPlainText collapses source newlines, keeps inline style tags from splitting words, handles opening block tags, and matches br tags with attributes', () {
      const html = '''<div>Intro line
still intro<p><style>.x{}</style><span>O</span><style>.y{}</style>n Pell
Street</p><p>First line<br class="break" />second
line.</p></div>''';
      final cleaned = TextCleaner.cleanHtmlToPlainText(html);
      expect(
        cleaned,
        equals(
          'Intro line still intro\n\nOn Pell Street\n\nFirst line\n\nsecond line.',
        ),
      );
    });

    test('stripLeadingMetadata preserves short single-paragraph poem', () {
      const poem = 'Ruhe ist viel wert,\nsagte das Nilpferd.';
      expect(TextCleaner.stripLeadingMetadata(poem), equals(poem));
    });

    test('strips Czech Wikipedia trailing sections, markers, and sister project nav lines', () {
      const raw = '''
Sesterské projekty: Commons, Wikidata

První odstavec s poznámkou[1] a textem[editovat] či [zdroj?].

== Historie ==
Druhý odstavec o Praze[editovat zdroj].

== Odkazy ==
=== Reference ===
1. První zdroj
''';
      final cleaned = TextCleaner.cleanMediaWikiPlainText(raw);
      expect(cleaned, isNot(contains('Sesterské projekty')));
      expect(cleaned, isNot(contains('[editovat]')));
      expect(cleaned, isNot(contains('[zdroj?]')));
      expect(cleaned, isNot(contains('[editovat zdroj]')));
      expect(cleaned, isNot(contains('Odkazy')));
      expect(cleaned, isNot(contains('První zdroj')));
      expect(cleaned, contains('První odstavec s poznámkou a textem či .'));
      expect(cleaned, contains('Druhý odstavec o Praze.'));
    });

    test('strips French Wikipedia trailing sections, markers, and sister project nav lines', () {
      const raw = '''
Projets frères : Commons, Wikidata

Premier paragraphe avec une note[1] et [modifier] ou [réf. nécessaire].

== Histoire ==
Deuxième paragraphe sur Paris[modifier le wikicode].

== Notes et références ==
1. Première source

== Voir aussi ==
Lien externe
''';
      final cleaned = TextCleaner.cleanMediaWikiPlainText(raw);
      expect(cleaned, isNot(contains('Projets frères')));
      expect(cleaned, isNot(contains('[modifier]')));
      expect(cleaned, isNot(contains('[réf. nécessaire]')));
      expect(cleaned, isNot(contains('[modifier le wikicode]')));
      expect(cleaned, isNot(contains('Notes et références')));
      expect(cleaned, isNot(contains('Première source')));
      expect(cleaned, isNot(contains('Voir aussi')));
      expect(cleaned, contains('Premier paragraphe'));
      expect(cleaned, contains('Deuxième paragraphe sur Paris.'));
    });
  });
}
