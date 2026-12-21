import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/features/dictionary/domain/wiktionary_entry.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('saves, deduplicates, updates audio/details, favorites, reviews, and restores dictionary words',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final sectionsJson = WiktionaryEntry.encodeSections(const [
      WiktionarySection(
        partOfSpeech: 'Noun',
        ipa: '/ˈkæt/',
        definitions: [
          WiktionaryDefinition(
            text: 'A small domesticated carnivorous mammal.',
            segments: [
              WiktionaryTextSegment(text: 'A small '),
              WiktionaryTextSegment(
                text: 'domesticated',
                linkWord: 'domesticated',
                linkLanguageCode: 'en',
              ),
              WiktionaryTextSegment(text: ' mammal.'),
            ],
            examples: ['The cat slept on the chair.'],
          ),
        ],
      ),
    ]);

    final id1 = await db.saveDictionaryWordFromWiktionary(
      languageCode: 'en',
      headword: 'Cat',
      primaryDefinition: 'A small domesticated carnivorous mammal.',
      partOfSpeech: 'Noun',
      ipa: '/ˈkæt/',
      wiktionaryEdition: 'en',
      sourceUrl: 'https://en.wiktionary.org/wiki/cat',
      sectionsJson: sectionsJson,
      audioUrlsJson: '[]',
      contextSentence: 'The cat slept on the chair.',
    );
    expect(id1, isPositive);

    await db.updateDictionaryWordDetails(
      wordId: id1,
      headword: 'Cat',
      primaryDefinition: 'A small domesticated carnivorous mammal.',
      partOfSpeech: 'Noun',
      ipa: '/ˈkæt/',
      personalNote: 'Katze',
      contextSentence: 'The cat slept on the chair.',
    );
    await db.toggleDictionaryWordFavorite(id1);

    final reviewTime = DateTime.utc(2026, 6, 1, 12, 0);
    await db.recordDictionaryWordReview(
      wordId: id1,
      repetitions: 2,
      intervalDays: 6,
      easeFactor: 2.5,
      nextReviewAt: reviewTime.add(const Duration(days: 6)),
      reviewedAt: reviewTime,
      wasCorrect: true,
    );

    // Re-saving from Wiktionary deduplicates and preserves note, favorite, and SM-2 stats.
    final idDup = await db.saveDictionaryWordFromWiktionary(
      languageCode: 'en',
      headword: 'cat',
      primaryDefinition: 'Updated definition.',
      partOfSpeech: 'Noun',
      sectionsJson: sectionsJson,
      audioUrlsJson: '[]',
    );
    expect(idDup, id1);

    final afterDup = await db.getDictionaryWordById(id1);
    expect(afterDup, isNotNull);
    expect(afterDup!.primaryDefinition, 'Updated definition.');
    expect(afterDup.personalNote, 'Katze');
    expect(afterDup.isFavorite, isTrue);
    expect(afterDup.repetitions, 2);
    expect(afterDup.intervalDays, 6);
    expect(afterDup.correctCount, 1);

    // Backfills audio URLs when previously empty.
    await db.updateDictionaryWordAudioUrls(
      languageCode: 'en',
      normalizedWord: 'cat',
      audioUrlsJson: WiktionaryEntry.encodeAudioUrls(
        ['https://upload.wikimedia.org/cat.ogg'],
      ),
    );
    final withAudio = await db.getDictionaryWordById(id1);
    expect(
      WiktionaryEntry.decodeAudioUrls(withAudio!.audioUrlsJson),
      ['https://upload.wikimedia.org/cat.ogg'],
    );

    // Does not overwrite existing non-empty audio URLs.
    await db.updateDictionaryWordAudioUrls(
      languageCode: 'en',
      normalizedWord: 'cat',
      audioUrlsJson: WiktionaryEntry.encodeAudioUrls(
        ['https://upload.wikimedia.org/other.ogg'],
      ),
    );
    final stillOriginalAudio = await db.getDictionaryWordById(id1);
    expect(
      WiktionaryEntry.decodeAudioUrls(stillOriginalAudio!.audioUrlsJson),
      ['https://upload.wikimedia.org/cat.ogg'],
    );

    // Search and favorites filter.
    final found = await db
        .watchDictionaryWords(
          languageCode: 'en',
          searchQuery: 'katze',
          favoritesOnly: true,
        )
        .first;
    expect(found.map((w) => w.id), [id1]);

    // Decodes offline sections intact.
    final decodedSections = WiktionaryEntry.decodeSections(withAudio.sectionsJson);
    expect(decodedSections.length, 1);
    expect(decodedSections.single.partOfSpeech, 'Noun');
    expect(decodedSections.single.definitions.single.segments[1].linkWord,
        'domesticated');
    expect(WiktionaryEntry.decodeSections('not-json'), isEmpty);

    // Delete and restore (Undo flow).
    await db.deleteDictionaryWord(id1);
    expect(await db.getDictionaryWordById(id1), isNull);
    final restoredId = await db.restoreDeletedDictionaryWord(stillOriginalAudio);
    final restored = await db.getDictionaryWordById(restoredId);
    expect(restored, isNotNull);
    expect(restored!.personalNote, 'Katze');
    expect(restored.repetitions, 2);
    expect(restored.isFavorite, isTrue);

    // Editing only personalNote preserves sectionsJson; editing primaryDefinition clears it.
    expect(WiktionaryEntry.decodeSections(restored.sectionsJson), isNotEmpty);
    await db.updateDictionaryWordDetails(
      wordId: restoredId,
      headword: restored.headword,
      primaryDefinition: restored.primaryDefinition,
      partOfSpeech: restored.partOfSpeech,
      ipa: restored.ipa,
      personalNote: 'Hauskatze',
      contextSentence: restored.contextSentence,
    );
    final afterNoteEdit = await db.getDictionaryWordById(restoredId);
    expect(WiktionaryEntry.decodeSections(afterNoteEdit!.sectionsJson), isNotEmpty);

    await db.updateDictionaryWordDetails(
      wordId: restoredId,
      headword: restored.headword,
      primaryDefinition: 'Custom edited definition.',
      partOfSpeech: restored.partOfSpeech,
      ipa: restored.ipa,
      personalNote: 'Hauskatze',
      contextSentence: restored.contextSentence,
    );
    final afterDefEdit = await db.getDictionaryWordById(restoredId);
    expect(afterDefEdit!.sectionsJson, '[]');

    // Non-HTTP(S) audio URLs are stripped during encode/decode.
    final mixedAudioJson = WiktionaryEntry.encodeAudioUrls([
      'javascript:alert(1)',
      'file:///etc/passwd',
      'data:audio/wav;base64,AAAA',
      'https://upload.wikimedia.org/valid.ogg',
    ]);
    expect(
      WiktionaryEntry.decodeAudioUrls(mixedAudioJson),
      ['https://upload.wikimedia.org/valid.ogg'],
    );
    expect(
      WiktionaryEntry.decodeAudioUrls('["file:///bad.mp3","https://example.org/ok.mp3"]'),
      ['https://example.org/ok.mp3'],
    );
  });

  test('AppDatabase migrates idempotently from v1 -> v5 and v4 -> v5', () async {
    final dbV1 = AppDatabase(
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
            INSERT INTO languages (code, native_name, english_name, is_enabled)
            VALUES ('de', 'Deutsch', 'German', 1);
          ''');
          rawDb.execute('PRAGMA user_version = 1;');
        },
      ),
    );
    addTearDown(dbV1.close);

    final id = await dbV1.upsertManualDictionaryWord(
      languageCode: 'de',
      headword: 'Wald',
      primaryDefinition: 'Ein großes Gebiet mit Bäumen.',
      personalNote: 'Forest',
    );
    expect(id, isPositive);
    expect((await dbV1.getAllDictionaryWords()).single.headword, 'Wald');
    expect(dbV1.schemaVersion, 5);

    final dbV4 = AppDatabase(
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
              collection_id INTEGER NULL,
              chapter_order INTEGER NULL,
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
            INSERT INTO languages (code, native_name, english_name, is_enabled)
            VALUES ('en', 'English', 'English', 1);
          ''');
          rawDb.execute('PRAGMA user_version = 4;');
        },
      ),
    );
    addTearDown(dbV4.close);

    final enId = await dbV4.upsertManualDictionaryWord(
      languageCode: 'en',
      headword: 'meadow',
      primaryDefinition: 'A field of grass and wildflowers.',
    );
    expect(enId, isPositive);
    expect((await dbV4.getDictionaryWordsForLanguage('en')).length, 1);
  });
}
