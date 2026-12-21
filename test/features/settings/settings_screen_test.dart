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

class _CountingHttpClientAdapter implements HttpClientAdapter {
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
    return ResponseBody.fromString(
      jsonEncode([
        {
          'tag_name': 'v1.0.0-beta.1',
          'html_url':
              'https://github.com/AntoninSlejska/gaplingo/releases/tag/v1.0.0-beta.1',
          'draft': false,
          'prerelease': true,
        },
      ]),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    required bool isPlayStoreBuild,
    required AppReleaseService releaseService,
    List<Uri>? launchedUris,
    VoidCallback? onOpenTutorial,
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
          currentAppVersionProvider.overrideWithValue('v1.0.0-beta.1'),
          isPlayStoreBuildProvider.overrideWithValue(isPlayStoreBuild),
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
            onOpenTutorial: onOpenTutorial,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('SettingsScreen Play Store compliance', () {
    testWidgets('shows Latest Release tile for non-Play builds',
        (tester) async {
      final adapter = _CountingHttpClientAdapter();
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);

      await pumpSettings(
        tester,
        isPlayStoreBuild: false,
        releaseService: service,
      );

      await tester.scrollUntilVisible(find.text('Latest Release'), 200);
      await tester.ensureVisible(find.text('Latest Release'));
      await tester.pumpAndSettle();

      expect(find.text('Latest Release'), findsOneWidget);
      expect(adapter.requestCount, 1);
    });

    testWidgets('hides Latest Release tile and skips fetch for Play builds',
        (tester) async {
      final adapter = _CountingHttpClientAdapter();
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);

      await pumpSettings(
        tester,
        isPlayStoreBuild: true,
        releaseService: service,
      );

      await tester.scrollUntilVisible(find.text('Privacy Policy'), 200);
      await tester.ensureVisible(find.text('Privacy Policy'));
      await tester.pumpAndSettle();

      expect(find.text('Latest Release'), findsNothing);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(adapter.requestCount, 0);
    });

    testWidgets('Privacy Policy tile opens hosted privacy policy URL',
        (tester) async {
      final adapter = _CountingHttpClientAdapter();
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);
      final launchedUris = <Uri>[];

      await pumpSettings(
        tester,
        isPlayStoreBuild: true,
        releaseService: service,
        launchedUris: launchedUris,
      );

      await tester.scrollUntilVisible(find.text('Privacy Policy'), 200);
      await tester.ensureVisible(find.text('Privacy Policy'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Privacy Policy'));
      await tester.pump();

      expect(launchedUris, [
        Uri.parse('https://www.slejska.eu/gaplingo/privacy.html'),
      ]);
    });

    testWidgets('Interactive Tutorial tile renders and triggers callback',
        (tester) async {
      final adapter = _CountingHttpClientAdapter();
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);
      var opened = false;

      await pumpSettings(
        tester,
        isPlayStoreBuild: true,
        releaseService: service,
        onOpenTutorial: () => opened = true,
      );

      await tester.scrollUntilVisible(find.text('Interactive Tutorial'), 200);
      await tester.ensureVisible(find.text('Interactive Tutorial'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Interactive Tutorial'));
      await tester.pump();

      expect(opened, isTrue);
    });
  });
}
