import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/discover/data/mediawiki_source_adapter.dart';
import 'package:gaplingo/features/discover/data/text_cleaner.dart';
import 'package:gaplingo/features/discover/domain/text_source_adapter.dart';

class _FakeMediaWikiHttpAdapter implements HttpClientAdapter {
  _FakeMediaWikiHttpAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }
}

void main() {
  group('TextCleaner.extractWikisourceChapters', () {
    test('extracts ordered subpage chapters from Wikisource TOC table and skips namespaces/redlinks', () {
      const html = '''
<div class="mw-parser-output">
  <p>1846. [ENTERED AT STATIONERS' HALL.] CONTENTS.</p>
  <table>
    <tr><th></th><th>PAGE</th></tr>
    <tr><td><a href="/wiki/Tales_(Poe)/The_Gold-Bug">The Gold-Bug</a></td><td>1</td></tr>
    <tr><td><a href="/wiki/Tales_(Poe)/The_Black_Cat">The Black Cat</a></td><td>37</td></tr>
    <tr><td><a class="new" href="/wiki/Tales_(Poe)/Missing_Tale">Missing Tale</a></td><td>99</td></tr>
    <tr><td><a href="/wiki/Author:Edgar_Allan_Poe">Edgar Allan Poe</a></td><td></td></tr>
    <tr><td><a href="/wiki/Tales_(Poe)">Tales (Poe)</a></td><td></td></tr>
  </table>
</div>
''';
      final chapters = TextCleaner.extractWikisourceChapters(
        html,
        pageTitle: 'Tales (Poe)',
        baseUrl: 'https://en.wikisource.org',
        cleanedProseBody: '1846.\n\n[ENTERED AT STATIONERS\' HALL.]\n\nCONTENTS.',
      );

      expect(chapters.length, 2);
      expect(chapters[0].order, 0);
      expect(chapters[0].title, 'The Gold-Bug');
      expect(
        chapters[0].sourceUrl,
        'https://en.wikisource.org/wiki/Tales_(Poe)/The_Gold-Bug',
      );
      expect(chapters[1].order, 1);
      expect(chapters[1].title, 'The Black Cat');
      expect(
        chapters[1].sourceUrl,
        'https://en.wikisource.org/wiki/Tales_(Poe)/The_Black_Cat',
      );
    });

    test('falls back to general links on short TOC stubs and strips #fragment', () {
      const html = '''
<div class="mw-parser-output">
  <p>CONTENTS</p>
  <ul>
    <li><a href="/wiki/Papuan_Fairy_Tales/How_Manu_Stole_the_Fire#ix">How Manu Stole the Fire</a></li>
    <li><a href="/wiki/The_Story_of_the_Bird">The Story of the Bird</a></li>
  </ul>
</div>
''';
      final chapters = TextCleaner.extractWikisourceChapters(
        html,
        pageTitle: 'Papuan Fairy Tales',
        baseUrl: 'https://en.wikisource.org',
        cleanedProseBody: 'CONTENTS',
      );

      expect(chapters.length, 2);
      expect(
        chapters.first.sourceUrl,
        'https://en.wikisource.org/wiki/Papuan_Fairy_Tales/How_Manu_Stole_the_Fire',
      );
      expect(
        chapters[1].sourceUrl,
        'https://en.wikisource.org/wiki/The_Story_of_the_Bird',
      );

      const generalStubHtml = '''
<div class="mw-parser-output">
  <p>CONTENTS</p>
  <ul>
    <li><a href="/wiki/How_Manu_Stole_the_Fire#ix">How Manu Stole the Fire</a></li>
    <li><a href="/wiki/The_Story_of_the_Bird#top">The Story of the Bird</a></li>
  </ul>
</div>
''';
      final generalChapters = TextCleaner.extractWikisourceChapters(
        generalStubHtml,
        pageTitle: 'Papuan Fairy Tales',
        baseUrl: 'https://en.wikisource.org',
        cleanedProseBody: 'CONTENTS',
      );
      expect(generalChapters.length, 2);
      expect(
        generalChapters[0].sourceUrl,
        'https://en.wikisource.org/wiki/How_Manu_Stole_the_Fire',
      );
      expect(
        generalChapters[1].sourceUrl,
        'https://en.wikisource.org/wiki/The_Story_of_the_Bird',
      );
    });

    test('ignores ordinary inline links in long prose articles without subpages', () {
      const html = '''
<div class="mw-parser-output">
  <p>This is a full-length prose article about <a href="/wiki/London">London</a> and <a href="/wiki/Poetry">Poetry</a>.</p>
</div>
''';
      final longBody = List.filled(80, 'word').join(' ');
      final chapters = TextCleaner.extractWikisourceChapters(
        html,
        pageTitle: 'Essay on Style',
        baseUrl: 'https://en.wikisource.org',
        cleanedProseBody: longBody,
      );
      expect(chapters, isEmpty);
    });
  });

  group('MediaWikiSourceAdapter', () {
    test('fetchFull extracts chapters and fetchByUrl resolves multi-segment subpage paths', () async {
      final requestedPages = <String?>[];
      final dio = Dio();
      dio.httpClientAdapter = _FakeMediaWikiHttpAdapter((options) {
        final action = options.queryParameters['action'];
        if (action == 'parse') {
          final page = (options.queryParameters['pageid'] ??
              options.queryParameters['page']) as String?;
          requestedPages.add(page);
          if (page == 'Tales (Poe)' || page == 'Tales_(Poe)') {
            return ResponseBody.fromString(
              jsonEncode({
                'parse': {
                  'title': 'Tales (Poe)',
                  'text': {
                    '*': '''
<div class="mw-parser-output">
  <p>1846. CONTENTS.</p>
  <table>
    <tr><td><a href="/wiki/Tales_(Poe)/The_Gold-Bug">The Gold-Bug</a></td><td>1</td></tr>
    <tr><td><a href="/wiki/Tales_(Poe)/The_Black_Cat">The Black Cat</a></td><td>37</td></tr>
  </table>
</div>
''',
                  },
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }

          if (page == 'Tales (Poe)/The Gold-Bug' ||
              page == 'Tales_(Poe)/The_Gold-Bug') {
            return ResponseBody.fromString(
              jsonEncode({
                'parse': {
                  'title': 'Tales (Poe)/The Gold-Bug',
                  'text': {
                    '*': '''
<div class="mw-parser-output">
  <p>Many years ago, I contracted an intimacy with a certain William Legrand. He was of an ancient Huguenot family, and had once been wealthy.</p>
  <p>The island is a very singular one, consisting of little else than the sea sand, and is about three miles long.</p>
</div>
''',
                  },
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
        }
        return ResponseBody.fromString('{}', 404);
      });

      final adapter = MediaWikiSourceAdapter(
        config: const LanguageSourceConfig(
          id: 'wikisource_en',
          name: 'Wikisource (EN)',
          description: 'Public domain books',
          license: 'Public Domain / CC BY-SA',
          baseUrl: 'https://en.wikisource.org',
          preferHtmlParse: true,
        ),
        languageCode: 'en',
        dio: dio,
      );

      final book = await adapter.fetchFull(
        const RemoteTextPreview(
          sourceId: 'wikisource_en',
          sourceName: 'Wikisource (EN)',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)',
          languageCode: 'en',
          title: 'Tales (Poe)',
          excerpt: 'CONTENTS',
          license: 'Public Domain / CC BY-SA',
          remoteId: 'Tales (Poe)',
        ),
      );

      expect(book.hasChapters, isTrue);
      expect(book.isCollectionOnly, isTrue);
      expect(book.chapters.length, 2);
      expect(book.chapters.first.title, 'The Gold-Bug');

      final chapter = await adapter.fetchByUrl(
        languageCode: 'en',
        sourceUrl: book.chapters.first.sourceUrl,
      );

      expect(chapter.title, 'Tales (Poe)/The Gold-Bug');
      expect(chapter.body, contains('William Legrand'));
      expect(requestedPages.last, contains('Tales'));
      expect(requestedPages.last, contains('The Gold-Bug'));
    });

    test('Wikisource feed filters chapters, rolls up parent collections, drops non-collection parents, and preserves standalone texts', () async {
      final dio = Dio();
      dio.httpClientAdapter = _FakeMediaWikiHttpAdapter((options) {
        final qp = options.queryParameters;
        if (qp['generator'] == 'search') {
          return ResponseBody.fromString(
            jsonEncode({
              'query': {
                'pages': {
                  '1': {
                    'index': 1,
                    'pageid': 1,
                    'title': 'The Face and the Mask/The Raid on Mellish',
                    'fullurl':
                        'https://en.wikisource.org/wiki/The_Face_and_the_Mask/The_Raid_on_Mellish',
                    'extract': '',
                  },
                  '2': {
                    'index': 2,
                    'pageid': 2,
                    'title': 'The Face and the Mask/Ringamy\'s Convert',
                    'fullurl':
                        'https://en.wikisource.org/wiki/The_Face_and_the_Mask/Ringamy%27s_Convert',
                    'extract': '',
                  },
                  '3': {
                    'index': 3,
                    'pageid': 3,
                    'title': 'Harper\'s Magazine/A Failure',
                    'fullurl':
                        'https://en.wikisource.org/wiki/Harper%27s_Magazine/A_Failure',
                    'extract': '',
                  },
                  '4': {
                    'index': 4,
                    'pageid': 4,
                    'title': 'Facino Cane',
                    'fullurl': 'https://en.wikisource.org/wiki/Facino_Cane',
                    'extract':
                        'I once used to live in a little street near the Place de la Bastille where an old blind musician told his story.',
                  },
                  '5': {
                    'index': 5,
                    'pageid': 5,
                    'title': 'Tales (Poe)',
                    'fullurl': 'https://en.wikisource.org/wiki/Tales_(Poe)',
                    'extract': '',
                    'links': List.generate(
                      12,
                      (i) => {'ns': 0, 'title': 'Tales (Poe)/Story ${i + 1}'},
                    ),
                  },
                },
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        if (qp['titles'] != null) {
          final titles = (qp['titles'] as String).split('|');
          final pages = <String, dynamic>{};
          for (var i = 0; i < titles.length; i++) {
            final t = titles[i];
            if (t == 'The Face and the Mask') {
              pages['10$i'] = {
                'pageid': 100 + i,
                'title': 'The Face and the Mask',
                'fullurl': 'https://en.wikisource.org/wiki/The_Face_and_the_Mask',
                'extract': '',
                'links': [
                  {'ns': 0, 'title': 'The Face and the Mask/The Raid on Mellish'},
                  {'ns': 0, 'title': 'The Face and the Mask/Ringamy\'s Convert'},
                  {'ns': 0, 'title': 'The Face and the Mask/A New Explosive'},
                ],
              };
            } else if (t == 'Harper\'s Magazine') {
              pages['10$i'] = {
                'pageid': 100 + i,
                'title': 'Harper\'s Magazine',
                'fullurl': 'https://en.wikisource.org/wiki/Harper%27s_Magazine',
                'extract': '',
                'links': [
                  {'ns': 0, 'title': 'Harper\'s'},
                ],
              };
            }
          }
          return ResponseBody.fromString(
            jsonEncode({'query': {'pages': pages}}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });

      final wikisourceAdapter = MediaWikiSourceAdapter(
        config: const LanguageSourceConfig(
          id: 'wikisource',
          name: 'Wikisource (EN)',
          description: 'Classic short stories, fables, and essays.',
          license: 'Public Domain / CC BY-SA',
          baseUrl: 'https://en.wikisource.org',
          featuredCategory: 'Category:Short_stories',
          allowEmptyPreviewExtract: true,
          preferHtmlParse: true,
        ),
        languageCode: 'en',
        dio: dio,
      );

      final feed = await wikisourceAdapter.search(
        languageCode: 'en',
        query: 'tales',
      );

      // Zero chapter subpages and zero non-collection parents appear.
      expect(feed.any((p) => p.title.contains('/')), isFalse);
      expect(feed.any((p) => p.title == 'Harper\'s Magazine'), isFalse);

      expect(
        feed.map((p) => p.title).toList(),
        ['The Face and the Mask', 'Facino Cane', 'Tales (Poe)'],
      );
      expect(feed[0].isCollection, isTrue);
      expect(feed[0].estimatedChapterCount, 3);
      expect(feed[1].isCollection, isFalse);
      expect(feed[1].estimatedChapterCount, isNull);
      expect(feed[2].isCollection, isTrue);
      expect(feed[2].estimatedChapterCount, 12);
    });

    test('non-Wikisource adapters preserve titles containing slashes without rolling up', () async {
      final dio = Dio();
      dio.httpClientAdapter = _FakeMediaWikiHttpAdapter((options) {
        return ResponseBody.fromString(
          jsonEncode({
            'query': {
              'pages': {
                '1': {
                  'pageid': 1,
                  'title': 'AC/DC',
                  'fullurl': 'https://en.wikipedia.org/wiki/AC/DC',
                  'extract':
                      'AC/DC are an Australian rock band formed in Sydney in 1973 by Scottish-born brothers Malcolm and Angus Young.',
                },
              },
            },
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final wikiAdapter = MediaWikiSourceAdapter(
        config: const LanguageSourceConfig(
          id: 'wikipedia',
          name: 'Wikipedia (EN)',
          description: 'Full English encyclopedia',
          license: 'CC BY-SA 4.0',
          baseUrl: 'https://en.wikipedia.org',
          preferHtmlParse: false,
        ),
        languageCode: 'en',
        dio: dio,
      );

      final results = await wikiAdapter.search(
        languageCode: 'en',
        query: 'AC/DC',
      );
      expect(results.length, 1);
      expect(results.single.title, 'AC/DC');
      expect(results.single.isCollection, isFalse);
    });

    test('fetchByUrl handles percent-encoded non-ASCII, raw Unicode, and literal percent titles', () async {
      const tocHtml = '''
<div class="mw-parser-output">
  <table>
    <tr><td><a href="/wiki/Tales_(Poe)/The_Gold-Bug">The Gold-Bug</a></td><td>1</td></tr>
    <tr><td><a href="/wiki/Tales_(Poe)/A_Descent_into_the_Maelstr%C3%B6m">A Descent into the Maelström</a></td><td>140</td></tr>
  </table>
</div>
''';
      final extractedChapters = TextCleaner.extractWikisourceChapters(
        tocHtml,
        pageTitle: 'Tales (Poe)',
        baseUrl: 'https://en.wikisource.org',
      );
      expect(extractedChapters.length, 2);
      expect(
        extractedChapters[1].sourceUrl,
        'https://en.wikisource.org/wiki/Tales_(Poe)/A_Descent_into_the_Maelstr%C3%B6m',
      );

      final requestedPages = <String?>[];
      final dio = Dio();
      dio.httpClientAdapter = _FakeMediaWikiHttpAdapter((options) {
        final qp = options.queryParameters;
        if (qp['action'] == 'parse') {
          final page = qp['page'] as String?;
          requestedPages.add(page);
          return ResponseBody.fromString(
            jsonEncode({
              'parse': {
                'title': page,
                'text': {
                  '*':
                      '<div class="mw-parser-output"><p>We had now reached the summit of the loftiest crag, and for some minutes the old man seemed too exhausted to speak.</p></div>',
                },
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });

      final adapter = MediaWikiSourceAdapter(
        config: const LanguageSourceConfig(
          id: 'wikisource',
          name: 'Wikisource (EN)',
          description: 'Public domain books',
          license: 'Public Domain / CC BY-SA',
          baseUrl: 'https://en.wikisource.org',
          preferHtmlParse: true,
        ),
        languageCode: 'en',
        dio: dio,
      );

      final encoded = await adapter.fetchByUrl(
        languageCode: 'en',
        sourceUrl: extractedChapters[1].sourceUrl,
      );
      expect(encoded.title, 'Tales (Poe)/A Descent into the Maelström');
      expect(encoded.body, contains('loftiest crag'));

      final rawUnicode = await adapter.fetchByUrl(
        languageCode: 'en',
        sourceUrl:
            'https://en.wikisource.org/wiki/Tales_(Poe)/A_Descent_into_the_Maelström',
      );
      expect(rawUnicode.title, 'Tales (Poe)/A Descent into the Maelström');

      final literalPercent = await adapter.fetchByUrl(
        languageCode: 'en',
        sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/100%25_Pure',
      );
      expect(literalPercent.title, 'Tales (Poe)/100% Pure');

      expect(
        requestedPages,
        [
          'Tales (Poe)/A Descent into the Maelström',
          'Tales (Poe)/A Descent into the Maelström',
          'Tales (Poe)/100% Pure',
        ],
      );
    });
  });
}
