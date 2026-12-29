import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/features/dictionary/data/wiktionary_service.dart';

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final _AdapterHandler handler;
  final List<Uri> requestedUris = [];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedUris.add(options.uri);
    return handler(options);
  }
}

ResponseBody _jsonBody(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  group('WiktionaryService', () {
    test('English lookup tries lowercase first, falls back to original case, and caches',
        () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/running')) {
          return _jsonBody({
            'en': [
              {
                'partOfSpeech': 'Verb',
                'definitions': [
                  {'definition': 'present participle of run'},
                ],
              },
            ],
          }, 200);
        }
        if (path.endsWith('/germany')) {
          return _jsonBody({'title': 'Not found.'}, 404);
        }
        if (path.endsWith('/Germany')) {
          return _jsonBody({
            'en': [
              {
                'partOfSpeech': 'Proper noun',
                'definitions': [
                  {'definition': 'A country in Central Europe.'},
                ],
              },
            ],
          }, 200);
        }
        return _jsonBody({'title': 'Not found.'}, 404);
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final service = WiktionaryService(dio: dio);

      final running = await service.lookup(
        word: 'Running,',
        textLanguageCode: 'en',
        uiLocaleCode: 'en',
      );
      expect(running?.headword, 'running');
      expect(adapter.requestedUris.length, 1);

      // Cached repeat call issues no extra request.
      final runningCached = await service.lookup(
        word: 'Running',
        textLanguageCode: 'en',
        uiLocaleCode: 'en',
      );
      expect(runningCached?.headword, 'running');
      expect(adapter.requestedUris.length, 1);

      final germany = await service.lookup(
        word: 'Germany',
        textLanguageCode: 'en',
        uiLocaleCode: 'en',
      );
      expect(germany?.headword, 'Germany');
      expect(adapter.requestedUris[1].path.endsWith('/germany'), isTrue);
      expect(adapter.requestedUris[2].path.endsWith('/Germany'), isTrue);
    });

    test('German lookup tries exact case first and falls back to lowercase', () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/Haus')) {
          return _jsonBody({
            'de': [
              {
                'partOfSpeech': 'Noun',
                'definitions': [
                  {'definition': 'house'},
                ],
              },
            ],
          }, 200);
        }
        if (path.endsWith('/geht')) {
          return _jsonBody({
            'de': [
              {
                'partOfSpeech': 'Verb',
                'definitions': [
                  {'definition': 'third-person singular present of gehen'},
                ],
              },
            ],
          }, 200);
        }
        return _jsonBody({'title': 'Not found.'}, 404);
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final service = WiktionaryService(dio: dio);

      final haus = await service.lookup(
        word: 'Haus',
        textLanguageCode: 'de',
        uiLocaleCode: 'en',
      );
      expect(haus?.headword, 'Haus');
      expect(adapter.requestedUris.single.path.endsWith('/Haus'), isTrue);

      final geht = await service.lookup(
        word: 'Geht',
        textLanguageCode: 'de',
        uiLocaleCode: 'en',
      );
      expect(geht?.headword, 'geht');
      expect(adapter.requestedUris[1].path.endsWith('/Geht'), isTrue);
      expect(adapter.requestedUris[2].path.endsWith('/geht'), isTrue);
    });

    test('German UI queries de.wiktionary first and falls back to en.wiktionary',
        () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        final host = options.uri.host;
        final page = options.uri.queryParameters['page'];
        if (host == 'de.wiktionary.org' && page == 'Haus') {
          return _jsonBody({
            'parse': {
              'title': 'Haus',
              'text': '''
<h2>Haus (Deutsch)</h2>
<h3>Substantiv, n</h3>
<p>Bedeutungen:</p>
<dl><dd>[1] <a href="/wiki/Geb%C3%A4ude">Gebäude</a> zum Wohnen</dd></dl>
''',
            },
          }, 200);
        }
        if (host == 'de.wiktionary.org') {
          return _jsonBody({
            'error': {'code': 'missingtitle'},
          }, 200);
        }
        if (host == 'en.wiktionary.org' && options.uri.path.endsWith('/serendipity')) {
          return _jsonBody({
            'en': [
              {
                'partOfSpeech': 'Noun',
                'definitions': [
                  {'definition': 'Fortunate discovery.'},
                ],
              },
            ],
          }, 200);
        }
        return _jsonBody({}, 404);
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final service = WiktionaryService(dio: dio);

      final haus = await service.lookup(
        word: 'Haus',
        textLanguageCode: 'de',
        uiLocaleCode: 'de',
      );
      expect(haus?.wiktionaryEdition, 'de');
      expect(adapter.requestedUris.first.host, 'de.wiktionary.org');

      final fallback = await service.lookup(
        word: 'serendipity',
        textLanguageCode: 'en',
        uiLocaleCode: 'de',
      );
      expect(fallback?.wiktionaryEdition, 'en');
      expect(
        adapter.requestedUris.any((u) => u.host == 'en.wiktionary.org'),
        isTrue,
      );
    });

    test('lookupEnAudioUrls parses EN pronunciation audio, caches result, and returns empty on 404',
        () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        final page = options.uri.queryParameters['page'];
        if (options.uri.host == 'en.wiktionary.org' &&
            options.uri.path.endsWith('/w/api.php') &&
            page == 'water') {
          return _jsonBody({
            'parse': {
              'title': 'water',
              'text': '''
<h2>English</h2>
<audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/En-uk-water.ogg/En-uk-water.ogg.mp3" type="audio/mpeg" /></audio>
''',
            },
          }, 200);
        }
        return _jsonBody({}, 404);
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final service = WiktionaryService(dio: dio);

      final urls = await service.lookupEnAudioUrls(
        headword: 'water',
        textLanguageCode: 'en',
      );
      expect(
        urls,
        [
          'https://upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/En-uk-water.ogg/En-uk-water.ogg.mp3',
        ],
      );
      expect(adapter.requestedUris.length, 1);

      // Repeat call uses cache with no extra request.
      final cached = await service.lookupEnAudioUrls(
        headword: 'water',
        textLanguageCode: 'en',
      );
      expect(cached, urls);
      expect(adapter.requestedUris.length, 1);

      // 404 returns empty list cleanly.
      final missing = await service.lookupEnAudioUrls(
        headword: 'unknownword',
        textLanguageCode: 'en',
      );
      expect(missing, isEmpty);
    });

    test('Czech UI queries cs.wiktionary first and falls back to en.wiktionary',
        () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        final host = options.uri.host;
        final page = options.uri.queryParameters['page'];
        if (host == 'cs.wiktionary.org' && page == 'liška') {
          return _jsonBody({
            'parse': {
              'title': 'liška',
              'text': '''
<h2>čeština</h2>
<h3>podstatné jméno</h3>
<h4>význam</h4>
<ol><li><a href="/wiki/rod">rod</a> psovitých šelem</li></ol>
''',
            },
          }, 200);
        }
        if (host == 'cs.wiktionary.org') {
          return _jsonBody({
            'error': {'code': 'missingtitle'},
          }, 200);
        }
        if (host == 'en.wiktionary.org' &&
            options.uri.path.endsWith('/serendipity')) {
          return _jsonBody({
            'en': [
              {
                'partOfSpeech': 'Noun',
                'definitions': [
                  {'definition': 'Fortunate discovery.'},
                ],
              },
            ],
          }, 200);
        }
        return _jsonBody({}, 404);
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final service = WiktionaryService(dio: dio);

      final liska = await service.lookup(
        word: 'liška',
        textLanguageCode: 'cs',
        uiLocaleCode: 'cs',
      );
      expect(liska?.wiktionaryEdition, 'cs');
      expect(liska?.sections.first.definitions.first.text, 'rod psovitých šelem');
      expect(adapter.requestedUris.first.host, 'cs.wiktionary.org');

      final fallback = await service.lookup(
        word: 'serendipity',
        textLanguageCode: 'en',
        uiLocaleCode: 'cs',
      );
      expect(fallback?.wiktionaryEdition, 'en');
      expect(
        adapter.requestedUris.any((u) => u.host == 'en.wiktionary.org'),
        isTrue,
      );

      expect(
        WiktionaryService.fallbackWebUrl(
          word: 'liška',
          uiLocaleCode: 'cs',
        ).toString(),
        'https://cs.wiktionary.org/wiki/li%C5%A1ka',
      );
    });

    test('French elision candidates keep lexicalized forms first and append stems', () {
      expect(
        WiktionaryService.lookupCandidates("l'école", 'fr'),
        ["l'école", 'école'],
      );
      expect(
        WiktionaryService.lookupCandidates("d'eau", 'fr'),
        ["d'eau", 'eau'],
      );
      expect(
        WiktionaryService.lookupCandidates("c'est", 'fr'),
        ["c'est", 'est'],
      );
      expect(
        WiktionaryService.lookupCandidates("L’école", 'fr'),
        ['l’école', 'L’école', 'école'],
      );
      expect(
        WiktionaryService.lookupCandidates("aujourd'hui", 'fr'),
        ["aujourd'hui"],
      );
    });

    test('French UI queries fr.wiktionary first and falls back to en.wiktionary',
        () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        final host = options.uri.host;
        final page = options.uri.queryParameters['page'];
        if (host == 'fr.wiktionary.org' && page == 'école') {
          return _jsonBody({
            'parse': {
              'title': 'école',
              'text': '''
<h2><span class="wikt-icon sectionlangue" id="fr">Français</span></h2>
<h3><span class="wikt-icon titredef">Nom commun</span></h3>
<ol><li>Établissement d'enseignement.</li></ol>
''',
            },
          }, 200);
        }
        if (host == 'fr.wiktionary.org') {
          return _jsonBody({
            'error': {'code': 'missingtitle'},
          }, 200);
        }
        if (host == 'en.wiktionary.org' &&
            options.uri.path.endsWith('/serendipity')) {
          return _jsonBody({
            'en': [
              {
                'partOfSpeech': 'Noun',
                'definitions': [
                  {'definition': 'Fortunate discovery.'},
                ],
              },
            ],
          }, 200);
        }
        return _jsonBody({}, 404);
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final service = WiktionaryService(dio: dio);

      final ecole = await service.lookup(
        word: "l'école",
        textLanguageCode: 'fr',
        uiLocaleCode: 'fr',
      );
      expect(ecole?.wiktionaryEdition, 'fr');
      expect(ecole?.headword, 'école');
      expect(adapter.requestedUris.first.host, 'fr.wiktionary.org');

      final fallback = await service.lookup(
        word: 'serendipity',
        textLanguageCode: 'en',
        uiLocaleCode: 'fr',
      );
      expect(fallback?.wiktionaryEdition, 'en');
      expect(
        adapter.requestedUris.any((u) => u.host == 'en.wiktionary.org'),
        isTrue,
      );

      expect(
        WiktionaryService.fallbackWebUrl(
          word: 'école',
          uiLocaleCode: 'fr',
        ).toString(),
        'https://fr.wiktionary.org/wiki/%C3%A9cole',
      );
    });
  });
}
