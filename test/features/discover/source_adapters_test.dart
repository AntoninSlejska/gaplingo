import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/discover/data/global_voices_source_adapter.dart';
import 'package:gaplingo/features/discover/data/mediawiki_source_adapter.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late _MockDio dio;

  setUp(() {
    dio = _MockDio();
  });

  group('MediaWikiSourceAdapter', () {
    const klexikonConfig = LanguageSourceConfig(
      id: 'klexikon',
      name: 'Klexikon',
      description: 'Kids encyclopedia',
      license: 'CC BY-SA 4.0',
      baseUrl: 'https://klexikon.zum.de',
      adapterType: 'mediawiki',
      apiPath: '/api.php',
    );

    const featuredWikiConfig = LanguageSourceConfig(
      id: 'wikipedia',
      name: 'Wikipedia (EN)',
      description: 'Featured Wikipedia',
      license: 'CC BY-SA 4.0',
      baseUrl: 'https://en.wikipedia.org',
      adapterType: 'mediawiki',
      apiPath: '/w/api.php',
      featuredCategory: 'Category:Featured_articles',
    );

    const wikisourceConfig = LanguageSourceConfig(
      id: 'wikisource',
      name: 'Wikisource (DE)',
      description: 'Klassische Fabeln und Literatur.',
      license: 'Public Domain / CC BY-SA',
      baseUrl: 'https://de.wikisource.org',
      adapterType: 'mediawiki',
      apiPath: '/w/api.php',
      featuredCategory: 'Kategorie:Fabel',
      allowEmptyPreviewExtract: true,
      preferHtmlParse: true,
    );

    test('fetchLatest without featuredCategory sends exintro=1, exlimit=20, grnlimit=20, and filters stubs/disambiguations', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          'https://klexikon.zum.de/api.php',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api.php'),
          data: {
            'query': {
              'pages': {
                '1': {
                  'pageid': 1,
                  'title': 'Sonne',
                  'fullurl': 'https://klexikon.zum.de/wiki/Sonne',
                  'extract':
                      'Die Sonne ist ein Stern im Zentrum unseres Sonnensystems und spendet Licht und Wärme für die Erde und alle anderen Planeten.',
                },
                '2': {
                  'pageid': 2,
                  'title': 'Kurz',
                  'extract': 'Zu kurz.',
                },
                '3': {
                  'pageid': 3,
                  'title': 'Bank (Begriffsklärung)',
                  'extract':
                      'Bank bezeichnet verschiedene Dinge im Finanzwesen oder im Park zum Sitzen und Ausruhen für viele Menschen.',
                },
              },
            },
          },
        ),
      );

      final adapter = MediaWikiSourceAdapter(
        config: klexikonConfig,
        languageCode: 'de',
        dio: dio,
      );

      final items = await adapter.fetchLatest(languageCode: 'de');
      expect(items.length, 1);
      expect(items.first.title, 'Sonne');
      expect(items.first.remoteId, '1');

      verify(
        () => dio.get<Map<String, dynamic>>(
          'https://klexikon.zum.de/api.php',
          queryParameters: any(
            named: 'queryParameters',
            that: allOf([
              containsPair('origin', '*'),
              containsPair('exintro', '1'),
              containsPair('exlimit', '20'),
              containsPair('grnlimit', '20'),
            ]),
          ),
        ),
      ).called(1);
    });

    test('fetchLatest with featuredCategory uses categorymembers with random prefix and falls back if < 5 items', () async {
      var callCount = 0;
      when(
        () => dio.get<Map<String, dynamic>>(
          'https://en.wikipedia.org/w/api.php',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((invocation) async {
        callCount++;
        final qp =
            invocation.namedArguments[#queryParameters] as Map<String, dynamic>;
        expect(qp['generator'], 'categorymembers');
        expect(qp['gcmtitle'], 'Category:Featured_articles');
        expect(qp['exintro'], '1');
        expect(qp['exlimit'], '20');

        if (callCount == 1) {
          expect(qp.containsKey('gcmstartsortkeyprefix'), isTrue);
          return Response(
            requestOptions: RequestOptions(path: '/w/api.php'),
            data: {
              'query': {
                'pages': {
                  '101': {
                    'pageid': 101,
                    'title': 'Zebra Finch',
                    'extract':
                        'The zebra finch is the most common estrildid finch of Central Australia and ranges over most of the continent.',
                  },
                },
              },
            },
          );
        }

        expect(qp.containsKey('gcmstartsortkeyprefix'), isFalse);
        return Response(
          requestOptions: RequestOptions(path: '/w/api.php'),
          data: {
            'query': {
              'pages': {
                for (var i = 1; i <= 6; i++)
                  '$i': {
                    'pageid': i,
                    'title': 'Featured Article $i',
                    'extract':
                        'Featured Article $i has a thorough introductory summary with enough characters to clear the stub length threshold.',
                  },
              },
            },
          },
        );
      });

      final adapter = MediaWikiSourceAdapter(
        config: featuredWikiConfig,
        languageCode: 'en',
        dio: dio,
        random: Random(42),
      );

      final items = await adapter.fetchLatest(languageCode: 'en');
      expect(callCount, 2);
      expect(items.length, 6);
    });

    test('Wikisource filters disambiguation pages and uses action=parse directly when preferHtmlParse is true', () async {
      var extractsCalledForFull = false;
      when(
        () => dio.get<Map<String, dynamic>>(
          'https://de.wikisource.org/w/api.php',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((invocation) async {
        final qp =
            invocation.namedArguments[#queryParameters] as Map<String, dynamic>;
        if (qp['generator'] == 'categorymembers') {
          return Response(
            requestOptions: RequestOptions(path: '/w/api.php'),
            data: {
              'query': {
                'pages': {
                  '99': {
                    'pageid': 99,
                    'title': 'The Nose-Tree',
                    'pageprops': {'disambiguation': ''},
                    'extract': 'English-language translations of Der Krautesel include: ...',
                  },
                  for (var i = 1; i <= 5; i++)
                    '$i': {
                      'pageid': i,
                      'title': 'Fabel $i',
                      'fullurl': 'https://de.wikisource.org/wiki/Fabel_$i',
                      'extract': '',
                    },
                },
              },
            },
          );
        }
        if (qp['action'] == 'parse') {
          return Response(
            requestOptions: RequestOptions(path: '/w/api.php'),
            data: {
              'parse': {
                'text': {
                  '*':
                      '<div class="ws-noexport"><div>Header</div></div><table><tr><td>Meta</td></tr></table><p>Der alte und der junge Hase sprachen lange miteinander über den Wald und die Jäger im Winter.</p>',
                },
              },
            },
          );
        }
        extractsCalledForFull = true;
        return Response(
          requestOptions: RequestOptions(path: '/w/api.php'),
          data: {'query': {'pages': {}}},
        );
      });

      final adapter = MediaWikiSourceAdapter(
        config: wikisourceConfig,
        languageCode: 'de',
        dio: dio,
        random: Random(1),
      );

      final previews = await adapter.fetchLatest(languageCode: 'de');
      expect(previews.length, 5);
      expect(previews.any((p) => p.title == 'The Nose-Tree'), isFalse);
      expect(previews.first.excerpt, wikisourceConfig.description);

      final full = await adapter.fetchFull(previews.first);
      expect(extractsCalledForFull, isFalse);
      expect(
        full.body,
        equals(
          'Der alte und der junge Hase sprachen lange miteinander über den Wald und die Jäger im Winter.',
        ),
      );
    });

    test('search and fetchFull parse cleaned MediaWiki text', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          'https://klexikon.zum.de/api.php',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((invocation) async {
        final qp =
            invocation.namedArguments[#queryParameters] as Map<String, dynamic>;
        if (qp['generator'] == 'search') {
          expect(qp['exintro'], '1');
          expect(qp['exlimit'], '20');
          return Response(
            requestOptions: RequestOptions(path: '/api.php'),
            data: {
              'query': {
                'pages': {
                  '10': {
                    'index': 1,
                    'pageid': 10,
                    'title': 'Berlin',
                    'fullurl': 'https://klexikon.zum.de/wiki/Berlin',
                    'extract':
                        'Berlin ist die Hauptstadt der Bundesrepublik Deutschland und hat fast vier Millionen Einwohner in zwölf Bezirken.',
                  },
                },
              },
            },
          );
        }
        return Response(
          requestOptions: RequestOptions(path: '/api.php'),
          data: {
            'query': {
              'pages': {
                '10': {
                  'pageid': 10,
                  'title': 'Berlin',
                  'fullurl': 'https://klexikon.zum.de/wiki/Berlin',
                  'extract':
                      'Berlin ist die Hauptstadt Deutschlands mit vielen Sehenswürdigkeiten, Museen, Flüssen und bekannten Bauwerken[1].\n\n== Einzelnachweise ==\n1. Statistik',
                },
              },
            },
          },
        );
      });

      final adapter = MediaWikiSourceAdapter(
        config: klexikonConfig,
        languageCode: 'de',
        dio: dio,
      );

      final previews = await adapter.search(languageCode: 'de', query: 'Berlin');
      expect(previews.length, 1);
      final full = await adapter.fetchFull(previews.first);
      expect(
        full.body,
        equals(
          'Berlin ist die Hauptstadt Deutschlands mit vielen Sehenswürdigkeiten, Museen, Flüssen und bekannten Bauwerken.',
        ),
      );
    });
  });

  group('GlobalVoicesSourceAdapter', () {
    const config = LanguageSourceConfig(
      id: 'global_voices',
      name: 'Global Voices (EN)',
      description: 'International reporting',
      license: 'CC BY 3.0',
      baseUrl: 'https://globalvoices.org',
      adapterType: 'wordpress',
      apiPath: '/wp-json/wp/v2/posts',
    );

    test('requests per_page=20, cleans HTML, and returns preloaded full body without extra request', () async {
      when(
        () => dio.get<List<dynamic>>(
          'https://globalvoices.org/wp-json/wp/v2/posts',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/wp-json/wp/v2/posts'),
          data: [
            {
              'id': 42,
              'link': 'https://globalvoices.org/2026/01/01/sample-story/',
              'title': {'rendered': 'A &amp; B Story'},
              'excerpt': {'rendered': '<p>Short summary for the story in Global Voices.</p>'},
              'content': {
                'rendered':
                    '<p>First paragraph of the Global Voices report with enough text to pass the length threshold easily.</p><p>Second paragraph follows cleanly.</p>',
              },
            },
          ],
        ),
      );

      final adapter = GlobalVoicesSourceAdapter(
        config: config,
        languageCode: 'en',
        dio: dio,
      );

      final previews = await adapter.fetchLatest(languageCode: 'en');
      expect(previews.length, 1);
      expect(previews.first.title, 'A & B Story');

      verify(
        () => dio.get<List<dynamic>>(
          'https://globalvoices.org/wp-json/wp/v2/posts',
          queryParameters: any(
            named: 'queryParameters',
            that: containsPair('per_page', '20'),
          ),
        ),
      ).called(1);

      final full = await adapter.fetchFull(previews.first);
      expect(full.body, contains('First paragraph'));
      expect(full.body, contains('Second paragraph follows cleanly.'));

      verifyNever(
        () => dio.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      );
    });

    test('MediaWikiSourceAdapter.search passes gsroffset for page > 1 and GlobalVoices handles page > 1 + 400 end-of-feed', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          'https://klexikon.zum.de/api.php',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api.php'),
          data: {
            'query': {
              'pages': {
                '2': {
                  'pageid': 2,
                  'title': 'Mond',
                  'fullurl': 'https://klexikon.zum.de/wiki/Mond',
                  'extract':
                      'Der Mond ist der einzige natürliche Satellit der Erde und umkreist sie in etwa einem Monat.',
                },
              },
            },
          },
        ),
      );

      const mwConfig = LanguageSourceConfig(
        id: 'klexikon',
        name: 'Klexikon',
        description: 'Kids encyclopedia',
        license: 'CC BY-SA 4.0',
        baseUrl: 'https://klexikon.zum.de',
        adapterType: 'mediawiki',
        apiPath: '/api.php',
      );
      final mwAdapter = MediaWikiSourceAdapter(
        config: mwConfig,
        languageCode: 'de',
        dio: dio,
      );
      final mwPage2 = await mwAdapter.search(
        languageCode: 'de',
        query: 'Mond',
        page: 2,
      );
      expect(mwPage2.single.title, 'Mond');
      verify(
        () => dio.get<Map<String, dynamic>>(
          'https://klexikon.zum.de/api.php',
          queryParameters: any(
            named: 'queryParameters',
            that: containsPair('gsroffset', '20'),
          ),
        ),
      ).called(1);

      const gvConfig = LanguageSourceConfig(
        id: 'global_voices',
        name: 'Global Voices (EN)',
        description: 'International reporting',
        license: 'CC BY 3.0',
        baseUrl: 'https://globalvoices.org',
        adapterType: 'wordpress',
        apiPath: '/wp-json/wp/v2/posts',
      );
      when(
        () => dio.get<List<dynamic>>(
          'https://globalvoices.org/wp-json/wp/v2/posts',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((invocation) async {
        final qp =
            invocation.namedArguments[#queryParameters] as Map<String, dynamic>;
        if (qp['page'] == '3') {
          throw DioException(
            requestOptions: RequestOptions(path: '/wp-json/wp/v2/posts'),
            response: Response(
              requestOptions: RequestOptions(path: '/wp-json/wp/v2/posts'),
              statusCode: 400,
            ),
            type: DioExceptionType.badResponse,
          );
        }
        return Response(
          requestOptions: RequestOptions(path: '/wp-json/wp/v2/posts'),
          data: [
            {
              'id': 43,
              'link': 'https://globalvoices.org/2026/01/02/page-2/',
              'title': {'rendered': 'Page Two Story'},
              'excerpt': {'rendered': '<p>Summary for page two article.</p>'},
              'content': {
                'rendered':
                    '<p>Body text for page two article in Global Voices with enough characters to pass the minimum length filter.</p>',
              },
            },
          ],
        );
      });

      final gvAdapter = GlobalVoicesSourceAdapter(
        config: gvConfig,
        languageCode: 'en',
        dio: dio,
      );
      final gvPage2 = await gvAdapter.fetchLatest(languageCode: 'en', page: 2);
      expect(gvPage2.single.title, 'Page Two Story');

      final gvPage3 = await gvAdapter.fetchLatest(languageCode: 'en', page: 3);
      expect(gvPage3, isEmpty);
    });
  });
}
