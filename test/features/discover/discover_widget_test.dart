import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/app.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/database/database_seeder.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/features/discover/data/source_adapter_registry.dart';
import 'package:gaplingo/features/discover/domain/text_source_adapter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAssetBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) async {
    return ByteData.sublistView(File(key).readAsBytesSync());
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return File(key).readAsStringSync();
  }
}

class _FakeSourceAdapter implements TextSourceAdapter {
  @override
  String get id => 'simple_wikipedia';

  @override
  String get displayName => 'Simple English Wikipedia';

  @override
  List<String> get supportedLanguages => ['en'];

  @override
  String get licenseName => 'CC BY-SA 4.0';

  @override
  Future<List<RemoteTextPreview>> fetchLatest({
    required String languageCode,
    int limit = 20,
    int page = 1,
  }) async {
    if (page == 1) {
      return [
        const RemoteTextPreview(
          sourceId: 'simple_wikipedia',
          sourceName: 'Simple English Wikipedia',
          sourceUrl: 'https://simple.wikipedia.org/wiki/Solar_System',
          languageCode: 'en',
          title: 'Solar System',
          excerpt: 'The Solar System includes the Sun and eight planets orbiting around it.',
          license: 'CC BY-SA 4.0',
          remoteId: '99',
        ),
      ];
    }
    if (page == 2) {
      return const [
        RemoteTextPreview(
          sourceId: 'simple_wikipedia',
          sourceName: 'Simple English Wikipedia',
          sourceUrl: 'https://simple.wikipedia.org/wiki/Solar_System',
          languageCode: 'en',
          title: 'Solar System',
          excerpt: 'Duplicate item filtered on page 2.',
          license: 'CC BY-SA 4.0',
          remoteId: '99',
        ),
        RemoteTextPreview(
          sourceId: 'simple_wikipedia',
          sourceName: 'Simple English Wikipedia',
          sourceUrl: 'https://simple.wikipedia.org/wiki/Milky_Way',
          languageCode: 'en',
          title: 'Milky Way',
          excerpt: 'The Milky Way is the galaxy that includes our Solar System.',
          license: 'CC BY-SA 4.0',
          remoteId: '100',
        ),
      ];
    }
    return const [];
  }

  @override
  Future<List<RemoteTextPreview>> search({
    required String languageCode,
    required String query,
    int limit = 20,
    int page = 1,
  }) async {
    return fetchLatest(languageCode: languageCode, limit: limit, page: page);
  }

  @override
  Future<RemoteTextFull> fetchFull(RemoteTextPreview preview) async {
    final longPara1 = List.filled(180, 'planet').join(' ');
    final longPara2 = List.filled(150, 'orbit').join(' ');
    final longPara3 = List.filled(150, 'galaxy').join(' ');
    return RemoteTextFull(
      sourceId: id,
      sourceName: displayName,
      sourceUrl: preview.sourceUrl,
      languageCode: preview.languageCode,
      title: preview.title,
      body: '$longPara1.\n\n$longPara2.\n\n$longPara3.',
      license: licenseName,
    );
  }

  @override
  Future<RemoteTextFull> fetchByUrl({
    required String languageCode,
    required String sourceUrl,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('Discover tab loads articles, opens preview, saves offline, and shows Saved badge',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b1',
      'paragraphs_per_part': 2,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);
    final fakeAdapter = _FakeSourceAdapter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((ref) async => packs),
          databaseSeedProvider.overrideWith((ref) async {}),
          sourceAdaptersForActiveLanguageProvider
              .overrideWith((ref) => [fakeAdapter]),
        ],
        child: const GapLingoApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Switch to Discover tab
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();

    expect(find.text('Simple English Wikipedia'), findsOneWidget);
    expect(find.text('Solar System'), findsOneWidget);

    // Open Article Preview Sheet
    await tester.tap(find.text('Solar System'));
    await tester.pumpAndSettle();

    expect(find.text('Save Offline'), findsOneWidget);
    expect(find.text('3 paragraphs · 2 parts'), findsOneWidget);

    // Save offline (saves complete body including 3rd paragraph)
    await tester.tap(find.text('Save Offline'));
    await tester.pumpAndSettle();

    // Saved badge appears on the card and full body is stored in Drift
    expect(find.text('Saved'), findsOneWidget);
    final savedTexts = await (db.select(db.texts)
          ..where((t) => t.languageCode.equals('en')))
        .get();
    final solar = savedTexts.firstWhere((t) => t.title == 'Solar System');
    expect(solar.body, contains('galaxy'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('Discover tab shows Load More Texts footer, appends deduplicated page 2 results, and handles end of feed',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b1',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);
    final fakeAdapter = _FakeSourceAdapter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((ref) async => packs),
          databaseSeedProvider.overrideWith((ref) async {}),
          sourceAdaptersForActiveLanguageProvider
              .overrideWith((ref) => [fakeAdapter]),
        ],
        child: const GapLingoApp(),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();

    expect(find.text('Solar System'), findsOneWidget);
    expect(find.text('Load More Texts'), findsOneWidget);

    // Tap Load More Texts -> appends Milky Way without duplicating Solar System
    await tester.tap(find.text('Load More Texts'));
    await tester.pumpAndSettle();

    expect(find.text('Solar System'), findsOneWidget);
    expect(find.text('Milky Way'), findsOneWidget);
    expect(find.text('Load More Texts'), findsOneWidget);

    // Tap Load More Texts on empty page 3 -> shows end-of-feed label
    await tester.tap(find.text('Load More Texts'));
    await tester.pumpAndSettle();

    expect(find.text('No more texts available'), findsOneWidget);
    expect(find.text('Load More Texts'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
