import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_seeder.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/exercise_progress.dart';

class _FileAssetBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return File(key).readAsStringSync();
  }
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('DatabaseSeeder seeds EN, FR, DE & CS starter texts idempotently in learner order', () async {
    final bundle = _FileAssetBundle();
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);
    expect(packs.keys.toList(), ['en', 'fr', 'de', 'cs']);

    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);

    final enTexts = await db.watchTexts(languageCode: 'en').first;
    final frTexts = await db.watchTexts(languageCode: 'fr').first;
    final deTexts = await db.watchTexts(languageCode: 'de').first;
    final csTexts = await db.watchTexts(languageCode: 'cs').first;

    expect(enTexts.length, 12);
    expect(frTexts.length, 12);
    expect(deTexts.length, 12);
    expect(csTexts.length, 12);
    expect(enTexts.map((t) => t.cefrLevel).toSet(),
        {'a1', 'a2', 'b1', 'b2', 'c1', 'c2'});
    expect(frTexts.map((t) => t.cefrLevel).toSet(),
        {'a1', 'a2', 'b1', 'b2', 'c1', 'c2'});
    expect(deTexts.map((t) => t.cefrLevel).toSet(),
        {'a1', 'a2', 'b1', 'b2', 'c1', 'c2'});
    expect(csTexts.map((t) => t.cefrLevel).toSet(),
        {'a1', 'a2', 'b1', 'b2', 'c1', 'c2'});
  });

  test('allows multiple user-pasted texts with null sourceUrl and supports search/filters', () async {
    await db.upsertLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    );

    final id1 = await db.insertUserText(
      languageCode: 'de',
      title: 'Mein erster Text',
      body: 'Der Hund läuft durch den Park am Morgen.',
      cefrLevel: 'a1',
      wordCount: 8,
    );
    final id2 = await db.insertUserText(
      languageCode: 'de',
      title: 'Mein zweiter Text',
      body: 'Die Katze schläft auf dem warmen Sofa.',
      cefrLevel: 'a2',
      wordCount: 7,
    );

    expect(id1, isPositive);
    expect(id2, greaterThan(id1));

    await db.toggleFavorite(id2);
    final favs = await db
        .watchTexts(languageCode: 'de', favoritesOnly: true)
        .first;
    expect(favs.map((t) => t.id), [id2]);

    final searched = await db
        .watchTexts(languageCode: 'de', searchQuery: 'Katze')
        .first;
    expect(searched.map((t) => t.id), [id2]);
  });

  test('saves completed session, attempt items, and aggregates progress stats', () async {
    await db.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    final textId = await db.insertUserText(
      languageCode: 'en',
      title: 'Test Story',
      body: 'The dog runs in the park.',
      cefrLevel: 'a1',
      wordCount: 6,
    );

    final sessionId = await db.saveCompletedSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: 'articles',
      inputMode: 'multipleChoice',
      density: 'standard',
      cefrLevel: 'a1',
      totalItems: 2,
      correctFirstTry: 1,
      correctFinal: 2,
      hintsUsed: 0,
      durationSeconds: 18,
      snapshotJson: jsonEncode({'kind': 'cloze'}),
      attempts: [
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: 0,
          expectedAnswer: 'The',
          userAnswer: 'The',
          isCorrect: true,
        ),
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: 1,
          expectedAnswer: 'the',
          userAnswer: 'the',
          isCorrect: true,
          attemptsCount: const Value(2),
        ),
      ],
    );

    final items = await db.getAttemptItemsForSession(sessionId);
    expect(items.length, 2);

    final stats = await db.watchProgressStats('en').first;
    expect(stats.completedCount, 1);
    expect(stats.avgAccuracyPercent, closeTo(50.0, 0.01));
    expect(stats.streakDays, 1);
    expect(stats.textsPracticedCount, 1);
  });

  test('saveRemoteText deduplicates by (languageCode, sourceUrl) and updates watchSavedSourceUrls',
      () async {
    await db.upsertLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    );

    final id1 = await db.saveRemoteText(
      languageCode: 'de',
      title: 'Sonne',
      body: 'Die Sonne ist ein Stern im Zentrum unseres Sonnensystems.',
      cefrLevel: 'a2',
      wordCount: 10,
      sourceId: 'klexikon',
      sourceName: 'Klexikon',
      sourceUrl: 'https://klexikon.zum.de/wiki/Sonne',
      license: 'CC BY-SA 4.0',
      author: 'Klexikon Contributors',
    );

    final id2 = await db.saveRemoteText(
      languageCode: 'de',
      title: 'Sonne',
      body: 'Duplicate save should return existing id.',
      cefrLevel: 'a2',
      wordCount: 6,
      sourceId: 'klexikon',
      sourceName: 'Klexikon',
      sourceUrl: 'https://klexikon.zum.de/wiki/Sonne',
      license: 'CC BY-SA 4.0',
    );

    expect(id2, equals(id1));

    final savedMap = await db.watchSavedSourceUrls('de').first;
    expect(savedMap['https://klexikon.zum.de/wiki/Sonne'], equals(id1));
  });

  test('in-progress sessions update in place, exclude stats, and transition on complete',
      () async {
    await db.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    final colId = await db.createUserCollection(
      languageCode: 'en',
      title: 'Stories',
    );
    final textId = await db.insertUserText(
      languageCode: 'en',
      title: 'Resumable Story',
      body: 'The dog runs in the park.',
      cefrLevel: 'a1',
      wordCount: 6,
    );
    await db.addExistingTextToCollection(collectionId: colId, textId: textId);

    const payload = ParagraphOrderExercise(
      originalParagraphs: ['One.', 'Two.'],
      shuffledOrder: [1, 0],
    );
    final olderSnap = ExerciseSessionSnapshot.encode(
      payload: payload,
      partIndex: 0,
      partCount: 2,
      config: const ExerciseConfig(type: ExerciseType.paragraphOrder),
      originalViewed: false,
      doneCount: 0,
      updatedAt: DateTime.utc(2026, 12, 20, 10),
    );
    final sessionId = await db.saveInProgressSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: 'paragraphOrder',
      inputMode: 'multipleChoice',
      density: 'standard',
      cefrLevel: 'a1',
      totalItems: 2,
      correctFirstTry: 0,
      correctFinal: 0,
      hintsUsed: 0,
      durationSeconds: 12,
      snapshotJson: olderSnap,
    );

    // Must not pollute completed-only queries or lastPracticedAt
    final statsBefore = await db.watchProgressStats('en').first;
    expect(statsBefore.completedCount, 0);
    expect(await db.watchBestScorePercentByText('en').first, isEmpty);
    expect(await db.watchRecentSessions(languageCode: 'en').first, isEmpty);
    expect((await db.getTextById(textId))!.lastPracticedAt, isNull);

    // Appears in in-progress queries
    final inProgress = await db.watchInProgressSessions(languageCode: 'en').first;
    expect(inProgress.map((s) => s.session.id), [sessionId]);
    expect(
      (await db.getLatestInProgressSessionForCollection(colId))?.id,
      sessionId,
    );
    expect(
      (await db.getLatestInProgressSessionForText(textId, partIndex: 0))?.id,
      sessionId,
    );
    expect(
      await db.getLatestInProgressSessionForText(textId, partIndex: 1),
      isNull,
    );

    // Updating existing session keeps a single row
    final newerSnap = ExerciseSessionSnapshot.encode(
      payload: payload,
      partIndex: 0,
      partCount: 2,
      config: const ExerciseConfig(type: ExerciseType.paragraphOrder),
      originalViewed: true,
      doneCount: 1,
      updatedAt: DateTime.utc(2026, 12, 21, 12),
    );
    final updatedId = await db.saveInProgressSession(
      sessionId: sessionId,
      textId: textId,
      languageCode: 'en',
      exerciseType: 'paragraphOrder',
      inputMode: 'multipleChoice',
      density: 'standard',
      cefrLevel: 'a1',
      totalItems: 2,
      correctFirstTry: 0,
      correctFinal: 0,
      hintsUsed: 1,
      durationSeconds: 25,
      snapshotJson: newerSnap,
    );
    expect(updatedId, sessionId);
    expect((await db.getAllSessions()).length, 1);

    // Transition to completed in place
    final completedId = await db.saveCompletedSession(
      existingSessionId: sessionId,
      textId: textId,
      languageCode: 'en',
      exerciseType: 'paragraphOrder',
      inputMode: 'multipleChoice',
      density: 'standard',
      cefrLevel: 'a1',
      totalItems: 2,
      correctFirstTry: 1,
      correctFinal: 2,
      hintsUsed: 1,
      durationSeconds: 40,
      snapshotJson: newerSnap,
      attempts: [
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: 0,
          expectedAnswer: 'One.',
          userAnswer: 'One.',
          isCorrect: true,
        ),
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: 1,
          expectedAnswer: 'Two.',
          userAnswer: 'Two.',
          isCorrect: true,
        ),
      ],
    );
    expect(completedId, sessionId);
    expect((await db.getAllSessions()).length, 1);
    expect(await db.watchInProgressSessions(languageCode: 'en').first, isEmpty);
    expect((await db.watchProgressStats('en').first).completedCount, 1);
    expect((await db.watchRecentSessions(languageCode: 'en').first).length, 1);
    expect((await db.getTextById(textId))!.lastPracticedAt, isNotNull);

    // Delete session removes row cleanly
    await db.deleteSession(completedId);
    expect(await db.getAllSessions(), isEmpty);
  });

  test('getLatestInProgressSessionForText picks newest updatedAt across sessions',
      () async {
    await db.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    final textId = await db.insertUserText(
      languageCode: 'en',
      title: 'Two Sessions',
      body: 'The dog runs. The cat sleeps.',
      cefrLevel: 'a1',
      wordCount: 6,
    );
    const payload = ParagraphOrderExercise(
      originalParagraphs: ['One.', 'Two.'],
      shuffledOrder: [1, 0],
    );

    final firstId = await db.saveInProgressSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: 'articles',
      inputMode: 'multipleChoice',
      density: 'standard',
      cefrLevel: 'a1',
      totalItems: 2,
      correctFirstTry: 0,
      correctFinal: 0,
      hintsUsed: 0,
      durationSeconds: 10,
      snapshotJson: ExerciseSessionSnapshot.encode(
        payload: payload,
        partIndex: 0,
        partCount: 1,
        config: const ExerciseConfig(type: ExerciseType.articles),
        originalViewed: false,
        doneCount: 1,
        updatedAt: DateTime.utc(2026, 12, 21, 14),
      ),
    );
    await db.saveInProgressSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: 'prepositions',
      inputMode: 'multipleChoice',
      density: 'standard',
      cefrLevel: 'a1',
      totalItems: 2,
      correctFirstTry: 0,
      correctFinal: 0,
      hintsUsed: 0,
      durationSeconds: 5,
      snapshotJson: ExerciseSessionSnapshot.encode(
        payload: payload,
        partIndex: 0,
        partCount: 1,
        config: const ExerciseConfig(type: ExerciseType.prepositions),
        originalViewed: false,
        doneCount: 0,
        updatedAt: DateTime.utc(2026, 12, 21, 10),
      ),
    );

    final latest = await db.getLatestInProgressSessionForText(textId);
    expect(latest?.id, firstId);
  });

  test('DatabaseSeeder skips excluded deleted starter texts', () async {
    final bundle = _FileAssetBundle();
    const deletedUrl = 'gaplingo://starter/en/quiet-morning-park';
    final excluded = {DatabaseSeeder.starterTextKey('en', deletedUrl)};

    await DatabaseSeeder.seedIfNeeded(
      db,
      bundle: bundle,
      excludedStarterKeys: excluded,
    );

    final enTexts = await db.watchTexts(languageCode: 'en').first;
    expect(enTexts.length, 11);
    expect(enTexts.any((t) => t.sourceUrl == deletedUrl), isFalse);
  });

  test('deleteText removes local collection chapters and keeps remote chapters undownloaded',
      () async {
    await db.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    final colId = await db.createUserCollection(
      languageCode: 'en',
      title: 'Mixed Collection',
    );
    final localTextId = await db.insertUserText(
      languageCode: 'en',
      title: 'Local Chapter',
      body: 'A local chapter body without any source URL.',
      cefrLevel: 'a1',
      wordCount: 8,
    );
    await db.addExistingTextToCollection(
      collectionId: colId,
      textId: localTextId,
    );
    final starterTextId = await db.insertUserText(
      languageCode: 'en',
      title: 'Starter Chapter',
      body: 'A starter chapter body with a non-HTTP scheme URL.',
      cefrLevel: 'a1',
      wordCount: 9,
      sourceUrl: 'gaplingo://starter/en/sample-chapter',
    );
    await db.addExistingTextToCollection(
      collectionId: colId,
      textId: starterTextId,
    );
    final remoteTextId = await db.insertUserText(
      languageCode: 'en',
      title: 'Remote Chapter',
      body: 'A remote chapter body with a source URL.',
      cefrLevel: 'a1',
      wordCount: 9,
      sourceUrl: 'https://example.org/remote-chapter',
    );
    await db.addExistingTextToCollection(
      collectionId: colId,
      textId: remoteTextId,
    );

    await db.deleteText(localTextId);
    await db.deleteText(starterTextId);
    await db.deleteText(remoteTextId);

    final detail = await db.watchCollectionDetail(colId).first;
    expect(detail, isNotNull);
    expect(detail!.chapters.length, 1);
    expect(detail.chapters.single.chapter.title, 'Remote Chapter');
    expect(detail.chapters.single.chapter.textId, isNull);
    expect(detail.chapters.single.isDownloaded, isFalse);
  });
}
