import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/features/backup/data/backup_models.dart';
import 'package:gaplingo/features/backup/data/backup_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('BackupService exports JSON, validates format, merges without duplicates, and replaces cleanly',
      () async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'de',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b2',
      'reading_theme_mode': 'sepia',
      'font_scale': 1.2,
      'paragraphs_per_part': 5,
    });
    final sourcePrefs = await SharedPreferences.getInstance();
    final sourceDb = AppDatabase(NativeDatabase.memory());

    await sourceDb.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    final textId = await sourceDb.insertUserText(
      languageCode: 'en',
      title: 'Backup Sample',
      body: 'The sun rises over the quiet hills every morning and warms the valley.',
      cefrLevel: 'b2',
      wordCount: 13,
      sourceName: 'Notes',
      sourceUrl: 'https://example.org/sample',
    );
    await sourceDb.toggleFavorite(textId);
    await sourceDb.saveCompletedSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: 'articles',
      inputMode: 'multipleChoice',
      density: 'standard',
      cefrLevel: 'b2',
      totalItems: 2,
      correctFirstTry: 2,
      correctFinal: 2,
      hintsUsed: 0,
      durationSeconds: 18,
      snapshotJson: '{"kind":"cloze"}',
      attempts: [
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: 0,
          expectedAnswer: 'The',
          userAnswer: 'The',
          isCorrect: true,
        ),
      ],
    );

    final sourceContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sourcePrefs),
        appDatabaseProvider.overrideWithValue(sourceDb),
      ],
    );
    final sourceService = sourceContainer.read(backupServiceProvider);
    final exported = await sourceService.exportBackupJson();
    expect(exported.textsCount, 1);
    expect(exported.sessionsCount, 1);

    final preview = sourceService.parseAndValidate(exported.json);
    expect(preview.textsCount, 1);
    expect(preview.sessionsCount, 1);

    expect(
      () => sourceService.parseAndValidate(jsonEncode({'app': 'OtherApp'})),
      throwsFormatException,
    );

    // Restore into a second DB that already has another text.
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final targetPrefs = await SharedPreferences.getInstance();
    final targetDb = AppDatabase(NativeDatabase.memory());
    await targetDb.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    await targetDb.insertUserText(
      languageCode: 'en',
      title: 'Existing Local Note',
      body: 'An existing local paragraph that remains during merge mode.',
      cefrLevel: 'a2',
      wordCount: 10,
    );

    final targetContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(targetPrefs),
        appDatabaseProvider.overrideWithValue(targetDb),
      ],
    );
    final targetService = targetContainer.read(backupServiceProvider);

    // First merge imports 1 text and 1 session while keeping Existing Local Note.
    final mergeResult1 = await targetService.restoreBackup(
      preview: preview,
      mode: BackupImportMode.merge,
    );
    expect(mergeResult1.textsImported, 1);
    expect(mergeResult1.sessionsImported, 1);
    expect((await targetDb.getAllTexts()).length, 2);
    expect((await targetDb.getAllSessions()).length, 1);
    expect((await targetDb.getAllAttemptItems()).length, 1);

    // Preferences were restored from backup.
    final restoredPrefsState = targetContainer.read(appPreferencesProvider);
    expect(restoredPrefsState.uiLocaleCode, 'de');
    expect(restoredPrefsState.paragraphsPerPart, 5);
    expect(restoredPrefsState.fontScale, 1.2);

    // Repeating merge deduplicates cleanly (0 new inserts).
    final mergeResult2 = await targetService.restoreBackup(
      preview: preview,
      mode: BackupImportMode.merge,
    );
    expect(mergeResult2.textsImported, 0);
    expect(mergeResult2.sessionsImported, 0);
    expect((await targetDb.getAllTexts()).length, 2);

    // Replace wipes Existing Local Note and leaves only backup contents.
    final replaceResult = await targetService.restoreBackup(
      preview: preview,
      mode: BackupImportMode.replace,
    );
    expect(replaceResult.textsImported, 1);
    expect(replaceResult.sessionsImported, 1);
    final finalTexts = await targetDb.getAllTexts();
    expect(finalTexts.length, 1);
    expect(finalTexts.single.title, 'Backup Sample');
    expect(finalTexts.single.isFavorite, isTrue);
    expect((await targetDb.getAllSessions()).length, 1);
    expect((await targetDb.getAllAttemptItems()).length, 1);

    sourceContainer.dispose();
    targetContainer.dispose();
    await sourceDb.close();
    await targetDb.close();
  });
}
