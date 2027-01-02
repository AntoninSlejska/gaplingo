import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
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
      'exercise_mode': 'advanced',
      'advanced_enabled_exercises': ['articles', 'cTest', 'wordOrder'],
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
    expect(restoredPrefsState.exerciseMode, ExerciseMode.advanced);
    expect(
      restoredPrefsState.advancedEnabledExercises,
      {ExerciseType.articles, ExerciseType.cTest, ExerciseType.wordOrder},
    );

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

  test('BackupService exports/restores v2 collections and chapters, and remains compatible with v1 backups',
      () async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final sourcePrefs = await SharedPreferences.getInstance();
    final sourceDb = AppDatabase(NativeDatabase.memory());
    await sourceDb.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );

    final colId = await sourceDb.saveRemoteCollection(
      languageCode: 'en',
      title: 'Tales (Poe)',
      description: 'Short stories collection',
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)',
      license: 'Public Domain',
      chapters: const [
        (
          order: 0,
          title: 'The Gold-Bug',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Gold-Bug',
        ),
        (
          order: 1,
          title: 'The Black Cat',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Black_Cat',
        ),
      ],
    );
    await sourceDb.toggleCollectionFavorite(colId);
    await sourceDb.updateCollectionSettings(
      collectionId: colId,
      defaultExerciseType: 'prepositions',
      defaultInputMode: 'wordBank',
      defaultDensity: 'light',
      defaultParagraphsPerPart: 2,
      defaultInstantFeedback: false,
      defaultCaseSensitive: true,
    );
    final colDetail = await sourceDb.watchCollectionDetail(colId).first;
    final chTextId = await sourceDb.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: colDetail!.chapters[0].chapter.id,
      chapterOrder: 0,
      languageCode: 'en',
      title: 'The Gold-Bug',
      body: 'Many years ago I contracted an intimacy with William Legrand.',
      cefrLevel: 'b2',
      wordCount: 11,
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Gold-Bug',
      license: 'Public Domain',
    );
    await sourceDb.updateTextSettings(
      textId: chTextId,
      defaultExerciseType: 'articles',
      defaultInputMode: 'typeIn',
      defaultDensity: 'full',
      defaultParagraphsPerPart: 1,
      defaultInstantFeedback: false,
      defaultCaseSensitive: true,
    );

    final sourceContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sourcePrefs),
        appDatabaseProvider.overrideWithValue(sourceDb),
      ],
    );
    final exported =
        await sourceContainer.read(backupServiceProvider).exportBackupJson();
    final decoded = jsonDecode(exported.json) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], 3);
    expect((decoded['collections'] as List).length, 1);
    expect((decoded['collectionChapters'] as List).length, 2);

    // Restore v2 backup into fresh DB.
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final targetPrefs = await SharedPreferences.getInstance();
    final targetDb = AppDatabase(NativeDatabase.memory());
    final targetContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(targetPrefs),
        appDatabaseProvider.overrideWithValue(targetDb),
      ],
    );
    final targetService = targetContainer.read(backupServiceProvider);
    final v2Preview = targetService.parseAndValidate(exported.json);
    await targetService.restoreBackup(
      preview: v2Preview,
      mode: BackupImportMode.replace,
    );

    final restoredCols = await targetDb.getAllCollections();
    expect(restoredCols.length, 1);
    expect(restoredCols.single.title, 'Tales (Poe)');
    expect(restoredCols.single.isFavorite, isTrue);
    expect(restoredCols.single.defaultExerciseType, 'prepositions');
    expect(restoredCols.single.defaultInputMode, 'wordBank');
    expect(restoredCols.single.defaultDensity, 'light');
    expect(restoredCols.single.defaultParagraphsPerPart, 2);
    expect(restoredCols.single.defaultInstantFeedback, isFalse);
    expect(restoredCols.single.defaultCaseSensitive, isTrue);

    final restoredDetail =
        await targetDb.watchCollectionDetail(restoredCols.single.id).first;
    expect(restoredDetail!.chapters.length, 2);
    expect(restoredDetail.chapters[0].isDownloaded, isTrue);
    final restoredCh1 = restoredDetail.chapters[0].textEntry!;
    expect(restoredCh1.title, 'The Gold-Bug');
    expect(restoredCh1.defaultExerciseType, 'articles');
    expect(restoredCh1.defaultInputMode, 'typeIn');
    expect(restoredCh1.defaultDensity, 'full');
    expect(restoredCh1.defaultParagraphsPerPart, 1);
    expect(restoredCh1.defaultInstantFeedback, isFalse);
    expect(restoredCh1.defaultCaseSensitive, isTrue);
    expect(restoredDetail.chapters[1].isDownloaded, isFalse);

    // Verify backwards-compatibility with legacy schemaVersion: 1 JSON.
    final v1Json = jsonEncode({
      'app': 'GapLingo',
      'schemaVersion': 1,
      'exportedAt': DateTime.utc(2026, 1, 1).toIso8601String(),
      'languages': [
        {
          'code': 'en',
          'nativeName': 'English',
          'englishName': 'English',
          'isEnabled': true,
        },
      ],
      'texts': [
        {
          'id': 42,
          'languageCode': 'en',
          'title': 'Legacy v1 Text',
          'body': 'A legacy text saved before collections existed.',
          'cefrLevel': 'b1',
          'wordCount': 8,
          'sourceType': 'user',
          'sourceName': 'Personal Text',
          'license': 'Private / Local',
          'isFavorite': false,
          'createdAt': DateTime.utc(2026, 1, 1).toIso8601String(),
        },
      ],
      'sessions': [],
    });

    final v1Preview = targetService.parseAndValidate(v1Json);
    final v1Result = await targetService.restoreBackup(
      preview: v1Preview,
      mode: BackupImportMode.merge,
    );
    expect(v1Result.textsImported, 1);
    final allTextsAfterV1 = await targetDb.getAllTexts();
    expect(allTextsAfterV1.any((t) => t.title == 'Legacy v1 Text'), isTrue);

    sourceContainer.dispose();
    targetContainer.dispose();
    await sourceDb.close();
    await targetDb.close();
  });

  test('BackupService exports/merges/replaces v3 dictionaryWords with sourceTextId remapping and accepts v2 backups',
      () async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final sourcePrefs = await SharedPreferences.getInstance();
    final sourceDb = AppDatabase(NativeDatabase.memory());
    await sourceDb.upsertLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    );
    final sourceTextId = await sourceDb.insertUserText(
      languageCode: 'de',
      title: 'Waldgeschichte',
      body: 'Der alte Wald war ruhig und voller Licht.',
      cefrLevel: 'a2',
      wordCount: 8,
      sourceUrl: 'https://example.org/waldgeschichte',
    );
    final wordId = await sourceDb.saveDictionaryWordFromWiktionary(
      languageCode: 'de',
      headword: 'Wald',
      primaryDefinition: 'Ein großes Gebiet mit vielen Bäumen.',
      partOfSpeech: 'Substantiv',
      ipa: '/valt/',
      personalNote: 'Forest',
      sourceTextId: sourceTextId,
      contextSentence: 'Der alte Wald war ruhig.',
    );
    await sourceDb.toggleDictionaryWordFavorite(wordId);
    final reviewedAt = DateTime.utc(2026, 6, 1, 10, 0);
    await sourceDb.recordDictionaryWordReview(
      wordId: wordId,
      repetitions: 2,
      intervalDays: 6,
      easeFactor: 2.5,
      nextReviewAt: reviewedAt.add(const Duration(days: 6)),
      reviewedAt: reviewedAt,
      wasCorrect: true,
    );

    final sourceContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sourcePrefs),
        appDatabaseProvider.overrideWithValue(sourceDb),
      ],
    );
    final exported =
        await sourceContainer.read(backupServiceProvider).exportBackupJson();
    expect(exported.wordsCount, 1);

    final decoded = jsonDecode(exported.json) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], 3);
    expect((decoded['dictionaryWords'] as List).length, 1);

    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final targetPrefs = await SharedPreferences.getInstance();
    final targetDb = AppDatabase(NativeDatabase.memory());
    final targetContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(targetPrefs),
        appDatabaseProvider.overrideWithValue(targetDb),
      ],
    );
    final targetService = targetContainer.read(backupServiceProvider);

    // Pre-populate a different local word to verify merge vs replace.
    await targetDb.upsertManualDictionaryWord(
      languageCode: 'de',
      headword: 'Fluss',
      primaryDefinition: 'Ein fließendes Gewässer.',
    );

    final preview = targetService.parseAndValidate(exported.json);
    expect(preview.wordsCount, 1);

    final merge1 = await targetService.restoreBackup(
      preview: preview,
      mode: BackupImportMode.merge,
    );
    expect(merge1.wordsImported, 1);
    expect((await targetDb.getAllDictionaryWords()).length, 2);

    final restoredWald = await targetDb.getDictionaryWordByKey(
      languageCode: 'de',
      normalizedWord: 'wald',
    );
    final restoredText = (await targetDb.getAllTexts()).single;
    expect(restoredWald, isNotNull);
    expect(restoredWald!.personalNote, 'Forest');
    expect(restoredWald.isFavorite, isTrue);
    expect(restoredWald.repetitions, 2);
    expect(restoredWald.sourceTextId, restoredText.id);

    // Repeated merge deduplicates.
    final merge2 = await targetService.restoreBackup(
      preview: preview,
      mode: BackupImportMode.merge,
    );
    expect(merge2.wordsImported, 0);

    // Replace wipes Fluss and restores only Wald.
    final replaceRes = await targetService.restoreBackup(
      preview: preview,
      mode: BackupImportMode.replace,
    );
    expect(replaceRes.wordsImported, 1);
    expect(
      (await targetDb.getAllDictionaryWords()).map((w) => w.headword),
      ['Wald'],
    );

    // Legacy v2 backup without dictionaryWords imports cleanly.
    final v2Json = jsonEncode({
      'app': 'GapLingo',
      'schemaVersion': 2,
      'exportedAt': DateTime.utc(2026, 2, 1).toIso8601String(),
      'languages': [],
      'collections': [],
      'texts': [],
      'collectionChapters': [],
      'sessions': [],
    });
    final v2Preview = targetService.parseAndValidate(v2Json);
    expect(v2Preview.wordsCount, 0);
    final v2Res = await targetService.restoreBackup(
      preview: v2Preview,
      mode: BackupImportMode.merge,
    );
    expect(v2Res.wordsImported, 0);

    // Crafted v3 backup sanitizes unsafe sourceUrl/audioUrls and clamps numeric fields.
    final unsafeV3 = jsonEncode({
      'app': 'GapLingo',
      'schemaVersion': 3,
      'exportedAt': DateTime.utc(2026, 3, 1).toIso8601String(),
      'languages': [],
      'collections': [],
      'texts': [],
      'collectionChapters': [],
      'sessions': [],
      'dictionaryWords': [
        {
          'languageCode': 'de',
          'headword': 'Stern',
          'normalizedWord': 'stern',
          'primaryDefinition': 'A luminous celestial body.',
          'sourceUrl': 'javascript:alert(1)',
          'audioUrlsJson': jsonEncode([
            'file:///etc/passwd',
            'https://upload.wikimedia.org/stern.ogg',
          ]),
          'easeFactor': 0.2,
          'correctCount': -5,
          'incorrectCount': -1,
          'isFavorite': 'yes',
        },
      ],
    });
    final unsafePreview = targetService.parseAndValidate(unsafeV3);
    await targetService.restoreBackup(
      preview: unsafePreview,
      mode: BackupImportMode.merge,
    );
    final stern = await targetDb.getDictionaryWordByKey(
      languageCode: 'de',
      normalizedWord: 'stern',
    );
    expect(stern, isNotNull);
    expect(stern!.sourceUrl, isNull);
    expect(
      jsonDecode(stern.audioUrlsJson),
      ['https://upload.wikimedia.org/stern.ogg'],
    );
    expect(stern.easeFactor, 1.3);
    expect(stern.correctCount, 0);
    expect(stern.incorrectCount, 0);
    expect(stern.isFavorite, isFalse);

    sourceContainer.dispose();
    targetContainer.dispose();
    await sourceDb.close();
    await targetDb.close();
  });

  test('BackupService exports and restores deletedStarterTextKeys preference',
      () async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final sourcePrefs = await SharedPreferences.getInstance();
    final sourceDb = AppDatabase(NativeDatabase.memory());
    final sourceContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sourcePrefs),
        appDatabaseProvider.overrideWithValue(sourceDb),
      ],
    );

    await sourceContainer
        .read(appPreferencesProvider.notifier)
        .markStarterTextDeleted(
          'en',
          'gaplingo://starter/en/quiet-morning-park',
        );

    final exported =
        await sourceContainer.read(backupServiceProvider).exportBackupJson();
    final decoded = jsonDecode(exported.json) as Map<String, dynamic>;
    final exportedPrefs = decoded['preferences'] as Map<String, dynamic>;
    expect(
      exportedPrefs['deletedStarterTextKeys'],
      ['en|gaplingo://starter/en/quiet-morning-park'],
    );

    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final targetPrefs = await SharedPreferences.getInstance();
    final targetDb = AppDatabase(NativeDatabase.memory());
    final targetContainer = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(targetPrefs),
        appDatabaseProvider.overrideWithValue(targetDb),
      ],
    );
    final targetService = targetContainer.read(backupServiceProvider);
    final preview = targetService.parseAndValidate(exported.json);
    await targetService.restoreBackup(
      preview: preview,
      mode: BackupImportMode.merge,
    );

    expect(
      targetContainer.read(appPreferencesProvider).deletedStarterTextKeys,
      {'en|gaplingo://starter/en/quiet-morning-park'},
    );
    expect(
      AppPreferencesNotifier.readDeletedStarterTextKeys(targetPrefs),
      {'en|gaplingo://starter/en/quiet-morning-park'},
    );

    sourceContainer.dispose();
    targetContainer.dispose();
    await sourceDb.close();
    await targetDb.close();
  });
}
