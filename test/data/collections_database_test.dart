import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('AppDatabase v2 manages collections, chapters, deduplication, navigation, and cascade deletes', () async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    expect(db.schemaVersion, 4);

    final colId = await db.saveRemoteCollection(
      languageCode: 'en',
      title: 'Tales (Poe)',
      description: 'Short stories',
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

    // Re-saving the same sourceUrl reuses the collection instead of duplicating.
    final colIdDup = await db.saveRemoteCollection(
      languageCode: 'en',
      title: 'Tales (Poe)',
      description: 'Short stories updated',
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
    expect(colIdDup, colId);
    expect((await db.getAllCollections()).length, 1);

    final detail1 = await db.watchCollectionDetail(colId).first;
    expect(detail1, isNotNull);
    expect(detail1!.chapters.length, 2);
    expect(detail1.chapters[0].isDownloaded, isFalse);

    // Download Chapter 1 and verify exclusion from standalone Library vs visibility in search.
    final ch1Id = await db.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: detail1.chapters[0].chapter.id,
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

    final standaloneId = await db.insertUserText(
      languageCode: 'en',
      title: 'Standalone Essay',
      body: 'A standalone note in the library.',
      cefrLevel: 'b1',
      wordCount: 6,
    );

    final groupedTexts = await db
        .watchTexts(languageCode: 'en', excludeCollectionItems: true)
        .first;
    expect(groupedTexts.map((t) => t.id), [standaloneId]);

    final searchResults = await db
        .watchTexts(
          languageCode: 'en',
          searchQuery: 'Gold-Bug',
          excludeCollectionItems: false,
        )
        .first;
    expect(searchResults.map((t) => t.id), [ch1Id]);

    // Chapter navigation context
    final nav1 = await db.getChapterNavigationForText(ch1Id);
    expect(nav1, isNotNull);
    expect(nav1!.currentIndex, 0);
    expect(nav1.totalCount, 2);
    expect(nav1.previous, isNull);
    expect(nav1.next?.chapter.title, 'The Black Cat');
    expect(nav1.next?.isDownloaded, isFalse);

    // Add standalone text into custom collection, then remove it back to standalone.
    final userColId = await db.createUserCollection(
      languageCode: 'en',
      title: 'My Custom Collection',
    );
    await db.addExistingTextToCollection(
      collectionId: userColId,
      textId: standaloneId,
    );
    final userDetail = await db.watchCollectionDetail(userColId).first;
    expect(userDetail!.chapters.single.textEntry?.id, standaloneId);

    await db.removeChapterFromCollection(
      chapterId: userDetail.chapters.single.chapter.id,
    );
    final afterRemoveTexts = await db
        .watchTexts(languageCode: 'en', excludeCollectionItems: true)
        .first;
    expect(afterRemoveTexts.map((t) => t.id), [standaloneId]);

    // Update and reset per-collection default exercise settings.
    await db.updateCollectionSettings(
      collectionId: colId,
      defaultExerciseType: 'prepositions',
      defaultInputMode: 'wordBank',
      defaultDensity: 'light',
      defaultParagraphsPerPart: 2,
      defaultInstantFeedback: false,
      defaultCaseSensitive: true,
    );
    final updatedCol = await db.watchCollectionById(colId).first;
    expect(updatedCol, isNotNull);
    expect(updatedCol!.defaultExerciseType, 'prepositions');
    expect(updatedCol.defaultInputMode, 'wordBank');
    expect(updatedCol.defaultDensity, 'light');
    expect(updatedCol.defaultParagraphsPerPart, 2);
    expect(updatedCol.defaultInstantFeedback, isFalse);
    expect(updatedCol.defaultCaseSensitive, isTrue);

    await db.updateCollectionSettings(collectionId: colId);
    final resetCol = await db.getCollectionById(colId);
    expect(resetCol!.defaultExerciseType, isNull);
    expect(resetCol.defaultInputMode, isNull);
    expect(resetCol.defaultDensity, isNull);
    expect(resetCol.defaultParagraphsPerPart, isNull);
    expect(resetCol.defaultInstantFeedback, isNull);
    expect(resetCol.defaultCaseSensitive, isNull);

    // Update and reset per-text/chapter exercise settings.
    await db.updateTextSettings(
      textId: ch1Id,
      defaultExerciseType: 'articles',
      defaultInputMode: 'typeIn',
      defaultDensity: 'full',
      defaultParagraphsPerPart: 1,
      defaultInstantFeedback: false,
      defaultCaseSensitive: true,
    );
    final updatedCh1 = await db.getTextById(ch1Id);
    expect(updatedCh1, isNotNull);
    expect(updatedCh1!.defaultExerciseType, 'articles');
    expect(updatedCh1.defaultInputMode, 'typeIn');
    expect(updatedCh1.defaultDensity, 'full');
    expect(updatedCh1.defaultParagraphsPerPart, 1);
    expect(updatedCh1.defaultInstantFeedback, isFalse);
    expect(updatedCh1.defaultCaseSensitive, isTrue);

    await db.updateTextSettings(textId: ch1Id);
    final resetCh1 = await db.getTextById(ch1Id);
    expect(resetCh1!.defaultExerciseType, isNull);
    expect(resetCh1.defaultInputMode, isNull);
    expect(resetCh1.defaultDensity, isNull);
    expect(resetCh1.defaultParagraphsPerPart, isNull);
    expect(resetCh1.defaultInstantFeedback, isNull);
    expect(resetCh1.defaultCaseSensitive, isNull);

    // Cascade delete collection removes its chapters and child chapter texts.
    await db.deleteCollection(colId);
    expect(await db.getTextById(ch1Id), isNull);
    expect(await db.getCollectionById(colId), isNull);

    await db.close();
  });
}
