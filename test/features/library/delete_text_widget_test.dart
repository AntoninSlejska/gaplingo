import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/app.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/database/database_seeder.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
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

void _expectDeleteBesideEdit(WidgetTester tester) {
  final appBar = tester.widget<AppBar>(find.byType(AppBar));
  final actions = appBar.actions ?? const <Widget>[];
  final tuneIndex = actions.indexWhere(
    (w) =>
        w is IconButton &&
        w.icon is Icon &&
        (w.icon as Icon).icon == Icons.tune_rounded,
  );
  final shareIndex = actions.indexWhere(
    (w) =>
        w is IconButton &&
        w.icon is Icon &&
        (w.icon as Icon).icon == Icons.share_outlined,
  );
  final editIndex = actions.indexWhere(
    (w) =>
        w is IconButton &&
        w.icon is Icon &&
        (w.icon as Icon).icon == Icons.edit_outlined,
  );
  final deleteIndex = actions.indexWhere(
    (w) =>
        w is IconButton &&
        w.icon is Icon &&
        (w.icon as Icon).icon == Icons.delete_outline,
  );
  expect(tuneIndex, greaterThanOrEqualTo(0));
  expect(shareIndex, greaterThan(tuneIndex));
  expect(editIndex, greaterThan(shareIndex));
  expect(editIndex, equals(actions.length - 2));
  expect(deleteIndex, equals(actions.length - 1));
  expect((actions.first as IconButton).tooltip, 'Add to Favorites');
  final deleteButton = actions[deleteIndex] as IconButton;
  expect(deleteButton.tooltip, 'Delete Text');
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
      'Deleting a bundled starter text places delete beside edit, confirms, and prevents re-seeding',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((ref) async => packs),
          databaseSeedProvider.overrideWith((ref) async {}),
        ],
        child: const GapLingoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('A Quiet Morning in the Park'));
    await tester.pumpAndSettle();

    _expectDeleteBesideEdit(tester);

    // Cancel keeps the text in place.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Delete text?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('A Quiet Morning in the Park'), findsOneWidget);

    // Confirm removes the text and navigates back to Library.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('A Quiet Morning in the Park'), findsNothing);
    const deletedUrl = 'gaplingo://starter/en/quiet-morning-park';
    final texts = await db.getAllTexts();
    expect(texts.any((t) => t.sourceUrl == deletedUrl), isFalse);

    final expectedKey = DatabaseSeeder.starterTextKey('en', deletedUrl);
    expect(
      prefs.getStringList('deleted_starter_text_keys'),
      contains(expectedKey),
    );

    // Re-seeding with persisted exclusions must not bring it back.
    await DatabaseSeeder.seedIfNeeded(
      db,
      bundle: bundle,
      excludedStarterKeys:
          AppPreferencesNotifier.readDeletedStarterTextKeys(prefs),
    );
    final afterReseed = await db.getAllTexts();
    expect(afterReseed.any((t) => t.sourceUrl == deletedUrl), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'Deleting a Discover/remote text removes it without adding a starter exclusion',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

    await db.saveRemoteText(
      languageCode: 'en',
      title: 'Wikipedia Sample Article',
      body: 'This imported article is stored locally and can be deleted.',
      cefrLevel: 'a1',
      wordCount: 10,
      sourceId: 'wikipedia',
      sourceName: 'Wikipedia',
      sourceUrl: 'https://en.wikipedia.org/wiki/Sample_Article',
      license: 'CC BY-SA 4.0',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((ref) async => packs),
          databaseSeedProvider.overrideWith((ref) async {}),
        ],
        child: const GapLingoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wikipedia Sample Article'));
    await tester.pumpAndSettle();

    _expectDeleteBesideEdit(tester);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Wikipedia Sample Article'), findsNothing);
    final texts = await db.getAllTexts();
    expect(
      texts.any((t) => t.title == 'Wikipedia Sample Article'),
      isFalse,
    );
    expect(prefs.getStringList('deleted_starter_text_keys'), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
