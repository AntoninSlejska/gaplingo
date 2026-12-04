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

  test('AppDatabase migrates cleanly from schema v1 -> v4 preserving existing texts', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE languages (
              code TEXT NOT NULL PRIMARY KEY,
              native_name TEXT NOT NULL,
              english_name TEXT NOT NULL,
              is_enabled INTEGER NOT NULL DEFAULT 1
            );
          ''');
          rawDb.execute('''
            CREATE TABLE texts (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              language_code TEXT NOT NULL REFERENCES languages (code),
              title TEXT NOT NULL,
              body TEXT NOT NULL,
              cefr_level TEXT NOT NULL,
              word_count INTEGER NOT NULL,
              source_type TEXT NOT NULL,
              source_name TEXT NOT NULL,
              source_url TEXT NULL,
              author TEXT NULL,
              license TEXT NOT NULL,
              is_favorite INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              last_practiced_at INTEGER NULL,
              UNIQUE (language_code, source_url)
            );
          ''');
          rawDb.execute('''
            CREATE TABLE test_sessions (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              text_id INTEGER NOT NULL REFERENCES texts (id) ON DELETE CASCADE,
              language_code TEXT NOT NULL,
              exercise_type TEXT NOT NULL,
              input_mode TEXT NOT NULL,
              density TEXT NOT NULL,
              cefr_level TEXT NOT NULL,
              status TEXT NOT NULL,
              total_items INTEGER NOT NULL,
              correct_first_try INTEGER NOT NULL,
              correct_final INTEGER NOT NULL,
              hints_used INTEGER NOT NULL DEFAULT 0,
              duration_seconds INTEGER NOT NULL DEFAULT 0,
              snapshot_json TEXT NOT NULL,
              started_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              completed_at INTEGER NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE attempt_items (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              session_id INTEGER NOT NULL REFERENCES test_sessions (id) ON DELETE CASCADE,
              item_index INTEGER NOT NULL,
              expected_answer TEXT NOT NULL,
              user_answer TEXT NOT NULL,
              is_correct INTEGER NOT NULL,
              used_hint INTEGER NOT NULL DEFAULT 0,
              attempts_count INTEGER NOT NULL DEFAULT 1
            );
          ''');
          rawDb.execute(
            "INSERT INTO languages (code, native_name, english_name) VALUES ('en', 'English', 'English');",
          );
          rawDb.execute(
            "INSERT INTO texts (language_code, title, body, cefr_level, word_count, source_type, source_name, license) VALUES ('en', 'Pre-upgrade Text', 'Hello world in an older database.', 'b1', 6, 'user', 'Personal', 'Private');",
          );
          rawDb.execute('PRAGMA user_version = 1;');
        },
      ),
    );

    final texts = await db.getAllTexts();
    expect(texts.single.title, 'Pre-upgrade Text');

    final colId = await db.createUserCollection(
      languageCode: 'en',
      title: 'Upgraded Collection',
    );
    await db.updateCollectionSettings(
      collectionId: colId,
      defaultExerciseType: 'prepositions',
      defaultParagraphsPerPart: 2,
    );
    await db.updateTextSettings(
      textId: texts.single.id,
      defaultExerciseType: 'articles',
      defaultInputMode: 'typeIn',
    );

    final col = await db.getCollectionById(colId);
    final updatedText = await db.getTextById(texts.single.id);
    expect(col!.defaultExerciseType, 'prepositions');
    expect(col.defaultParagraphsPerPart, 2);
    expect(updatedText!.defaultExerciseType, 'articles');
    expect(updatedText.defaultInputMode, 'typeIn');

    await db.close();
  });

  test('AppDatabase recovers cleanly when user_version is 1 but v2/v3 tables or columns already exist', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE languages (
              code TEXT NOT NULL PRIMARY KEY,
              native_name TEXT NOT NULL,
              english_name TEXT NOT NULL,
              is_enabled INTEGER NOT NULL DEFAULT 1
            );
          ''');
          rawDb.execute('''
            CREATE TABLE collections (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              language_code TEXT NOT NULL REFERENCES languages (code),
              title TEXT NOT NULL,
              description TEXT NULL,
              source_type TEXT NOT NULL,
              source_name TEXT NOT NULL,
              source_url TEXT NULL,
              author TEXT NULL,
              license TEXT NOT NULL,
              is_favorite INTEGER NOT NULL DEFAULT 0,
              default_exercise_type TEXT NULL,
              default_input_mode TEXT NULL,
              default_density TEXT NULL,
              default_paragraphs_per_part INTEGER NULL,
              default_instant_feedback INTEGER NULL,
              default_case_sensitive INTEGER NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              last_practiced_at INTEGER NULL,
              UNIQUE (language_code, source_url)
            );
          ''');
          rawDb.execute('''
            CREATE TABLE texts (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              language_code TEXT NOT NULL REFERENCES languages (code),
              title TEXT NOT NULL,
              body TEXT NOT NULL,
              cefr_level TEXT NOT NULL,
              word_count INTEGER NOT NULL,
              source_type TEXT NOT NULL,
              source_name TEXT NOT NULL,
              source_url TEXT NULL,
              author TEXT NULL,
              license TEXT NOT NULL,
              is_favorite INTEGER NOT NULL DEFAULT 0,
              collection_id INTEGER NULL REFERENCES collections (id) ON DELETE CASCADE,
              chapter_order INTEGER NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              last_practiced_at INTEGER NULL,
              UNIQUE (language_code, source_url)
            );
          ''');
          rawDb.execute('''
            CREATE TABLE collection_chapters (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              collection_id INTEGER NOT NULL REFERENCES collections (id) ON DELETE CASCADE,
              chapter_order INTEGER NOT NULL,
              title TEXT NOT NULL,
              source_url TEXT NULL,
              text_id INTEGER NULL REFERENCES texts (id) ON DELETE SET NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE test_sessions (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              text_id INTEGER NOT NULL REFERENCES texts (id) ON DELETE CASCADE,
              language_code TEXT NOT NULL,
              exercise_type TEXT NOT NULL,
              input_mode TEXT NOT NULL,
              density TEXT NOT NULL,
              cefr_level TEXT NOT NULL,
              status TEXT NOT NULL,
              total_items INTEGER NOT NULL,
              correct_first_try INTEGER NOT NULL,
              correct_final INTEGER NOT NULL,
              hints_used INTEGER NOT NULL DEFAULT 0,
              duration_seconds INTEGER NOT NULL DEFAULT 0,
              snapshot_json TEXT NOT NULL,
              started_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              completed_at INTEGER NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE attempt_items (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              session_id INTEGER NOT NULL REFERENCES test_sessions (id) ON DELETE CASCADE,
              item_index INTEGER NOT NULL,
              expected_answer TEXT NOT NULL,
              user_answer TEXT NOT NULL,
              is_correct INTEGER NOT NULL,
              used_hint INTEGER NOT NULL DEFAULT 0,
              attempts_count INTEGER NOT NULL DEFAULT 1
            );
          ''');
          rawDb.execute(
            "INSERT INTO languages (code, native_name, english_name) VALUES ('en', 'English', 'English');",
          );
          rawDb.execute(
            "INSERT INTO texts (language_code, title, body, cefr_level, word_count, source_type, source_name, license) VALUES ('en', 'Recovered Text', 'Existing saved text remains intact.', 'b1', 5, 'user', 'Personal', 'Private');",
          );
          rawDb.execute('PRAGMA user_version = 1;');
        },
      ),
    );

    final texts = await db.getAllTexts();
    expect(texts.single.title, 'Recovered Text');

    await db.updateTextSettings(
      textId: texts.single.id,
      defaultExerciseType: 'prepositions',
    );
    expect((await db.getTextById(texts.single.id))!.defaultExerciseType, 'prepositions');

    await db.close();
  });

  test('AppDatabase migrates cleanly from schema v2 -> v4 preserving collections and texts', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE languages (
              code TEXT NOT NULL PRIMARY KEY,
              native_name TEXT NOT NULL,
              english_name TEXT NOT NULL,
              is_enabled INTEGER NOT NULL DEFAULT 1
            );
          ''');
          rawDb.execute('''
            CREATE TABLE collections (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              language_code TEXT NOT NULL REFERENCES languages (code),
              title TEXT NOT NULL,
              description TEXT NULL,
              source_type TEXT NOT NULL,
              source_name TEXT NOT NULL,
              source_url TEXT NULL,
              author TEXT NULL,
              license TEXT NOT NULL,
              is_favorite INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              last_practiced_at INTEGER NULL,
              UNIQUE (language_code, source_url)
            );
          ''');
          rawDb.execute('''
            CREATE TABLE texts (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              language_code TEXT NOT NULL REFERENCES languages (code),
              title TEXT NOT NULL,
              body TEXT NOT NULL,
              cefr_level TEXT NOT NULL,
              word_count INTEGER NOT NULL,
              source_type TEXT NOT NULL,
              source_name TEXT NOT NULL,
              source_url TEXT NULL,
              author TEXT NULL,
              license TEXT NOT NULL,
              is_favorite INTEGER NOT NULL DEFAULT 0,
              collection_id INTEGER NULL REFERENCES collections (id) ON DELETE CASCADE,
              chapter_order INTEGER NULL,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              last_practiced_at INTEGER NULL,
              UNIQUE (language_code, source_url)
            );
          ''');
          rawDb.execute('''
            CREATE TABLE collection_chapters (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              collection_id INTEGER NOT NULL REFERENCES collections (id) ON DELETE CASCADE,
              chapter_order INTEGER NOT NULL,
              title TEXT NOT NULL,
              source_url TEXT NULL,
              text_id INTEGER NULL REFERENCES texts (id) ON DELETE SET NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE test_sessions (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              text_id INTEGER NOT NULL REFERENCES texts (id) ON DELETE CASCADE,
              language_code TEXT NOT NULL,
              exercise_type TEXT NOT NULL,
              input_mode TEXT NOT NULL,
              density TEXT NOT NULL,
              cefr_level TEXT NOT NULL,
              status TEXT NOT NULL,
              total_items INTEGER NOT NULL,
              correct_first_try INTEGER NOT NULL,
              correct_final INTEGER NOT NULL,
              hints_used INTEGER NOT NULL DEFAULT 0,
              duration_seconds INTEGER NOT NULL DEFAULT 0,
              snapshot_json TEXT NOT NULL,
              started_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              completed_at INTEGER NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE attempt_items (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              session_id INTEGER NOT NULL REFERENCES test_sessions (id) ON DELETE CASCADE,
              item_index INTEGER NOT NULL,
              expected_answer TEXT NOT NULL,
              user_answer TEXT NOT NULL,
              is_correct INTEGER NOT NULL,
              used_hint INTEGER NOT NULL DEFAULT 0,
              attempts_count INTEGER NOT NULL DEFAULT 1
            );
          ''');
          rawDb.execute(
            "INSERT INTO languages (code, native_name, english_name) VALUES ('en', 'English', 'English');",
          );
          rawDb.execute(
            "INSERT INTO collections (language_code, title, source_type, source_name, license) VALUES ('en', 'V2 Book', 'user', 'Custom Collection', 'Private');",
          );
          rawDb.execute(
            "INSERT INTO texts (language_code, title, body, cefr_level, word_count, source_type, source_name, license, collection_id, chapter_order) VALUES ('en', 'V2 Chapter 1', 'Chapter content from schema v2.', 'b1', 5, 'user', 'Custom Collection', 'Private', 1, 0);",
          );
          rawDb.execute('PRAGMA user_version = 2;');
        },
      ),
    );

    final cols = await db.getAllCollections();
    final texts = await db.getAllTexts();
    expect(cols.single.title, 'V2 Book');
    expect(texts.single.title, 'V2 Chapter 1');

    await db.updateCollectionSettings(
      collectionId: cols.single.id,
      defaultExerciseType: 'missingWords',
    );
    await db.updateTextSettings(
      textId: texts.single.id,
      defaultDensity: 'light',
    );
    expect((await db.getCollectionById(cols.single.id))!.defaultExerciseType, 'missingWords');
    expect((await db.getTextById(texts.single.id))!.defaultDensity, 'light');

    await db.close();
  });
}
