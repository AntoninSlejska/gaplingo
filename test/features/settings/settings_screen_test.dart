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

  Future<SharedPreferences> pumpSettings(
    WidgetTester tester, {
    required bool isPlayStoreBuild,
    required AppReleaseService releaseService,
    List<Uri>? launchedUris,
    VoidCallback? onOpenTutorial,
    double? initialFontScale,
    ThemeData? theme,
  }) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'font_scale': ?initialFontScale,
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
          theme: theme ?? AppTheme.dark(),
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
    return prefs;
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

  group('SettingsScreen font size preview', () {
    testWidgets('renders default preview using reading theme styling',
        (tester) async {
      final adapter = _CountingHttpClientAdapter();
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);

      await pumpSettings(
        tester,
        isPlayStoreBuild: true,
        releaseService: service,
        theme: AppTheme.sepia(),
      );

      final previewTextFinder =
          find.byKey(const Key('settings_font_size_preview_text'));
      await tester.scrollUntilVisible(previewTextFinder, 200);
      await tester.ensureVisible(previewTextFinder);
      await tester.pumpAndSettle();

      expect(find.text('Applies to reading texts and exercises.'), findsOneWidget);
      expect(find.text('Preview'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);

      final previewText = tester.widget<Text>(previewTextFinder);
      expect(previewText.style?.fontSize, closeTo(17.0, 0.01));
      expect(previewText.style?.color, ReadingThemeExtension.sepia.paperText);

      final previewBox = tester.widget<Container>(
        find.byKey(const Key('settings_font_size_preview_box')),
      );
      final decoration = previewBox.decoration as BoxDecoration;
      expect(decoration.color, ReadingThemeExtension.sepia.paperBg);
    });

    testWidgets('updates preview font size live when dragging slider',
        (tester) async {
      final adapter = _CountingHttpClientAdapter();
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);

      final prefs = await pumpSettings(
        tester,
        isPlayStoreBuild: true,
        releaseService: service,
      );

      final sliderFinder = find.byKey(const Key('settings_font_size_slider'));
      final previewTextFinder =
          find.byKey(const Key('settings_font_size_preview_text'));
      await tester.scrollUntilVisible(sliderFinder, 200);
      await tester.ensureVisible(sliderFinder);
      await tester.pumpAndSettle();

      await tester.drag(sliderFinder, const Offset(400, 0));
      await tester.pumpAndSettle();

      expect(find.text('140%'), findsOneWidget);
      expect(
        tester.widget<Text>(previewTextFinder).style?.fontSize,
        closeTo(17 * 1.4, 0.01),
      );
      expect(prefs.getDouble('font_scale'), closeTo(1.4, 0.01));

      await tester.drag(sliderFinder, const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(find.text('85%'), findsOneWidget);
      expect(
        tester.widget<Text>(previewTextFinder).style?.fontSize,
        closeTo(17 * 0.85, 0.01),
      );
    });

    testWidgets('respects persisted initial font scale', (tester) async {
      final adapter = _CountingHttpClientAdapter();
      final service = AppReleaseService(dio: Dio()..httpClientAdapter = adapter);

      await pumpSettings(
        tester,
        isPlayStoreBuild: true,
        releaseService: service,
        initialFontScale: 1.2,
      );

      final previewTextFinder =
          find.byKey(const Key('settings_font_size_preview_text'));
      await tester.scrollUntilVisible(previewTextFinder, 200);
      await tester.ensureVisible(previewTextFinder);
      await tester.pumpAndSettle();

      expect(find.text('120%'), findsOneWidget);
      expect(
        tester.widget<Text>(previewTextFinder).style?.fontSize,
        closeTo(17 * 1.2, 0.01),
      );
    });
  });
}
