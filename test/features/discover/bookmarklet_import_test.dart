import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/features/discover/data/bookmarklet_import.dart';
import 'package:gaplingo/features/discover/data/public_url_validator.dart';

void main() {
  group('BookmarkletImport', () {
    test('encodes and decodes payload round-trip', () {
      const original = BookmarkletPayload(
        title: 'Example Article',
        body:
            'This is a public article extracted directly in the browser tab without any server.',
        sourceUrl: 'https://example.org/article',
        sourceName: 'Example Org',
        languageCode: 'en',
      );
      final encoded = BookmarkletImport.encodePayload(original);
      expect(encoded.contains('='), isFalse);

      final decoded = BookmarkletImport.decodePayload(encoded);
      expect(decoded.title, original.title);
      expect(decoded.body, original.body);
      expect(decoded.sourceUrl, original.sourceUrl);
      expect(decoded.sourceName, original.sourceName);
      expect(decoded.languageCode, 'en');
    });

    test('normalizes languageCode subtags and ignores invalid values', () {
      final encodedSubtag = BookmarkletImport.encodePayload(
        const BookmarkletPayload(
          title: 'Subtag Article',
          body: 'Article body with regional language tag like en-US.',
          sourceUrl: 'https://example.org/subtag',
          languageCode: 'en-US',
        ),
      );
      expect(BookmarkletImport.decodePayload(encodedSubtag).languageCode, 'en');

      final invalidLangJson = base64Url
          .encode(
            utf8.encode(
              jsonEncode({
                't': 'Invalid Lang',
                'b': 'Some text body here for testing invalid language code.',
                'u': 'https://example.org/article',
                'l': '12345',
              }),
            ),
          )
          .replaceAll('=', '');
      expect(BookmarkletImport.decodePayload(invalidLangJson).languageCode, isNull);
    });

    test('rejects invalid and private-URL payloads', () {
      expect(
        () => BookmarkletImport.decodePayload(''),
        throwsFormatException,
      );
      expect(
        () => BookmarkletImport.decodePayload('not-valid-base64!!!'),
        throwsFormatException,
      );
      expect(
        () => BookmarkletImport.decodePayload('a' * (BookmarkletImport.maxEncodedChars + 1)),
        throwsFormatException,
      );

      final privateJson = base64Url
          .encode(
            utf8.encode(
              jsonEncode({
                't': 'Local',
                'b': 'Some text body here for testing private URLs.',
                'u': 'http://127.0.0.1/secret',
              }),
            ),
          )
          .replaceAll('=', '');

      expect(
        () => BookmarkletImport.decodePayload(privateJson),
        throwsA(
          isA<UrlImportException>().having(
            (e) => e.kind,
            'kind',
            UrlImportErrorKind.privateNetworkBlocked,
          ),
        ),
      );
    });

    test('normalizeAppBaseUrl strips fragments, queries, and index.html', () {
      expect(
        BookmarkletImport.normalizeAppBaseUrl(
          'http://localhost:8913/#/import-text',
        ),
        'http://localhost:8913/',
      );
      expect(
        BookmarkletImport.normalizeAppBaseUrl(
          'https://www.slejska.eu/gaplingo/#/import-text?foo=1',
        ),
        'https://www.slejska.eu/gaplingo/',
      );
      expect(
        BookmarkletImport.normalizeAppBaseUrl(
          'https://www.slejska.eu/gaplingo/index.html#/import-text',
        ),
        'https://www.slejska.eu/gaplingo/',
      );
      expect(
        BookmarkletImport.normalizeAppBaseUri(
          Uri.parse('http://localhost:8913/#/import-text'),
        ),
        'http://localhost:8913/',
      );
    });

    test('buildBookmarkletScript generates hash-fragment javascript snippet', () {
      final script = BookmarkletImport.buildBookmarkletScript(
        appBaseUrl: 'http://localhost:8913/#/import-text',
      );
      expect(script.startsWith('javascript:(function(){'), isTrue);
      expect(script, contains('"http://localhost:8913/"'));
      expect(script, contains('#/import-text?b='));
      expect(script, isNot(contains('#/#/')));
      expect(script, contains('textContent'));
      expect(script, isNot(contains('innerText')));
      expect(script, contains('window.open'));
      expect(script, isNot(contains('location.href=')));
      expect(script, contains('document.documentElement.lang'));
      expect(script, contains('[role=menu]'));
      expect(script, contains('[role=toolbar]'));
      expect(script, contains('[itemprop=articleBody]'));
      expect(
        script,
        isNot(contains('aside,form,svg')),
      );
      expect(script, contains('querySelectorAll("form")'));
    });

    test('extractUrlFromSharedInput parses Chrome-style text payloads', () {
      final fromText = BookmarkletImport.extractUrlFromSharedInput(
        text: 'Interesting Story https://example.org/story.',
      );
      expect(fromText.url, 'https://example.org/story');
      expect(fromText.text, isNull);

      final explicitShort = BookmarkletImport.extractUrlFromSharedInput(
        url: 'https://example.org/direct',
        text: 'Read this https://example.org/direct',
      );
      expect(explicitShort.url, 'https://example.org/direct');
      expect(explicitShort.text, isNull);

      final explicitLong = BookmarkletImport.extractUrlFromSharedInput(
        url: 'https://example.org/direct',
        text:
            'This is a long enough shared article excerpt from the page https://example.org/direct',
      );
      expect(explicitLong.url, 'https://example.org/direct');
      expect(
        explicitLong.text,
        'This is a long enough shared article excerpt from the page',
      );

      final noUrl = BookmarkletImport.extractUrlFromSharedInput(
        text: 'Plain paragraph text without any URL included.',
      );
      expect(noUrl.url, isNull);
      expect(noUrl.text, 'Plain paragraph text without any URL included.');

      final multilineEmbedded = BookmarkletImport.extractUrlFromSharedInput(
        text:
            'First paragraph about language learning with enough text.\r\n\r\n'
            'Second paragraph continuing the topic cleanly.\n\n'
            'https://example.org/multiline',
      );
      expect(multilineEmbedded.url, 'https://example.org/multiline');
      expect(
        multilineEmbedded.text,
        'First paragraph about language learning with enough text.\n\n'
        'Second paragraph continuing the topic cleanly.',
      );

      final multilineExplicit = BookmarkletImport.extractUrlFromSharedInput(
        url: 'https://example.org/explicit',
        text:
            'First paragraph copied from a mobile browser page.\n\n\n'
            'Second paragraph with trailing link https://example.org/explicit',
      );
      expect(multilineExplicit.url, 'https://example.org/explicit');
      expect(
        multilineExplicit.text,
        'First paragraph copied from a mobile browser page.\n\n'
        'Second paragraph with trailing link',
      );
    });

    test('buildIosShortcutUrlTemplate normalizes base URL', () {
      expect(
        BookmarkletImport.buildIosShortcutUrlTemplate(
          appBaseUrl: 'https://www.slejska.eu/gaplingo/#/import-text?foo=1',
        ),
        'https://www.slejska.eu/gaplingo/#/import-text?autoFetch=1&url=',
      );
    });
  });
}
