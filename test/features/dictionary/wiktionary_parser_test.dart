import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/features/dictionary/data/wiktionary_parser.dart';

void main() {
  group('WiktionaryParser.cleanDefinitionHtml', () {
    test('strips tags, scripts, comments and decodes entities', () {
      const raw =
          '<!-- c --><style>.x{}</style>The <a href="/wiki/test">phenomenon</a> &amp; &quot;lucky&quot; &#39;find&#39;&nbsp;&mdash; value &#x20AC;.';
      expect(
        WiktionaryParser.cleanDefinitionHtml(raw),
        'The phenomenon & "lucky" \'find\' — value €.',
      );
    });
  });

  group('WiktionaryParser.parseEnRestResponse', () {
    test('parses English entry with definitions and examples', () {
      final json = {
        'en': [
          {
            'partOfSpeech': 'Noun',
            'language': 'English',
            'definitions': [
              {
                'definition': 'An <i>unexpected</i> discovery.',
                'parsedExamples': [
                  {
                    'example': 'Meeting her was pure <b>serendipity</b>.',
                  },
                ],
              },
            ],
          },
        ],
      };

      final entry = WiktionaryParser.parseEnRestResponse(
        data: json,
        headword: 'serendipity',
        textLanguageCode: 'en',
      );

      expect(entry, isNotNull);
      expect(entry!.headword, 'serendipity');
      expect(entry.wiktionaryEdition, 'en');
      expect(entry.sections.length, 1);
      expect(entry.sections.first.partOfSpeech, 'Noun');
      expect(
        entry.sections.first.definitions.first.text,
        'An unexpected discovery.',
      );
      expect(
        entry.sections.first.definitions.first.examples,
        ['Meeting her was pure serendipity.'],
      );
    });

    test('parses German section on en.wiktionary or returns null when absent', () {
      final json = {
        'en': [
          {
            'partOfSpeech': 'Proper noun',
            'definitions': [
              {'definition': 'A surname.'},
            ],
          },
        ],
        'de': [
          {
            'partOfSpeech': 'Noun',
            'definitions': [
              {'definition': '<a href="/wiki/house">house</a>, building'},
            ],
          },
        ],
      };

      final deEntry = WiktionaryParser.parseEnRestResponse(
        data: json,
        headword: 'Haus',
        textLanguageCode: 'de',
      );
      expect(deEntry, isNotNull);
      expect(deEntry!.sections.first.definitions.first.text, 'house, building');

      final missingEntry = WiktionaryParser.parseEnRestResponse(
        data: {'en': json['en']},
        headword: 'Haus',
        textLanguageCode: 'de',
      );
      expect(missingEntry, isNull);
    });
  });

  group('WiktionaryParser.parseDeActionExtract', () {
    test('parses Haus (Deutsch) with IPA, Bedeutungen, and Beispiele', () {
      final json = {
        'query': {
          'pages': {
            '1119': {
              'pageid': 1119,
              'title': 'Haus',
              'extract': '''
== Haus (Deutsch) ==

=== Substantiv, n ===
Worttrennung:
Haus, Plural: Häuser
Aussprache:
IPA: [haʊ̯s]
Bedeutungen:
[1] zu einem bestimmten Zweck erbautes Gebäude
[2] zum Wohnen dienendes Gebäude
Beispiele:
[1] Das Haus steht am Waldrand.
Synonyme:
[1] Gebäude
''',
            },
          },
        },
      };

      final entry = WiktionaryParser.parseDeActionExtract(
        data: json,
        headword: 'Haus',
        textLanguageCode: 'de',
      );

      expect(entry, isNotNull);
      expect(entry!.wiktionaryEdition, 'de');
      expect(entry.sections.length, 1);
      final section = entry.sections.first;
      expect(section.partOfSpeech, 'Substantiv, n');
      expect(section.ipa, '[haʊ̯s]');
      expect(section.definitions.length, 2);
      expect(
        section.definitions[0].text,
        'zu einem bestimmten Zweck erbautes Gebäude',
      );
      expect(
        section.definitions[0].examples,
        ['Das Haus steht am Waldrand.'],
      );
      expect(section.definitions[1].text, 'zum Wohnen dienendes Gebäude');
    });

    test('parses house (Englisch) and inflected Grammatische Merkmale fallback', () {
      final enJson = {
        'query': {
          'pages': {
            '42': {
              'title': 'house',
              'extract': '''
== house (Englisch) ==

=== Substantiv ===
Aussprache:
IPA: [haʊs]
Bedeutungen:
[1] Wohnort des Menschen; Gebäude
''',
            },
          },
        },
      };

      final enEntry = WiktionaryParser.parseDeActionExtract(
        data: enJson,
        headword: 'house',
        textLanguageCode: 'en',
      );
      expect(enEntry, isNotNull);
      expect(
        enEntry!.sections.first.definitions.first.text,
        'Wohnort des Menschen; Gebäude',
      );

      final inflectedJson = {
        'query': {
          'pages': {
            '99': {
              'title': 'Häuser',
              'extract': '''
== Häuser (Deutsch) ==

=== Deklinierte Form ===
Aussprache:
IPA: [ˈhɔɪ̯zɐ]
Grammatische Merkmale:
Nominativ Plural des Substantivs Haus
Genitiv Plural des Substantivs Haus
''',
            },
          },
        },
      };

      final inflectedEntry = WiktionaryParser.parseDeActionExtract(
        data: inflectedJson,
        headword: 'Häuser',
        textLanguageCode: 'de',
      );
      expect(inflectedEntry, isNotNull);
      expect(inflectedEntry!.sections.first.partOfSpeech, 'Deklinierte Form');
      expect(
        inflectedEntry.sections.first.definitions.first.text,
        'Nominativ Plural des Substantivs Haus',
      );
    });
  });

  group('WiktionaryParser.parseHtmlSegments', () {
    test('extracts clickable word links and ignores glossary namespaces and redlinks',
        () {
      const html =
          '<span class="form-of-definition"><a rel="mw:WikiLink" href="/wiki/Appendix:Glossary#plural_number">plural</a> of <span class="form-of-definition-link"><a rel="mw:WikiLink" href="/wiki/sin#English">sin</a></span> and <a href="/wiki/Missing_Word" class="new">missing</a></span>';
      final segments = WiktionaryParser.parseHtmlSegments(
        html,
        defaultLinkLanguageCode: 'en',
      );

      expect(segments.map((s) => s.text).join(), 'plural of sin and missing');
      final linkSeg = segments.singleWhere((s) => s.isLink);
      expect(linkSeg.text, 'sin');
      expect(linkSeg.linkWord, 'sin');
      expect(linkSeg.linkLanguageCode, 'en');
    });

    test('infers German language from #German fragment on en.wiktionary', () {
      const html =
          'nominative plural of <a rel="mw:WikiLink" href="/wiki/Haus#German">Haus</a>';
      final segments = WiktionaryParser.parseHtmlSegments(
        html,
        defaultLinkLanguageCode: 'en',
      );

      final linkSeg = segments.singleWhere((s) => s.isLink);
      expect(linkSeg.linkWord, 'Haus');
      expect(linkSeg.linkLanguageCode, 'de');
    });
  });

  group('WiktionaryParser.parseDeParseResponse', () {
    test('parses de.wiktionary HTML links in Grammatische Merkmale and Bedeutungen',
        () {
      final sinsData = {
        'parse': {
          'title': 'sins',
          'text': '''
<h2 id="sins_(Englisch)">sins (<a href="/wiki/Wiktionary:Englisch">Englisch</a>)</h2>
<h3 id="Deklinierte_Form"><a href="/wiki/Hilfe:Wortart#Deklinierte_Form">Deklinierte Form</a></h3>
<p title="Grammatische Merkmale">Grammatische Merkmale:</p>
<ul><li>Plural des Substantivs <b><a href="/wiki/sin" title="sin">sin</a></b></li></ul>
''',
        },
      };

      final sinsEntry = WiktionaryParser.parseDeParseResponse(
        data: sinsData,
        headword: 'sins',
        textLanguageCode: 'en',
      );
      expect(sinsEntry, isNotNull);
      expect(sinsEntry!.headword, 'sins');
      final def = sinsEntry.sections.first.definitions.first;
      expect(def.text, 'Plural des Substantivs sin');
      final sinLink = def.segments.singleWhere((s) => s.isLink);
      expect(sinLink.linkWord, 'sin');
      expect(sinLink.linkLanguageCode, 'en');

      final hausData = {
        'parse': {
          'title': 'Haus',
          'text': '''
<h2 id="Haus_(Deutsch)">Haus (<a href="/wiki/Wiktionary:Deutsch">Deutsch</a>)</h2>
<h3 id="Substantiv,_n">Substantiv, n</h3>
<dl><dd>IPA: <span class="ipa">[haʊ̯s]</span></dd></dl>
<p>Bedeutungen:</p>
<dl><dd>[1] zu einem bestimmten Zweck erbautes <a href="/wiki/Geb%C3%A4ude" title="Gebäude">Gebäude</a></dd></dl>
<p>Beispiele:</p>
<dl><dd>[1] Das Haus steht am Waldrand.</dd></dl>
''',
        },
      };

      final hausEntry = WiktionaryParser.parseDeParseResponse(
        data: hausData,
        headword: 'Haus',
        textLanguageCode: 'de',
      );
      expect(hausEntry, isNotNull);
      expect(hausEntry!.sections.first.ipa, '[haʊ̯s]');
      final hausDef = hausEntry.sections.first.definitions.first;
      expect(hausDef.text, 'zu einem bestimmten Zweck erbautes Gebäude');
      expect(hausDef.examples, ['Das Haus steht am Waldrand.']);
      final gebaeudeLink = hausDef.segments.singleWhere((s) => s.isLink);
      expect(gebaeudeLink.linkWord, 'Gebäude');
      expect(gebaeudeLink.linkLanguageCode, 'de');
    });

    test('returns null on missingtitle API error', () {
      final missing = WiktionaryParser.parseDeParseResponse(
        data: {
          'error': {'code': 'missingtitle'},
        },
        headword: 'nonexistent',
        textLanguageCode: 'de',
      );
      expect(missing, isNull);
    });
  });

  group('WiktionaryParser audio extraction', () {
    test('buildAudioCandidates converts Wikimedia OGG/WAV to MP3 transcode + original and filters non-audio', () {
      expect(
        WiktionaryParser.buildAudioCandidates(
          '//upload.wikimedia.org/wikipedia/commons/7/7e/De-Haus.ogg?utm_source=de.wiktionary.org',
        ),
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/7/7e/De-Haus.ogg/De-Haus.ogg.mp3',
          'https://upload.wikimedia.org/wikipedia/commons/7/7e/De-Haus.ogg',
        ],
      );
      expect(
        WiktionaryParser.buildAudioCandidates(
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/En-uk-water.ogg/En-uk-water.ogg.mp3',
        ),
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/En-uk-water.ogg/En-uk-water.ogg.mp3',
        ],
      );
      expect(
        WiktionaryParser.buildAudioCandidates(
          '//upload.wikimedia.org/wikipedia/commons/thumb/8/8a/Loudspeaker.svg/20px-Loudspeaker.svg.png',
        ),
        isEmpty,
      );
    });

    test('parseDeParseResponse extracts Hörbeispiele audio for target language only', () {
      final data = {
        'parse': {
          'title': 'Haus',
          'text': '''
<h2>Haus (Deutsch)</h2>
<h3>Substantiv, n</h3>
<dl>
  <dd>IPA: <span class="ipa">[haʊ̯s]</span></dd>
  <dd>Hörbeispiele: <a href="//upload.wikimedia.org/wikipedia/commons/7/7e/De-Haus.ogg?utm_source=de.wiktionary.org">Haus</a></dd>
</dl>
<p>Bedeutungen:</p>
<dl><dd>[1] Gebäude</dd></dl>
<h2>Haus (Englisch)</h2>
<h3>Substantiv</h3>
<dl><dd>Hörbeispiele: <a href="//upload.wikimedia.org/wikipedia/commons/a/aa/En-other.ogg">Other</a></dd></dl>
<p>Bedeutungen:</p>
<dl><dd>[1] other</dd></dl>
''',
        },
      };

      final entry = WiktionaryParser.parseDeParseResponse(
        data: data,
        headword: 'Haus',
        textLanguageCode: 'de',
      );
      expect(entry, isNotNull);
      expect(entry!.hasAudio, isTrue);
      expect(
        entry.audioUrls,
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/7/7e/De-Haus.ogg/De-Haus.ogg.mp3',
          'https://upload.wikimedia.org/wikipedia/commons/7/7e/De-Haus.ogg',
        ],
      );
    });

    test('extractEnAudioUrls extracts <audio><source> MP3 from matching language section only', () {
      final data = {
        'parse': {
          'title': 'water',
          'text': '''
<h2>French</h2>
<audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/9/99/Fr-water.ogg/Fr-water.ogg.mp3" type="audio/mpeg" /></audio>
<h2>English</h2>
<audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/En-uk-water.ogg/En-uk-water.ogg.mp3" type="audio/mpeg" /></audio>
''',
        },
      };

      final enUrls = WiktionaryParser.extractEnAudioUrls(
        data: data,
        textLanguageCode: 'en',
      );
      expect(
        enUrls,
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/En-uk-water.ogg/En-uk-water.ogg.mp3',
        ],
      );

      final missingLang = WiktionaryParser.extractEnAudioUrls(
        data: data,
        textLanguageCode: 'de',
      );
      expect(missingLang, isEmpty);
    });

    test('parses Czech entries on EN REST, EN audio, DE HTML, and internal link fragments', () {
      final enRest = {
        'other': [
          {
            'language': 'Czech',
            'partOfSpeech': 'Noun',
            'definitions': [
              {
                'definition': 'A <a href="/wiki/fox#English">fox</a>.',
              },
            ],
          },
        ],
      };
      final enEntry = WiktionaryParser.parseEnRestResponse(
        data: enRest,
        headword: 'liška',
        textLanguageCode: 'cs',
      );
      expect(enEntry, isNotNull);
      expect(enEntry!.languageCode, 'cs');
      expect(enEntry.sections.first.definitions.first.text, 'A fox.');

      final enAudioData = {
        'parse': {
          'title': 'liška',
          'text': '''
<h2>Czech</h2>
<audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/Cs-liska.ogg/Cs-liska.ogg.mp3" type="audio/mpeg" /></audio>
''',
        },
      };
      expect(
        WiktionaryParser.extractEnAudioUrls(
          data: enAudioData,
          textLanguageCode: 'cs',
        ),
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/Cs-liska.ogg/Cs-liska.ogg.mp3',
        ],
      );

      final deParseData = {
        'parse': {
          'title': 'liška',
          'text': '''
<h2>liška (Tschechisch)</h2>
<h3>Substantiv, f</h3>
<p>Bedeutungen:</p>
<dl><dd>[1] kleines Raubtier, <a href="/wiki/Fuchs#Deutsch">Fuchs</a></dd></dl>
''',
        },
      };
      final deEntry = WiktionaryParser.parseDeParseResponse(
        data: deParseData,
        headword: 'liška',
        textLanguageCode: 'cs',
      );
      expect(deEntry, isNotNull);
      expect(deEntry!.languageCode, 'cs');
      expect(deEntry.sections.first.definitions.first.text, contains('Fuchs'));

      final enLinkSegments = WiktionaryParser.parseHtmlSegments(
        'see <a href="/wiki/les#Czech">les</a>',
        defaultLinkLanguageCode: 'en',
      );
      final enLink = enLinkSegments.firstWhere((s) => s.isLink);
      expect(enLink.linkLanguageCode, 'cs');

      final deLinkSegments = WiktionaryParser.parseHtmlSegments(
        'siehe <a href="/wiki/les#Tschechisch">les</a>',
        defaultLinkLanguageCode: 'de',
      );
      final deLink = deLinkSegments.firstWhere((s) => s.isLink);
      expect(deLink.linkLanguageCode, 'cs');
    });
  });
}
