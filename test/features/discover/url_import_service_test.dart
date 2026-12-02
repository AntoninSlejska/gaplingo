import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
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
      fallbackLanguageCode: 'fr',
    );
    expect(frWiki.title, 'Soleil');
    expect(frWiki.body, contains('fr.wikipedia.org'));

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'not-a-valid-url',
        fallbackLanguageCode: 'en',
      ),
      throwsFormatException,
    );

    await expectLater(
      () => service.fetchArticleFromUrl(
        rawUrl: 'https://example.com/article',
        fallbackLanguageCode: 'en',
      ),
      throwsUnsupportedError,
    );
  });
}
