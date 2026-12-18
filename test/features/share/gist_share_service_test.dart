import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/features/share/data/gist_share_service.dart';
import 'package:gaplingo/features/share/domain/share_payload.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late GistShareService service;

  setUpAll(() {
    registerFallbackValue(Options());
  });

  setUp(() {
    mockDio = MockDio();
    service = GistShareService(mockDio);
  });

  group('GistShareService', () {
    test('fetchCollectionFromGist parses gaplingo-collection.json', () async {
      const gistId = '0123456789abcdef0123456789abcdef';
      final collectionJson = jsonEncode({
        'v': 1,
        'kind': 'collection',
        'languageCode': 'de',
        'title': 'German Readings',
        'config': {
          'exerciseType': 'articles',
          'density': 'standard',
          'paragraphsPerPart': 3,
        },
        'items': [
          {
            'chapterOrder': 0,
            'title': 'Part One',
            'body': 'Der Apfel liegt auf dem Tisch.',
          },
        ],
      });

      when(
        () => mockDio.get<Map<String, dynamic>>(
          'https://api.github.com/gists/$gistId',
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/gists/$gistId'),
          statusCode: 200,
          data: {
            'id': gistId,
            'files': {
              'gaplingo-collection.json': {
                'content': collectionJson,
                'truncated': false,
              },
            },
          },
        ),
      );

      final result = await service.fetchCollectionFromGist(gistId);
      expect(result.title, 'German Readings');
      expect(result.languageCode, 'de');
      expect(result.config?.exerciseType, 'articles');
      expect(result.items, hasLength(1));
      expect(result.items.first.body, 'Der Apfel liegt auf dem Tisch.');
    });

    test('fetchCollectionFromGist falls back to raw_url when truncated',
        () async {
      const gistId = '0123456789abcdef0123456789abcdef';
      const rawUrl = 'https://gist.githubusercontent.com/user/$gistId/raw';
      final collectionJson = jsonEncode({
        'v': 1,
        'kind': 'collection',
        'languageCode': 'en',
        'title': 'Large Collection',
        'items': [
          {'chapterOrder': 0, 'title': 'Intro', 'body': 'A long story.'},
        ],
      });

      when(
        () => mockDio.get<Map<String, dynamic>>(
          'https://api.github.com/gists/$gistId',
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/gists/$gistId'),
          statusCode: 200,
          data: {
            'id': gistId,
            'files': {
              'gaplingo-collection.json': {
                'truncated': true,
                'raw_url': rawUrl,
              },
            },
          },
        ),
      );

      when(
        () => mockDio.get<String>(
          rawUrl,
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<String>(
          requestOptions: RequestOptions(path: rawUrl),
          statusCode: 200,
          data: collectionJson,
        ),
      );

      final result = await service.fetchCollectionFromGist(gistId);
      expect(result.title, 'Large Collection');
      expect(result.items.single.title, 'Intro');
    });

    test('publishCollectionToGist posts collection JSON with auth header',
        () async {
      const gistId = 'fedcba9876543210fedcba9876543210';
      const payload = SharedCollectionPayload(
        languageCode: 'de',
        title: 'Shared Set',
        items: [
          SharedCollectionItem(
            chapterOrder: 0,
            title: 'Text 1',
            body: 'Die Katze schlaeft.',
          ),
        ],
      );

      when(
        () => mockDio.post<Map<String, dynamic>>(
          'https://api.github.com/gists',
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/gists'),
          statusCode: 201,
          data: {
            'id': gistId,
            'html_url': 'https://gist.github.com/$gistId',
          },
        ),
      );

      final result = await service.publishCollectionToGist(
        payload: payload,
        token: 'ghp_testtoken123',
        isPublic: false,
      );

      expect(result.gistId, gistId);
      expect(result.htmlUrl, 'https://gist.github.com/$gistId');
      expect(
        result.shareUrl,
        'https://www.slejska.eu/gaplingo/#/share?gist=$gistId',
      );
    });

    test('fetchCollectionFromGist rejects invalid gist ID', () async {
      expect(
        () => service.fetchCollectionFromGist('../../users/octocat'),
        throwsA(isA<GistShareException>()),
      );
      verifyNever(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      );
    });

    test('fetchCollectionFromGist rejects untrusted raw_url host', () async {
      const gistId = '0123456789abcdef0123456789abcdef';
      when(
        () => mockDio.get<Map<String, dynamic>>(
          'https://api.github.com/gists/$gistId',
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/gists/$gistId'),
          statusCode: 200,
          data: {
            'id': gistId,
            'files': {
              'gaplingo-collection.json': {
                'truncated': true,
                'raw_url': 'https://evil.example/payload.json',
              },
            },
          },
        ),
      );

      expect(
        () => service.fetchCollectionFromGist(gistId),
        throwsA(isA<GistShareException>()),
      );
    });
  });
}
