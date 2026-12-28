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

  group('WiktionaryParser.parseCsParseResponse', () {
    test('parses Czech headword with language-level IPA, definitions, examples, sup stripping, and links', () {
      final data = {
        'parse': {
          'title': 'liška',
          'text': '''
<div id="toc"><h2>Obsah</h2></div>
<h2>čeština<span class="mw-editsection">[<a href="/w/index.php?title=li%C5%A1ka">editovat</a>]</span></h2>
<h3>výslovnost</h3>
<ul><li>IPA: <span class="IPA">[ˈlɪʃka]</span></li></ul>
<h3>podstatné jméno</h3>
<h4>skloňování</h4>
<table><tr><td>liška</td></tr></table>
<h4>význam</h4>
<ol>
  <li><a href="/wiki/rod" title="rod">rod</a> psovitých <a href="/wiki/%C5%A1elma" title="šelma">šelem</a><sup class="reference">[1]</sup>
    <ul><li><span class="usageexample">Po lese se proháněla liška s liščaty.</span><sup class="reference">[2]</sup></li></ul>
  </li>
  <li><a href="/wiki/samice" title="samice">samice</a> lišky [1]</li>
</ol>
<h2>hornolužická srbština</h2>
<h3>podstatné jméno</h3>
<h4>význam</h4>
<ol><li>other language</li></ol>
''',
        },
      };

      final entry = WiktionaryParser.parseCsParseResponse(
        data: data,
        headword: 'liška',
        textLanguageCode: 'cs',
      );

      expect(entry, isNotNull);
      expect(entry!.headword, 'liška');
      expect(entry.languageCode, 'cs');
      expect(entry.wiktionaryEdition, 'cs');
      expect(
        entry.sourceUrl,
        'https://cs.wiktionary.org/wiki/li%C5%A1ka',
      );
      expect(entry.sections.length, 1);
      final section = entry.sections.first;
      expect(section.partOfSpeech, 'Podstatné jméno');
      expect(section.ipa, '[ˈlɪʃka]');
      expect(section.definitions.length, 2);

      final firstDef = section.definitions.first;
      expect(firstDef.text, 'rod psovitých šelem');
      expect(firstDef.text, isNot(contains('[1]')));
      expect(firstDef.text, isNot(contains('Po lese')));
      expect(firstDef.examples, ['Po lese se proháněla liška s liščaty.']);
      final links = firstDef.segments.where((s) => s.isLink).toList();
      expect(links.map((s) => s.linkWord), ['rod', 'šelma']);
      expect(links.every((s) => s.linkLanguageCode == 'cs'), isTrue);
    });

    test('parses inflected Czech form preserving lemma link', () {
      final data = {
        'parse': {
          'title': 'lišky',
          'text': '''
<h2>čeština</h2>
<h3>podstatné jméno</h3>
<h4>význam</h4>
<ol>
  <li><i>genitiv jednotného čísla substantiva <a href="/wiki/li%C5%A1ka" title="liška">liška</a></i></li>
</ol>
''',
        },
      };

      final entry = WiktionaryParser.parseCsParseResponse(
        data: data,
        headword: 'lišky',
        textLanguageCode: 'cs',
      );
      expect(entry, isNotNull);
      final link = entry!.sections.first.definitions.first.segments
          .firstWhere((s) => s.isLink);
      expect(link.linkWord, 'liška');
      expect(link.linkLanguageCode, 'cs');
    });

    test('parses German entry with ext-phonos audio, multiple POS sections, and non-clickable redlink', () {
      final data = {
        'parse': {
          'title': 'Haus',
          'text': '''
<h2>němčina</h2>
<h3>výslovnost</h3>
<ul>
  <li>IPA: <span class="IPA">[haʊ̯s]</span></li>
  <li><span class="ext-phonos" data-ooui="{&quot;href&quot;:&quot;\\/\\/upload.wikimedia.org\\/wikipedia\\/commons\\/transcoded\\/7\\/7e\\/De-Haus.ogg\\/De-Haus.ogg.mp3&quot;}"><a href="//upload.wikimedia.org/wikipedia/commons/transcoded/7/7e/De-Haus.ogg/De-Haus.ogg.mp3">Haus</a></span></li>
</ul>
<h3>podstatné jméno (1)</h3>
<h4>význam</h4>
<ol><li><a href="/wiki/d%C5%AFm" title="dům">dům</a></li></ol>
<h3>podstatné jméno (2)</h3>
<h4>význam</h4>
<ol><li><a class="new" href="/w/index.php?title=zakonodarny_sbor&amp;redlink=1">zákonodárný sbor</a></li></ol>
''',
        },
      };

      final entry = WiktionaryParser.parseCsParseResponse(
        data: data,
        headword: 'Haus',
        textLanguageCode: 'de',
      );
      expect(entry, isNotNull);
      expect(entry!.sections.length, 2);
      expect(entry.sections[0].partOfSpeech, 'Podstatné jméno (1)');
      expect(entry.sections[1].partOfSpeech, 'Podstatné jméno (2)');
      expect(
        entry.audioUrls,
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/7/7e/De-Haus.ogg/De-Haus.ogg.mp3',
        ],
      );
      final redlinkSegments = entry.sections[1].definitions.first.segments;
      expect(redlinkSegments.where((s) => s.isLink), isEmpty);
      expect(entry.sections[1].definitions.first.text, 'zákonodárný sbor');
    });

    test('parses English entry ignoring Obsah and Czech homograph, with POS-level IPA and audio', () {
      final data = {
        'parse': {
          'title': 'house',
          'text': '''
<div id="toc"><h2>Obsah</h2></div>
<h2>čeština</h2>
<h3>podstatné jméno</h3>
<h4>význam</h4>
<ol><li>mládě husy</li></ol>
<h2>angličtina</h2>
<h3>podstatné jméno</h3>
<h4>výslovnost</h4>
<ul>
  <li>IPA: <span class="IPA">[ɦaʊ̯s]</span></li>
  <li><a href="//upload.wikimedia.org/wikipedia/commons/transcoded/5/55/En-us-house-noun.ogg/En-us-house-noun.ogg.mp3">house (USA)</a></li>
</ul>
<h4>význam</h4>
<ol>
  <li><a href="/wiki/d%C5%AFm">dům</a>
    <ul><li><span lang="en" class="usageexample">The house was very old.</span> – Dům byl velmi starý.</li></ul>
  </li>
</ol>
<h3>sloveso</h3>
<h4>výslovnost</h4>
<ul><li>IPA: <span class="IPA">[ɦaʊ̯z]</span></li></ul>
<h4>význam</h4>
<ol><li><a href="/wiki/hostit">hostit</a></li></ol>
''',
        },
      };

      final entry = WiktionaryParser.parseCsParseResponse(
        data: data,
        headword: 'house',
        textLanguageCode: 'en',
      );
      expect(entry, isNotNull);
      expect(entry!.languageCode, 'en');
      expect(entry.sections.length, 2);
      expect(entry.sections[0].partOfSpeech, 'Podstatné jméno');
      expect(entry.sections[0].ipa, '[ɦaʊ̯s]');
      expect(entry.sections[0].definitions.first.text, 'dům');
      expect(
        entry.sections[0].definitions.first.examples,
        ['The house was very old. – Dům byl velmi starý.'],
      );
      expect(entry.sections[1].partOfSpeech, 'Sloveso');
      expect(entry.sections[1].ipa, '[ɦaʊ̯z]');
      expect(
        entry.audioUrls,
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/5/55/En-us-house-noun.ogg/En-us-house-noun.ogg.mp3',
        ],
      );
    });

    test('returns null on missing language section or API error', () {
      expect(
        WiktionaryParser.parseCsParseResponse(
          data: {
            'error': {'code': 'missingtitle'},
          },
          headword: 'unknown',
          textLanguageCode: 'cs',
        ),
        isNull,
      );
      expect(
        WiktionaryParser.parseCsParseResponse(
          data: {
            'parse': {
              'title': 'liška',
              'text': '<h2>čeština</h2><h3>podstatné jméno</h3><h4>význam</h4><ol><li>šelma</li></ol>',
            },
          },
          headword: 'liška',
          textLanguageCode: 'en',
        ),
        isNull,
      );
    });

    test('infers language codes from Czech Wiktionary fragment names', () {
      expect(
        WiktionaryParser.parseHtmlSegments(
          '<a href="/wiki/slovo#čeština">slovo</a>',
          defaultLinkLanguageCode: 'en',
        ).first.linkLanguageCode,
        'cs',
      );
      expect(
        WiktionaryParser.parseHtmlSegments(
          '<a href="/wiki/Haus#němčina">Haus</a>',
          defaultLinkLanguageCode: 'cs',
        ).first.linkLanguageCode,
        'de',
      );
      expect(
        WiktionaryParser.parseHtmlSegments(
          '<a href="/wiki/house#angličtina">house</a>',
          defaultLinkLanguageCode: 'cs',
        ).first.linkLanguageCode,
        'en',
      );
      expect(
        WiktionaryParser.parseHtmlSegments(
          '<a href="/wiki/slovo#%C4%8De%C5%A1tina">slovo</a>',
          defaultLinkLanguageCode: 'en',
        ).first.linkLanguageCode,
        'cs',
      );
    });

    test('ignores nested <ol> sub-senses and <ol> inside example lists', () {
      final data = {
        'parse': {
          'title': 'test',
          'text': '''
<h2>čeština</h2>
<h3>podstatné jméno</h3>
<h4>význam</h4>
<ol>
  <li>hlavní význam
    <ol><li>vnořený podvýznam</li></ol>
    <ul><li>příklad<ol><li>vnořený seznam v příkladu</li></ol></li></ul>
  </li>
  <li>druhý význam</li>
</ol>
''',
        },
      };

      final entry = WiktionaryParser.parseCsParseResponse(
        data: data,
        headword: 'test',
        textLanguageCode: 'cs',
      );
      expect(entry, isNotNull);
      final defs = entry!.sections.first.definitions;
      expect(defs.map((d) => d.text).toList(), [
        'hlavní význam',
        'druhý význam',
      ]);
    });
  });

  group('WiktionaryParser (fr.wiktionary.org)', () {
    test('parses French entry with IPA, audio, links, and examples', () {
      final data = {
        'parse': {
          'title': 'renard',
          'text': '''
<h2 id="Français"><span class="wikt-icon sectionlangue" id="fr"><a href="/wiki/Portail:Fran%C3%A7ais">Français</a></span></h2>
<h3 id="Étymologie"><span class="wikt-icon titreetym">Étymologie</span></h3>
<p>Du nom propre Renart.</p>
<h3 id="Nom_commun"><span class="wikt-icon titredef" id="fr-nom-1">Nom commun</span></h3>
<span class="mw-editsection">[modifier | modifier le wikicode]</span>
<p><b>renard</b> <span class="API">\\ʁə.naʁ\\</span></p>
<ol>
  <li><a href="/wiki/mammif%C3%A8re">Mammifère</a> carnivore.
    <ul>
      <li>Un renard court dans la neige.<sup>[1]</sup></li>
    </ul>
  </li>
  <li>Personne rusée.</li>
</ol>
<h3 id="Prononciation"><span class="wikt-icon titrepron">Prononciation</span></h3>
<ul>
  <li><span class="API">\\ʁə.naʁ\\</span> <audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/e/e5/Fr-renard.ogg/Fr-renard.ogg.mp3" type="audio/mpeg" /></audio></li>
</ul>
''',
        },
      };

      final entry = WiktionaryParser.parseFrParseResponse(
        data: data,
        headword: 'renard',
        textLanguageCode: 'fr',
      );
      expect(entry, isNotNull);
      expect(entry!.wiktionaryEdition, 'fr');
      expect(entry.languageCode, 'fr');
      expect(entry.sourceUrl, 'https://fr.wiktionary.org/wiki/renard');
      expect(entry.sections.length, 1);
      expect(entry.sections.first.partOfSpeech, 'Nom commun');
      expect(entry.sections.first.ipa, r'\ʁə.naʁ\');
      expect(entry.sections.first.definitions.length, 2);
      expect(
        entry.sections.first.definitions.first.examples,
        ['Un renard court dans la neige.'],
      );
      expect(
        entry.sections.first.definitions.first.segments
            .where((s) => s.isLink)
            .first
            .linkLanguageCode,
        'fr',
      );
      expect(
        entry.audioUrls,
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/e/e5/Fr-renard.ogg/Fr-renard.ogg.mp3',
        ],
      );
    });

    test('parses English, German, and Czech entries on fr.wiktionary.org', () {
      final enEntry = WiktionaryParser.parseFrParseResponse(
        data: {
          'parse': {
            'title': 'house',
            'text': '''
<h2><span class="wikt-icon sectionlangue" id="en">Anglais</span></h2>
<h3><span class="wikt-icon titredef">Nom commun</span></h3>
<ol><li>Maison.</li></ol>
''',
          },
        },
        headword: 'house',
        textLanguageCode: 'en',
      );
      expect(enEntry?.languageCode, 'en');
      expect(enEntry?.sections.first.definitions.first.text, 'Maison.');

      final deEntry = WiktionaryParser.parseFrParseResponse(
        data: {
          'parse': {
            'title': 'Hund',
            'text': '''
<h2><span class="wikt-icon sectionlangue" id="de">Allemand</span></h2>
<h3><span class="wikt-icon titredef">Nom commun</span></h3>
<ol><li>Chien.</li></ol>
''',
          },
        },
        headword: 'Hund',
        textLanguageCode: 'de',
      );
      expect(deEntry?.languageCode, 'de');
      expect(deEntry?.sections.first.definitions.first.text, 'Chien.');

      final csEntry = WiktionaryParser.parseFrParseResponse(
        data: {
          'parse': {
            'title': 'pes',
            'text': '''
<h2><span class="wikt-icon sectionlangue" id="cs">Tchèque</span></h2>
<h3><span class="wikt-icon titredef">Nom commun</span></h3>
<ol><li>Chien.</li></ol>
''',
          },
        },
        headword: 'pes',
        textLanguageCode: 'cs',
      );
      expect(csEntry?.languageCode, 'cs');
      expect(csEntry?.sections.first.definitions.first.text, 'Chien.');
    });

    test('supports French across EN, DE, and CS Wiktionary parsers and link fragments', () {
      final enParsed = WiktionaryParser.parseEnRestResponse(
        data: {
          'fr': [
            {
              'partOfSpeech': 'Noun',
              'definitions': [
                {'definition': 'fox'},
              ],
            },
          ],
        },
        headword: 'renard',
        textLanguageCode: 'fr',
      );
      expect(enParsed?.languageCode, 'fr');

      final deParsed = WiktionaryParser.parseDeParseResponse(
        data: {
          'parse': {
            'title': 'renard',
            'text': '''
<h2>renard (Französisch)</h2>
<h3>Substantiv, m</h3>
<p>Bedeutungen:</p>
<dl><dd>[1] Fuchs</dd></dl>
''',
          },
        },
        headword: 'renard',
        textLanguageCode: 'fr',
      );
      expect(deParsed?.languageCode, 'fr');

      final csParsed = WiktionaryParser.parseCsParseResponse(
        data: {
          'parse': {
            'title': 'bonjour',
            'text': '''
<h2>francouzština</h2>
<h3>citoslovce</h3>
<h4>význam</h4>
<ol><li>dobrý den</li></ol>
''',
          },
        },
        headword: 'bonjour',
        textLanguageCode: 'fr',
      );
      expect(csParsed?.languageCode, 'fr');

      expect(
        WiktionaryParser.parseHtmlSegments(
          '<a href="/wiki/renard#fr">renard</a>',
          defaultLinkLanguageCode: 'en',
        ).first.linkLanguageCode,
        'fr',
      );
      expect(
        WiktionaryParser.parseHtmlSegments(
          '<a href="/wiki/renard#Franz%C3%B6sisch">renard</a>',
          defaultLinkLanguageCode: 'de',
        ).first.linkLanguageCode,
        'fr',
      );
      expect(
        WiktionaryParser.parseHtmlSegments(
          '<a href="/wiki/renard#francouz%C5%A1tina">renard</a>',
          defaultLinkLanguageCode: 'cs',
        ).first.linkLanguageCode,
        'fr',
      );
      expect(
        WiktionaryParser.parseHtmlSegments(
          '<a href="/wiki/pes#tch%C3%A8que">pes</a>',
          defaultLinkLanguageCode: 'fr',
        ).first.linkLanguageCode,
        'cs',
      );
    });
  });
}
