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

  testWidgets('Editing a saved text updates title, body, level, and word count',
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

    // Open starter text in ReaderScreen.
    await tester.tap(find.text('A Quiet Morning in the Park'));
    await tester.pumpAndSettle();

    // Open EditTextScreen from Reader AppBar.
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Edit Text'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Updated Morning Story');
    await tester.enterText(
      fields.at(1),
      'After the sunrise, Elena walked briskly along the quiet river path and watched the swans.',
    );

    // Change CEFR level to B2.
    await tester.tap(find.widgetWithText(ChoiceChip, 'B2'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Save Changes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    // Back in ReaderScreen showing updated title, level badge, and body text.
    expect(find.text('Updated Morning Story'), findsOneWidget);
    expect(find.text('B2'), findsOneWidget);
    expect(find.text('15 words'), findsOneWidget);

    // Confirm persisted in Drift.
    final texts = await db.getAllTexts();
    final updated = texts.firstWhere((t) => t.title == 'Updated Morning Story');
    expect(updated.cefrLevel, 'b2');
    expect(updated.wordCount, 15);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
