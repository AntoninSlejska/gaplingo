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

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
  testWidgets(
      'Onboarding -> Library -> Reader highlight -> Multiple Choice Cloze -> Results',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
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

    // Onboarding screen appears
    expect(find.text('Learn from real texts'), findsOneWidget);

    // Select English target language so we practice an A1 English story
    await tester.tap(find.byKey(const Key('onboarding_target_language_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English (EN)').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Start Learning'), 150);
    await tester.tap(find.text('Start Learning'));
    await tester.pumpAndSettle();

    // Library defaults to preferred CEFR level (B1)
    expect(find.text("NASA's New Horizons Flyby of Pluto"), findsOneWidget);
    expect(find.text('A Quiet Morning in the Park'), findsNothing);

    // Switch filter to All and verify A1 story appears
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('A Quiet Morning in the Park'), findsOneWidget);

    // Open reader
    await tester.tap(find.text('A Quiet Morning in the Park'));
    await tester.pumpAndSettle();

    // Toggle Study Highlight -> Articles
    await tester.tap(find.text('Articles'));
    await tester.pumpAndSettle();
    expect(find.text('Test Highlighted Words'), findsOneWidget);

    // Open Exercise Picker
    await tester.tap(find.text('Practice This Text'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Exercise'), findsOneWidget);

    // Start Article Gap Fill (default Multiple Choice)
    await tester.scrollUntilVisible(
      find.text('Start Exercise'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Start Exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Exercise'));
    await tester.pumpAndSettle();

    // Use Hint then Reveal repeatedly to solve every blank and reach Finish
    for (var i = 0; i < 24; i++) {
      final finishFinder = find.text('Finish');
      if (finishFinder.evaluate().isNotEmpty) {
        await tester.tap(finishFinder);
        await tester.pumpAndSettle();
        break;
      }
      final revealFinder = find.text('Reveal');
      if (revealFinder.evaluate().isNotEmpty) {
        await tester.tap(revealFinder);
      } else {
        await tester.tap(find.text('Hint'));
      }
      await tester.pumpAndSettle();
    }

    // Results screen opens
    expect(find.text('Exercise Results'), findsOneWidget);
    expect(find.text('First-Try Accuracy'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('Paragraph Order check flow renders and validates order',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
      'exercise_mode': 'advanced',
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

    await tester.tap(find.text('Practice This Text'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Paragraph Sequence'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Paragraph Sequence'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paragraph Sequence'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Start Exercise'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Start Exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Exercise'));
    await tester.pumpAndSettle();

    expect(find.text('Check'), findsOneWidget);
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();

    // Feedback banner appears (either perfect or X of Y out of place)
    expect(
      find.textContaining('paragraphs'),
      findsWidgets,
    );

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Exercise Results'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'Completing onboarding persists preferences and skips onboarding on next app launch',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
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

    // Select Deutsch UI, English target language, and B2 CEFR level
    await tester.tap(find.byKey(const Key('onboarding_ui_language_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deutsch').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding_target_language_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English (EN)').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B2'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Jetzt starten'), 150);
    await tester.tap(find.text('Jetzt starten'));
    await tester.pumpAndSettle();

    // Unmount app completely to simulate closing and reopening the app
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    // Relaunch with a brand-new ProviderScope reusing the persisted SharedPreferences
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

    // Onboarding is skipped and Library opens directly in German UI with B2 EN texts
    expect(find.text('Mit echten Texten lernen'), findsNothing);
    expect(find.text('Bibliothek'), findsOneWidget);
    expect(find.text('The Sprightly Tailor'), findsOneWidget);
    expect(find.text('A Quiet Morning in the Park'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'Multi-part Reader -> Exercise Part 1 -> Results Continue to Part 2',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
      'paragraphs_per_part': 1,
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

    // Reader shows Part 1 of 3
    expect(find.text('Part 1 of 3'), findsOneWidget);

    await tester.tap(find.text('Practice This Text'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Start Exercise'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Start Exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Exercise'));
    await tester.pumpAndSettle();

    // AppBar shows Part 1 of 3
    expect(find.textContaining('Part 1 of 3'), findsOneWidget);

    for (var i = 0; i < 16; i++) {
      final finishFinder = find.text('Finish');
      if (finishFinder.evaluate().isNotEmpty) {
        await tester.tap(finishFinder);
        await tester.pumpAndSettle();
        break;
      }
      final revealFinder = find.text('Reveal');
      if (revealFinder.evaluate().isNotEmpty) {
        await tester.tap(revealFinder);
      } else {
        await tester.tap(find.text('Hint'));
      }
      await tester.pumpAndSettle();
    }

    // Results shows Continue to Part 2 of 3
    expect(find.text('Continue to Part 2 of 3'), findsOneWidget);
    await tester.tap(find.text('Continue to Part 2 of 3'));
    await tester.pumpAndSettle();

    // Part 2 opens in Exercise Runner
    expect(find.textContaining('Part 2 of 3'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
