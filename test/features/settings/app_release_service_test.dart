import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/features/settings/data/app_release_service.dart';
import 'package:gaplingo/features/settings/presentation/settings_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final _AdapterHandler handler;
  int requestCount = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount += 1;
    return handler(options);
  }
}

ResponseBody _jsonListBody(List<dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('AppReleaseService', () {
    test('fetchLatestRelease skips drafts and parses pre-releases', () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        expect(
          options.uri.toString(),
          startsWith(AppReleaseService.releasesApiUrl),
        );
        expect(options.queryParameters['per_page'], 5);
        return _jsonListBody([
          {
            'tag_name': 'v1.0.0-alpha.3',
            'html_url':
                'https://github.com/AntoninSlejska/gaplingo/releases/tag/v1.0.0-alpha.3',
            'draft': true,
            'prerelease': true,
          },
          {
            'tag_name': 'v1.0.0-alpha.2',
            'html_url':
                'https://github.com/AntoninSlejska/gaplingo/releases/tag/v1.0.0-alpha.2',
            'name': 'GapLingo v1.0.0-alpha.2',
            'draft': false,
            'prerelease': true,
            'published_at': '2026-12-04T12:00:00Z',
          },
        ], 200);
      });
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);

      final release = await service.fetchLatestRelease();

      expect(release, isNotNull);
      expect(release!.tagName, 'v1.0.0-alpha.2');
      expect(
        release.htmlUrl.toString(),
        'https://github.com/AntoninSlejska/gaplingo/releases/tag/v1.0.0-alpha.2',
      );
      expect(release.name, 'GapLingo v1.0.0-alpha.2');
      expect(release.isPrerelease, isTrue);
      expect(release.publishedAt, DateTime.utc(2026, 12, 4, 12, 0, 0));
    });

    test('fetchLatestRelease returns null on error or empty response', () async {
      final errorAdapter = _FakeHttpClientAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });
      final errorService =
          AppReleaseService(dio: Dio()..httpClientAdapter = errorAdapter);
      expect(await errorService.fetchLatestRelease(), isNull);

      final emptyAdapter =
          _FakeHttpClientAdapter((_) async => _jsonListBody(const [], 200));
      final emptyService =
          AppReleaseService(dio: Dio()..httpClientAdapter = emptyAdapter);
      expect(await emptyService.fetchLatestRelease(), isNull);
    });

    test('compareVersions detects upToDate, devBuild, and updateAvailable', () {
      expect(
        AppReleaseService.compareVersions('v1.0.0-alpha.2', 'v1.0.0-alpha.2'),
        ReleaseComparison.upToDate,
      );
      expect(
        AppReleaseService.compareVersions('1.0.0-alpha.2', 'v1.0.0-alpha.2'),
        ReleaseComparison.upToDate,
      );
      expect(
        AppReleaseService.compareVersions(
          'v1.0.0-alpha.2-dev.4b31015',
          'v1.0.0-alpha.2',
        ),
        ReleaseComparison.devBuild,
      );
      expect(
        AppReleaseService.compareVersions('v1.0.0-alpha.2', 'v1.0.0-alpha.3'),
        ReleaseComparison.updateAvailable,
      );
    });
  });

  group('SettingsScreen version and release tiles', () {
    Future<void> pumpSettingsScreen(
      WidgetTester tester, {
      required String currentVersion,
      required AppReleaseService releaseService,
      List<Uri>? launchedUris,
    }) async {
      SharedPreferences.setMockInitialValues({
        'has_completed_onboarding': true,
        'ui_locale_code': 'en',
        'target_language_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await db.close();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            languagePacksProvider.overrideWith((ref) async => const {}),
            currentAppVersionProvider.overrideWithValue(currentVersion),
            appReleaseServiceProvider.overrideWithValue(releaseService),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: SettingsScreen(
              onLaunchUrl: (uri) async {
                launchedUris?.add(uri);
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows installed version and up-to-date latest release, opens release URL',
        (tester) async {
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonListBody([
          {
            'tag_name': 'v1.0.0-alpha.2',
            'html_url':
                'https://github.com/AntoninSlejska/gaplingo/releases/tag/v1.0.0-alpha.2',
            'draft': false,
            'prerelease': true,
          },
        ], 200),
      );
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);
      final launchedUris = <Uri>[];

      await pumpSettingsScreen(
        tester,
        currentVersion: 'v1.0.0-alpha.2',
        releaseService: service,
        launchedUris: launchedUris,
      );

      await tester.scrollUntilVisible(find.text('Installed Version'), 200);
      await tester.ensureVisible(find.text('Installed Version'));
      await tester.pumpAndSettle();
      expect(find.text('Installed Version'), findsOneWidget);
      expect(find.text('v1.0.0-alpha.2'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Latest Release'), 200);
      await tester.ensureVisible(find.text('Latest Release'));
      await tester.pumpAndSettle();
      expect(find.text('Latest Release'), findsOneWidget);
      expect(find.text('v1.0.0-alpha.2 · Up to date'), findsOneWidget);
      expect(
        find.text('GapLingo v1.0.0-alpha.2 (MIT License)'),
        findsOneWidget,
      );

      await tester.tap(find.text('Latest Release'));
      await tester.pump();

      expect(launchedUris, [
        Uri.parse(
          'https://github.com/AntoninSlejska/gaplingo/releases/tag/v1.0.0-alpha.2',
        ),
      ]);
    });

    testWidgets('highlights update available when a newer release exists',
        (tester) async {
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonListBody([
          {
            'tag_name': 'v1.0.0-alpha.3',
            'html_url':
                'https://github.com/AntoninSlejska/gaplingo/releases/tag/v1.0.0-alpha.3',
            'draft': false,
            'prerelease': true,
          },
        ], 200),
      );
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);

      await pumpSettingsScreen(
        tester,
        currentVersion: 'v1.0.0-alpha.2',
        releaseService: service,
      );

      await tester.scrollUntilVisible(find.text('Latest Release'), 200);
      await tester.ensureVisible(find.text('Latest Release'));
      await tester.pumpAndSettle();
      expect(find.text('Installed Version'), findsOneWidget);
      expect(find.text('v1.0.0-alpha.2'), findsOneWidget);
      expect(find.text('v1.0.0-alpha.3 · Update available'), findsOneWidget);
    });

    testWidgets('shows offline fallback, opens releases page, and refreshes on demand',
        (tester) async {
      var failFirst = true;
      final adapter = _FakeHttpClientAdapter((options) async {
        if (failFirst) {
          failFirst = false;
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          );
        }
        return _jsonListBody([
          {
            'tag_name': 'v1.0.0-alpha.2',
            'html_url':
                'https://github.com/AntoninSlejska/gaplingo/releases/tag/v1.0.0-alpha.2',
            'draft': false,
            'prerelease': true,
          },
        ], 200);
      });
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);
      final launchedUris = <Uri>[];

      await pumpSettingsScreen(
        tester,
        currentVersion: 'v1.0.0-alpha.2',
        releaseService: service,
        launchedUris: launchedUris,
      );

      await tester.scrollUntilVisible(find.text('Latest Release'), 200);
      await tester.ensureVisible(find.text('Latest Release'));
      await tester.pumpAndSettle();
      expect(find.text('v1.0.0-alpha.2'), findsOneWidget);
      expect(
        find.text('Unavailable offline · Tap to view GitHub Releases'),
        findsOneWidget,
      );

      await tester.tap(find.text('Latest Release'));
      await tester.pump();
      expect(launchedUris, [SettingsScreen.releasesUri]);

      await tester.tap(find.byTooltip('Check for latest release'));
      await tester.pumpAndSettle();

      expect(adapter.requestCount, 2);
      expect(find.text('v1.0.0-alpha.2 · Up to date'), findsOneWidget);
    });
  });
}
