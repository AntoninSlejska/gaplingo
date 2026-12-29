import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/discover/data/public_url_validator.dart';
import 'package:gaplingo/features/discover/data/url_import_service.dart';

class _UrlFakeAdapter implements HttpClientAdapter {
  _UrlFakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);
}

ResponseBody _jsonBody(Object payload) {
  return ResponseBody.fromString(
    jsonEncode(payload),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

ResponseBody _htmlBody(
  String html, {
  int status = 200,
  String contentType = 'text/html; charset=utf-8',
}) {
  return ResponseBody.fromString(
    html,
    status,
    headers: {
      Headers.contentTypeHeader: [contentType],
    },
  );
}

void main() {
  final packs = {
    'en': const LanguagePack(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
      textDirection: 'ltr',
      quickChars: [],
      readabilityMetric: 'flesch',
      abbreviations: [],
      wordlists: {},
      sources: [
        LanguageSourceConfig(
          id: 'wikipedia',
          name: 'Wikipedia (EN)',
          description: 'Featured articles',
          license: 'CC BY-SA 4.0',
          baseUrl: 'https://en.wikipedia.org',
          adapterType: 'mediawiki',
          apiPath: '/w/api.php',
        ),
      ],
    ),
    'de': const LanguagePack(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
      textDirection: 'ltr',
      quickChars: [],
      readabilityMetric: 'amstad',
      abbreviations: [],
      wordlists: {},
      sources: [
        LanguageSourceConfig(
          id: 'klexikon',
          name: 'Klexikon',
          description: 'Kinderlexikon',
          license: 'CC BY-SA 4.0',
          baseUrl: 'https://klexikon.zum.de',
          adapterType: 'mediawiki',
          apiPath: '/api.php',
        ),
      ],
    ),
  };

  test('UrlImportService fetches configured English, cross-language, and dynamic MediaWiki URLs',
      () async {
    final dio = Dio()
      ..httpClientAdapter = _UrlFakeAdapter((options) async {
        final host = options.uri.host;
        final titles = options.uri.queryParameters['titles'] ?? '';
        return _jsonBody({
          'query': {
            'pages': {
              '10': {
                'pageid': 10,
                'title': titles.replaceAll('_', ' '),
                'fullurl': 'https://$host/wiki/$titles',
                'extract':
                    'This sample article from $host provides clean reading paragraphs for language learners to study and enjoy.',
              },
            },
          },
        });
      });

    final service = UrlImportService(dio: dio, packs: packs);

    final enWiki = await service.fetchArticleFromUrl(
      rawUrl: 'https://en.wikipedia.org/wiki/Solar_System',
      fallbackLanguageCode: 'en',
    );
    expect(enWiki.sourceName, 'Wikipedia (EN)');
    expect(enWiki.title, 'Solar System');
    expect(enWiki.body, contains('en.wikipedia.org'));

    final klexikon = await service.fetchArticleFromUrl(
      rawUrl: 'https://klexikon.zum.de/wiki/Sonne',
      fallbackLanguageCode: 'en',
    );
    expect(klexikon.sourceName, 'Klexikon');
    expect(klexikon.languageCode, 'de');

    final frWiki = await service.fetchArticleFromUrl(
      rawUrl: 'https://fr.wikipedia.org/wiki/Soleil',
      fallbackLanguageCode: 'en',
    );
    expect(frWiki.languageCode, 'fr');
    expect(frWiki.title, 'Soleil');
    expect(frWiki.body, contains('fr.wikipedia.org'));

    final frVikidia = await service.fetchArticleFromUrl(
      rawUrl: 'https://fr.vikidia.org/wiki/Soleil',
      fallbackLanguageCode: 'en',
    );
    expect(frVikidia.languageCode, 'fr');
    expect(frVikidia.title, 'Soleil');
    expect(frVikidia.body, contains('fr.vikidia.org'));

    final csWiki = await service.fetchArticleFromUrl(
      rawUrl: 'https://cs.wikipedia.org/wiki/Praha',
      fallbackLanguageCode: 'en',
    );
    expect(csWiki.languageCode, 'cs');
    expect(csWiki.title, 'Praha');

    final csWikisource = await service.fetchArticleFromUrl(
      rawUrl: 'https://cs.wikisource.org/wiki/Kytice',
      fallbackLanguageCode: 'en',
    );
    expect(csWikisource.languageCode, 'cs');
    expect(csWikisource.title, 'Kytice');

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'not-a-valid-url',
        fallbackLanguageCode: 'en',
      ),
      throwsFormatException,
    );
  });

  test('UrlImportService fetches generic public HTML article with attribution',
      () async {
    final dio = Dio()
      ..httpClientAdapter = _UrlFakeAdapter((options) async {
        expect(options.method, 'GET');
        expect(options.extra['withCredentials'], isFalse);
        return _htmlBody('''
        <html lang="de">
          <head>
            <meta property="og:title" content="Lernen im Alltag">
            <meta property="og:site_name" content="Beispielblog">
            <meta name="author" content="Max Mustermann">
          </head>
          <body>
            <article>
              <p>Kurze Texte aus dem Alltag helfen dabei, neue Strukturen und Vokabeln sicher zu wiederholen.</p>
              <p>Alle importierten Inhalte bleiben ausschließlich lokal auf deinem Gerät gespeichert.</p>
            </article>
          </body>
        </html>
        ''');
      });

    final service = UrlImportService(dio: dio, packs: packs);
    final article = await service.fetchArticleFromUrl(
      rawUrl: 'https://beispielblog.example/lernen-im-alltag',
      fallbackLanguageCode: 'en',
    );

    expect(article.sourceId, 'web_url');
    expect(article.sourceName, 'Beispielblog');
    expect(article.sourceUrl, 'https://beispielblog.example/lernen-im-alltag');
    expect(article.languageCode, 'de');
    expect(article.title, 'Lernen im Alltag');
    expect(article.author, 'Max Mustermann');
    expect(article.license, UrlImportService.personalStudyLicense);
    expect(article.body, contains('Kurze Texte aus dem Alltag'));
  });

  test('UrlImportService blocks private IPs, paywall HTTP statuses, and non-HTML MIME types',
      () async {
    final dio = Dio()
      ..httpClientAdapter = _UrlFakeAdapter((options) async {
        if (options.uri.path == '/paywall') {
          return _htmlBody('<html><body>Login</body></html>', status: 403);
        }
        if (options.uri.path == '/payment') {
          return _htmlBody('<html><body>Subscribe</body></html>', status: 402);
        }
        if (options.uri.path == '/doc.pdf') {
          return _htmlBody('%PDF-1.4', contentType: 'application/pdf');
        }
        return _htmlBody('<html><body></body></html>');
      });

    final service = UrlImportService(dio: dio, packs: packs);

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'http://127.0.0.1/internal',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.privateNetworkBlocked,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.org/paywall',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.paywallOrLoginRequired,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.org/payment',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.paywallOrLoginRequired,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.org/doc.pdf',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.unsupportedContentType,
        ),
      ),
    );
  });

  test('UrlImportService validates redirects before connecting and enforces streaming byte cap',
      () async {
    final requestedHosts = <String>[];
    final dio = Dio()
      ..httpClientAdapter = _UrlFakeAdapter((options) async {
        requestedHosts.add(options.uri.host);
        if (options.uri.path == '/redirect-private') {
          return ResponseBody.fromString(
            '',
            302,
            headers: {
              'location': ['http://127.0.0.1/secret'],
            },
          );
        }
        if (options.uri.path == '/redirect-login') {
          return ResponseBody.fromString(
            '',
            302,
            headers: {
              'location': ['https://example.org/login'],
            },
          );
        }
        if (options.uri.path == '/huge') {
          return _htmlBody('a' * (UrlImportService.maxHtmlBytes + 10));
        }
        if (options.uri.path == '/too-large-status') {
          return _htmlBody('too large', status: 413);
        }
        if (options.uri.path == '/unsupported-status') {
          return _htmlBody('bad type', status: 415);
        }
        return _htmlBody('<html><body></body></html>');
      });

    final service = UrlImportService(dio: dio, packs: packs);

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.org/redirect-private',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.privateNetworkBlocked,
        ),
      ),
    );
    expect(requestedHosts, isNot(contains('127.0.0.1')));

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.org/redirect-login',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.paywallOrLoginRequired,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.org/huge',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.responseTooLarge,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.org/too-large-status',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.responseTooLarge,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.org/unsupported-status',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.unsupportedContentType,
        ),
      ),
    );
  });

  test('UrlImportService fetches Wikisource URLs with percent-encoded non-ASCII titles',
      () async {
    String? requestedPage;
    final dio = Dio()
      ..httpClientAdapter = _UrlFakeAdapter((options) async {
        expect(options.uri.host, 'en.wikisource.org');
        expect(options.uri.path, '/w/api.php');
        expect(options.uri.queryParameters['action'], 'parse');
        requestedPage = options.uri.queryParameters['page'];
        return _jsonBody({
          'parse': {
            'title': requestedPage,
            'text': {
              '*':
                  '<div class="mw-parser-output"><p>We had now reached the summit of the loftiest crag, and for some minutes the old man seemed too exhausted to speak.</p></div>',
            },
          },
        });
      });

    final wikisourcePacks = {
      'en': const LanguagePack(
        code: 'en',
        nativeName: 'English',
        englishName: 'English',
        textDirection: 'ltr',
        quickChars: [],
        readabilityMetric: 'flesch',
        abbreviations: [],
        wordlists: {},
        sources: [
          LanguageSourceConfig(
            id: 'wikisource',
            name: 'Wikisource (EN)',
            description: 'Public domain books',
            license: 'Public Domain / CC BY-SA',
            baseUrl: 'https://en.wikisource.org',
            adapterType: 'mediawiki',
            apiPath: '/w/api.php',
            preferHtmlParse: true,
          ),
        ],
      ),
    };

    final service = UrlImportService(dio: dio, packs: wikisourcePacks);
    final chapter = await service.fetchArticleFromUrl(
      rawUrl:
          'https://en.wikisource.org/wiki/Tales_(Poe)/A_Descent_into_the_Maelstr%C3%B6m',
      fallbackLanguageCode: 'en',
    );

    expect(requestedPage, 'Tales (Poe)/A Descent into the Maelström');
    expect(chapter.title, 'Tales (Poe)/A Descent into the Maelström');
    expect(chapter.body, contains('loftiest crag'));
  });

  test('UrlImportService web CORS fallback uses proxy final URL and error kind headers',
      () async {
    final dio = Dio()
      ..httpClientAdapter = _UrlFakeAdapter((options) async {
        if (options.uri.host != 'proxy.example.workers.dev') {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          );
        }
        final target = options.uri.queryParameters['url'] ?? '';
        if (target.endsWith('/ok')) {
          return ResponseBody.fromString(
            '''
            <html lang="en">
              <head><meta property="og:title" content="Canonical Story"></head>
              <body><article><p>This article was fetched through the ephemeral proxy with a canonical redirect header preserved.</p></article></body>
            </html>
            ''',
            200,
            headers: {
              Headers.contentTypeHeader: ['text/html; charset=utf-8'],
              'x-gaplingo-final-url': ['https://news.example.org/canonical-story'],
            },
          );
        }
        if (target.endsWith('/paywall')) {
          return ResponseBody.fromString(
            'Page requires login or subscription.',
            403,
            headers: {
              Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
              'x-gaplingo-error-kind': ['paywall'],
            },
          );
        }
        if (target.endsWith('/private')) {
          return ResponseBody.fromString(
            'Private or local addresses are blocked.',
            403,
            headers: {
              Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
              'x-gaplingo-error-kind': ['private_url'],
            },
          );
        }
        if (target.endsWith('/redirect-login')) {
          return ResponseBody.fromString(
            '<html><body><p>Please sign in to read the rest of this story today.</p></body></html>',
            200,
            headers: {
              Headers.contentTypeHeader: ['text/html; charset=utf-8'],
              'x-gaplingo-final-url': ['https://news.example.org/login'],
            },
          );
        }
        return _htmlBody('<html><body></body></html>', status: 502);
      });

    final service = UrlImportService(
      dio: dio,
      packs: packs,
      corsProxyBaseUrl: 'https://proxy.example.workers.dev',
      isWebOverride: true,
    );
    expect(service.hasCorsProxy, isTrue);

    final ok = await service.fetchArticleFromUrl(
      rawUrl: 'https://news.example.org/ok',
      fallbackLanguageCode: 'en',
    );
    expect(ok.title, 'Canonical Story');
    expect(ok.sourceUrl, 'https://news.example.org/canonical-story');

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://news.example.org/paywall',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.paywallOrLoginRequired,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://news.example.org/private',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.privateNetworkBlocked,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://news.example.org/redirect-login',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.paywallOrLoginRequired,
        ),
      ),
    );
  });

  test('UrlImportService falls back to WordPress REST API on web CORS block',
      () async {
    final dio = Dio()
      ..httpClientAdapter = _UrlFakeAdapter((options) async {
        if (options.uri.path == '/wp-json/wp/v2/posts') {
          final slug = options.uri.queryParameters['slug'];
          if (slug == 'apollo-8-photos') {
            return _jsonBody([
              {
                'link': 'https://universemagazine.com/en/apollo-8-photos/',
                'title': {'rendered': 'Apollo 8&#8217;s archival photos'},
                'content': {
                  'rendered':
                      '<p>Astronauts returning to Earth in December 1968 photographed the upper atmosphere clearly.</p>'
                      '<p>Archival researchers reviewed those images decades later for subtle atmospheric flashes.</p>',
                  'protected': false,
                },
              },
            ]);
          }
          if (slug == 'protected-story') {
            return _jsonBody([
              {
                'link': 'https://universemagazine.com/en/protected-story/',
                'title': {'rendered': 'Protected Story'},
                'content': {'rendered': '', 'protected': true},
              },
            ]);
          }
          if (slug == 'malformed-post') {
            return _jsonBody([
              {
                'link': 'https://universemagazine.com/en/malformed-post/',
                'title': 123,
                'content': 'not-a-map',
              },
            ]);
          }
          return ResponseBody.fromString('Not found', 404);
        }
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });

    final service = UrlImportService(
      dio: dio,
      packs: packs,
      isWebOverride: true,
    );

    final article = await service.fetchArticleFromUrl(
      rawUrl: 'https://universemagazine.com/en/apollo-8-photos/',
      fallbackLanguageCode: 'de',
    );
    expect(article.sourceName, 'universemagazine.com');
    expect(article.languageCode, 'en');
    expect(article.title, 'Apollo 8’s archival photos');
    expect(article.body, contains('Archival researchers reviewed'));

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://universemagazine.com/en/protected-story/',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.paywallOrLoginRequired,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://universemagazine.com/en/malformed-post/',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.corsBlocked,
        ),
      ),
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://universemagazine.com/en/not-wp-post/',
        fallbackLanguageCode: 'en',
      ),
      throwsA(
        isA<UrlImportException>().having(
          (e) => e.kind,
          'kind',
          UrlImportErrorKind.corsBlocked,
        ),
      ),
    );
  });
}
