import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/features/discover/data/bookmarklet_import.dart';
import 'package:gaplingo/features/discover/data/public_url_validator.dart';
import 'package:gaplingo/features/discover/data/url_import_service.dart';
import 'package:gaplingo/features/discover/domain/text_source_adapter.dart';
import 'package:gaplingo/features/library/presentation/import_platform_capabilities.dart';
import 'package:gaplingo/features/library/presentation/import_text_screen.dart';
import 'package:gaplingo/features/reader/presentation/reader_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubUrlImportService extends UrlImportService {
  _StubUrlImportService(this._handler)
      : super(dio: Dio(), packs: const {});

  final Future<RemoteTextFull> Function(String rawUrl, String fallbackLang)
      _handler;

  @override
  Future<RemoteTextFull> fetchArticleFromUrl({
    required String rawUrl,
    required String fallbackLanguageCode,
  }) =>
      _handler(rawUrl, fallbackLanguageCode);
}

void main() {
  late AppDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
    });
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase(NativeDatabase.memory());
    await db.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildHarness({
    required Widget screen,
    required UrlImportService urlService,
    ImportPlatformCapabilities capabilities = const ImportPlatformCapabilities(
      isWeb: true,
      targetPlatform: TargetPlatform.macOS,
    ),
  }) {
    final router = GoRouter(
      initialLocation: '/import-text',
      routes: [
        GoRoute(
          path: '/library',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('Library Screen')),
          ),
        ),
        GoRoute(
          path: '/import-text',
          builder: (_, _) => screen,
        ),
        GoRoute(
          path: '/reader/:id',
          builder: (_, state) => Scaffold(
            body: Center(child: Text('Reader ${state.pathParameters['id']}')),
          ),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        languagePacksProvider.overrideWith((_) async => const {}),
        urlImportServiceProvider.overrideWithValue(urlService),
        importPlatformCapabilitiesProvider.overrideWithValue(capabilities),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    );
  }

  testWidgets('shows legal disclaimer and saves fetched URL text with attribution',
      (tester) async {
    final service = _StubUrlImportService((rawUrl, lang) async {
      return RemoteTextFull(
        sourceId: 'web_url',
        sourceName: 'Example Blog',
        sourceUrl: rawUrl,
        languageCode: lang,
        title: 'Public Study Essay',
        body:
            'This is a public study essay fetched directly onto the user device for offline language practice.',
        license: UrlImportService.personalStudyLicense,
        author: 'Grace Hopper',
      );
    });

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: service,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('stored locally on your device for personal study only'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextField).first,
      'https://blog.example.org/essay',
    );
    await tester.tap(find.text('Fetch'));
    await tester.pumpAndSettle();

    expect(find.text('Public Study Essay'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save to Library'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Example Blog'), findsOneWidget);
    await tester.tap(find.text('Save to Library'));
    await tester.pumpAndSettle();

    final saved = await db.getAllTexts();
    expect(saved, hasLength(1));
    expect(saved.single.title, 'Public Study Essay');
    expect(saved.single.sourceName, 'Example Blog');
    expect(saved.single.sourceUrl, 'https://blog.example.org/essay');
    expect(saved.single.author, 'Grace Hopper');
    expect(saved.single.license, UrlImportService.personalStudyLicense);
  });

  testWidgets('shows paywall and CORS error messages with bookmarklet helper',
      (tester) async {
    final service = _StubUrlImportService((rawUrl, lang) async {
      if (rawUrl.contains('paywall')) {
        throw const UrlImportException(
          UrlImportErrorKind.paywallOrLoginRequired,
          'Paywall',
        );
      }
      throw const UrlImportException(
        UrlImportErrorKind.corsBlocked,
        'CORS',
      );
    });

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'https://news.example.org/paywall-story',
    );
    await tester.tap(find.text('Fetch'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('require a login or subscription'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextField).first,
      'https://news.example.org/cors-story',
    );
    await tester.tap(find.text('Fetch'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('blocks direct browser requests'),
      findsOneWidget,
    );
    await tester.tap(find.text('Web Bookmarklet'));
    await tester.pumpAndSettle();
    expect(find.text('Copy Bookmarklet'), findsOneWidget);
  });

  testWidgets('prefills form from bookmarklet payload', (tester) async {
    final encoded = BookmarkletImport.encodePayload(
      const BookmarkletPayload(
        title: 'Bookmarklet Article',
        body:
            'Extracted locally in the browser tab and transferred strictly via URL hash fragment.',
        sourceUrl: 'https://example.org/bookmarklet-article',
        sourceName: 'Example Org',
      ),
    );

    await tester.pumpWidget(
      buildHarness(
        screen: ImportTextScreen(bookmarkletPayload: encoded),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bookmarklet Article'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Save to Library'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Example Org'), findsOneWidget);
    expect(find.text('https://example.org/bookmarklet-article'), findsOneWidget);
  });

  testWidgets('updates form when bookmarkletPayload changes in place',
      (tester) async {
    final firstPayload = BookmarkletImport.encodePayload(
      const BookmarkletPayload(
        title: 'First Article',
        body:
            'First article body extracted locally from a publicly accessible webpage.',
        sourceUrl: 'https://example.org/first',
        sourceName: 'First Org',
      ),
    );
    final secondPayload = BookmarkletImport.encodePayload(
      const BookmarkletPayload(
        title: 'Second Article',
        body:
            'Second article body extracted locally when the route payload updates in place.',
        sourceUrl: 'https://example.org/second',
        sourceName: 'Second Org',
      ),
    );

    final notifier = ValueNotifier<String>(firstPayload);
    addTearDown(notifier.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((_) async => const {}),
          urlImportServiceProvider.overrideWithValue(
            _StubUrlImportService((_, _) => throw UnimplementedError()),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: ValueListenableBuilder<String>(
            valueListenable: notifier,
            builder: (_, payload, _) =>
                ImportTextScreen(bookmarkletPayload: payload),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('First Article'), findsOneWidget);

    notifier.value = secondPayload;
    await tester.pumpAndSettle();
    expect(find.text('Second Article'), findsOneWidget);
  });

  testWidgets('handles duplicate source URL gracefully with snackbar action',
      (tester) async {
    await db.insertUserText(
      languageCode: 'en',
      title: 'Existing Essay',
      body: 'Existing essay text stored earlier on this device for practice.',
      cefrLevel: 'b1',
      wordCount: 10,
      sourceName: 'Example Blog',
      sourceUrl: 'https://blog.example.org/existing',
    );

    final encoded = BookmarkletImport.encodePayload(
      const BookmarkletPayload(
        title: 'Duplicate Essay',
        body: 'Duplicate essay content pointing to an already saved source URL.',
        sourceUrl: 'https://blog.example.org/existing',
        sourceName: 'Example Blog',
      ),
    );

    await tester.pumpWidget(
      buildHarness(
        screen: ImportTextScreen(bookmarkletPayload: encoded),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Save to Library'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Save to Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to Library'));
    await tester.pumpAndSettle();

    expect(
      find.text('A text from this URL is already saved in your library.'),
      findsOneWidget,
    );
    expect(find.text('Open in Reader'), findsOneWidget);
    expect(await db.getAllTexts(), hasLength(1));
  });

  testWidgets('BackButton on root ImportTextScreen navigates to /library',
      (tester) async {
    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Library Screen'), findsOneWidget);
  });

  testWidgets('BackButton on root ReaderScreen navigates to /library',
      (tester) async {
    final textId = await db.insertUserText(
      languageCode: 'en',
      title: 'Direct Reader Text',
      body:
          'A short sample text opened directly via URL without a prior navigation stack.',
      cefrLevel: 'b1',
      wordCount: 14,
      sourceName: 'Example Org',
      sourceUrl: 'https://example.org/direct-reader',
    );

    final router = GoRouter(
      initialLocation: '/reader/$textId',
      routes: [
        GoRoute(
          path: '/library',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('Library Screen')),
          ),
        ),
        GoRoute(
          path: '/reader/:textId',
          builder: (_, state) => ReaderScreen(
            textId: int.parse(state.pathParameters['textId']!),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((_) async => const {}),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Direct Reader Text'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Library Screen'), findsOneWidget);
    await tester.pump(Duration.zero);
  });

  testWidgets('auto-selects fetched language without changing default preference',
      (tester) async {
    await db.upsertLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    );
    await prefs.setString('target_language_code', 'de');

    final service = _StubUrlImportService((rawUrl, lang) async {
      return RemoteTextFull(
        sourceId: 'web_url',
        sourceName: 'Space',
        sourceUrl: rawUrl,
        languageCode: 'en',
        title: 'Titan Atmosphere Discovery',
        body:
            'Astronomers found a key molecule in the upper atmosphere of Saturn moon Titan during recent observations.',
        license: UrlImportService.personalStudyLicense,
      );
    });

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'https://example.org/titan-en',
    );
    await tester.tap(find.text('Fetch'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Save to Library'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Save to Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to Library'));
    await tester.pumpAndSettle();

    final saved = await db.getAllTexts();
    expect(saved, hasLength(1));
    expect(saved.single.languageCode, 'en');
    expect(prefs.getString('target_language_code'), 'de');
  });

  testWidgets('allows manually choosing article language before saving',
      (tester) async {
    await db.upsertLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    );
    await prefs.setString('target_language_code', 'de');

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('English (EN)'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Title'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Manual English Article',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Text content'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Text content'),
      'This English text is pasted manually while German remains the default learning language.',
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save to Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to Library'));
    await tester.pumpAndSettle();

    final saved = await db.getAllTexts();
    expect(saved, hasLength(1));
    expect(saved.single.languageCode, 'en');
    expect(prefs.getString('target_language_code'), 'de');
  });

  testWidgets('bookmarklet languageCode overrides default German language',
      (tester) async {
    await db.upsertLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    );
    await prefs.setString('target_language_code', 'de');

    final encoded = BookmarkletImport.encodePayload(
      const BookmarkletPayload(
        title: 'English Bookmarklet Essay',
        body:
            'Extracted locally with document language metadata pointing to English.',
        sourceUrl: 'https://example.org/en-bookmarklet',
        sourceName: 'Example Org',
        languageCode: 'en',
      ),
    );

    await tester.pumpWidget(
      buildHarness(
        screen: ImportTextScreen(bookmarkletPayload: encoded),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Save to Library'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Save to Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to Library'));
    await tester.pumpAndSettle();

    final saved = await db.getAllTexts();
    expect(saved, hasLength(1));
    expect(saved.single.languageCode, 'en');
  });

  testWidgets('iOS Web shows iPhone Shortcut sheet without bookmarklet',
      (tester) async {
    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
        capabilities: const ImportPlatformCapabilities(
          isWeb: true,
          targetPlatform: TargetPlatform.iOS,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bookmarklet'), findsNothing);
    expect(find.text('iPhone Shortcut'), findsOneWidget);

    await tester.tap(find.text('iPhone Shortcut'));
    await tester.pumpAndSettle();
    expect(find.text('Send to GapLingo Shortcut'), findsOneWidget);
    expect(find.text('Copy Import URL Template'), findsOneWidget);
    expect(find.text('Install Apple Shortcut'), findsNothing);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
        capabilities: const ImportPlatformCapabilities(
          isWeb: true,
          targetPlatform: TargetPlatform.iOS,
          iosShortcutUrl: 'https://www.icloud.com/shortcuts/example123',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('iPhone Shortcut'));
    await tester.pumpAndSettle();
    expect(find.text('Install Apple Shortcut'), findsOneWidget);
    expect(find.text('Copy Import URL Template'), findsOneWidget);
  });

  testWidgets('Android Web shows Share from Chrome sheet and mobile CORS help',
      (tester) async {
    final service = _StubUrlImportService((_, _) async {
      throw const UrlImportException(UrlImportErrorKind.corsBlocked, 'CORS');
    });

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: service,
        capabilities: const ImportPlatformCapabilities(
          isWeb: true,
          targetPlatform: TargetPlatform.android,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bookmarklet'), findsNothing);
    expect(find.text('Share from Chrome'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).first,
      'https://news.example.org/story',
    );
    await tester.tap(find.text('Fetch'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Paste from Clipboard'), findsWidgets);
    expect(find.text('Web Bookmarklet'), findsNothing);

    await tester.tap(find.text('Share from Chrome'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Install GapLingo to your Home Screen'),
      findsOneWidget,
    );
  });

  testWidgets('Android Native shows Share from any app sheet without bookmarklet',
      (tester) async {
    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
        capabilities: const ImportPlatformCapabilities(
          isWeb: false,
          targetPlatform: TargetPlatform.android,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bookmarklet'), findsNothing);
    expect(find.text('Share from any app'), findsOneWidget);

    await tester.tap(find.text('Share from any app'));
    await tester.pumpAndSettle();
    expect(find.text('Import from Any Android App'), findsOneWidget);
    expect(find.textContaining('text selection menu'), findsOneWidget);
  });

  testWidgets('Paste from Clipboard handles empty input and URL auto-fetch',
      (tester) async {
    String? clipboardText = '';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': clipboardText};
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    final service = _StubUrlImportService((rawUrl, lang) async {
      return RemoteTextFull(
        sourceId: 'web_url',
        sourceName: 'Example News',
        sourceUrl: rawUrl,
        languageCode: lang,
        title: 'Fetched From Clipboard',
        body:
            'This article was fetched automatically after tapping Paste from Clipboard with a URL.',
        license: UrlImportService.personalStudyLicense,
      );
    });

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Paste from Clipboard'));
    await tester.pumpAndSettle();
    expect(
      find.text('Clipboard is empty. Copy a URL or article text first.'),
      findsOneWidget,
    );

    clipboardText = 'https://news.example.org/clipboard-url';
    await tester.tap(find.text('Paste from Clipboard'));
    await tester.pumpAndSettle();
    expect(find.text('Fetched From Clipboard'), findsOneWidget);
  });

  testWidgets('Paste from Clipboard imports article prose with inferred title',
      (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{
          'text': 'Copied Headline\n\n'
              'This copied paragraph has enough length to be imported directly without a URL fetch.\n\n'
              'A second paragraph keeps its break.',
        };
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Paste from Clipboard'));
    await tester.pumpAndSettle();
    expect(find.text('Copied Headline'), findsOneWidget);
    expect(find.text('Text pasted from clipboard'), findsOneWidget);
  });

  testWidgets('Paste from Clipboard handles PlatformException gracefully',
      (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        throw PlatformException(code: 'NotAllowedError');
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Paste from Clipboard'));
    await tester.pumpAndSettle();
    expect(
      find.text('Clipboard is empty. Copy a URL or article text first.'),
      findsOneWidget,
    );
  });

  testWidgets('shared body without title infers title and preserves paragraphs',
      (tester) async {
    await tester.pumpWidget(
      buildHarness(
        screen: const ImportTextScreen(
          initialBody:
              'Selected Heading\n\n'
              'This highlighted paragraph arrived from Android text selection without a separate title.\n\n'
              'Paragraph breaks remain intact.',
        ),
        urlService: _StubUrlImportService((_, _) => throw UnimplementedError()),
        capabilities: const ImportPlatformCapabilities(
          isWeb: false,
          targetPlatform: TargetPlatform.android,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selected Heading'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining(
        'This highlighted paragraph arrived from Android text selection without a separate title.\n\nParagraph breaks remain intact.',
      ),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.textContaining(
        'This highlighted paragraph arrived from Android text selection without a separate title.\n\nParagraph breaks remain intact.',
      ),
      findsOneWidget,
    );
  });
}
