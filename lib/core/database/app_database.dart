import 'package:drift/drift.dart';

import '../../domain/models/exercise_progress.dart';
import 'database_connection.dart';
import 'tables.dart';

part 'app_database.g.dart';

class SessionWithText {
  const SessionWithText({required this.session, required this.textTitle});

  final TestSession session;
  final String textTitle;
}

class AccuracyBucket {
  const AccuracyBucket({
    required this.key,
    required this.sessionsCount,
    required this.avgAccuracyPercent,
  });

  final String key;
  final int sessionsCount;
  final double avgAccuracyPercent;
}

class ProgressStats {
  const ProgressStats({
    required this.completedCount,
    required this.avgAccuracyPercent,
    required this.streakDays,
    required this.textsPracticedCount,
    required this.byExerciseType,
    required this.byCefrLevel,
  });

  static const empty = ProgressStats(
    completedCount: 0,
    avgAccuracyPercent: 0,
    streakDays: 0,
    textsPracticedCount: 0,
    byExerciseType: [],
    byCefrLevel: [],
  );

  final int completedCount;
  final double avgAccuracyPercent;
  final int streakDays;
  final int textsPracticedCount;
  final List<AccuracyBucket> byExerciseType;
  final List<AccuracyBucket> byCefrLevel;
}

class CollectionSummary {
  const CollectionSummary({
    required this.collection,
    required this.totalChapters,
    required this.downloadedCount,
    required this.practicedCount,
  });

  final CollectionEntry collection;
  final int totalChapters;
  final int downloadedCount;
  final int practicedCount;
}

class CollectionChapterWithText {
  const CollectionChapterWithText({
    required this.chapter,
    this.textEntry,
  });

  final CollectionChapter chapter;
  final TextEntry? textEntry;

  bool get isDownloaded => textEntry != null;
}

class CollectionDetail {
  const CollectionDetail({
    required this.collection,
    required this.chapters,
  });

  final CollectionEntry collection;
  final List<CollectionChapterWithText> chapters;
}

class ChapterNavigationContext {
  const ChapterNavigationContext({
    required this.collection,
    required this.currentIndex,
    required this.totalCount,
    this.previous,
    this.next,
  });

  final CollectionEntry collection;
  final int currentIndex;
  final int totalCount;
  final CollectionChapterWithText? previous;
  final CollectionChapterWithText? next;
}

@DriftDatabase(
  tables: [
    Languages,
    Texts,
    Collections,
    CollectionChapters,
    TestSessions,
    AttemptItems,
    DictionaryWords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? openDefaultConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_texts_lang_level ON texts (language_code, cefr_level);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_sessions_lang_status ON test_sessions (language_code, status);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_collections_lang ON collections (language_code);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_collection_chapters_order ON collection_chapters (collection_id, chapter_order);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_dictionary_words_lang_review ON dictionary_words (language_code, next_review_at);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_dictionary_words_lang_norm ON dictionary_words (language_code, normalized_word);',
          );
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            if (!(await _tableExists('collections'))) {
              await m.createTable(collections);
            }
            if (!(await _tableExists('collection_chapters'))) {
              await m.createTable(collectionChapters);
            }
            final textCols = await _columnNames('texts');
            await _addColumnIfMissing(m, texts, texts.collectionId, textCols);
            await _addColumnIfMissing(m, texts, texts.chapterOrder, textCols);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_collections_lang ON collections (language_code);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_collection_chapters_order ON collection_chapters (collection_id, chapter_order);',
            );
          }
          if (from < 3) {
            final colCols = await _columnNames('collections');
            await _addColumnIfMissing(
                m, collections, collections.defaultExerciseType, colCols);
            await _addColumnIfMissing(
                m, collections, collections.defaultInputMode, colCols);
            await _addColumnIfMissing(
                m, collections, collections.defaultDensity, colCols);
            await _addColumnIfMissing(
                m, collections, collections.defaultParagraphsPerPart, colCols);
            await _addColumnIfMissing(
                m, collections, collections.defaultInstantFeedback, colCols);
            await _addColumnIfMissing(
                m, collections, collections.defaultCaseSensitive, colCols);
          }
          if (from < 4) {
            final textCols = await _columnNames('texts');
            await _addColumnIfMissing(
                m, texts, texts.defaultExerciseType, textCols);
            await _addColumnIfMissing(
                m, texts, texts.defaultInputMode, textCols);
            await _addColumnIfMissing(
                m, texts, texts.defaultDensity, textCols);
            await _addColumnIfMissing(
                m, texts, texts.defaultParagraphsPerPart, textCols);
            await _addColumnIfMissing(
                m, texts, texts.defaultInstantFeedback, textCols);
            await _addColumnIfMissing(
                m, texts, texts.defaultCaseSensitive, textCols);
          }
          if (from < 5) {
            if (!(await _tableExists('dictionary_words'))) {
              await m.createTable(dictionaryWords);
            }
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_dictionary_words_lang_review ON dictionary_words (language_code, next_review_at);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_dictionary_words_lang_norm ON dictionary_words (language_code, normalized_word);',
            );
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<bool> _tableExists(String tableName) async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(tableName)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<Set<String>> _columnNames(String tableName) async {
    final rows = await customSelect('PRAGMA table_info("$tableName")').get();
    return rows.map((r) => r.read<String>('name')).toSet();
  }

  Future<void> _addColumnIfMissing<T extends Table>(
    Migrator m,
    TableInfo<T, dynamic> table,
    GeneratedColumn column,
    Set<String> existingColumns,
  ) async {
    if (!existingColumns.contains(column.name)) {
      await m.addColumn(table, column);
      existingColumns.add(column.name);
    }
  }

  // --- Languages ---

  Future<void> upsertLanguage({
    required String code,
    required String nativeName,
    required String englishName,
    bool isEnabled = true,
  }) {
    return into(languages).insertOnConflictUpdate(
      LanguagesCompanion.insert(
        code: code,
        nativeName: nativeName,
        englishName: englishName,
        isEnabled: Value(isEnabled),
      ),
    );
  }

  Stream<List<Language>> watchEnabledLanguages() {
    return (select(languages)
          ..where((l) => l.isEnabled.equals(true))
          ..orderBy([(l) => OrderingTerm.asc(l.code)]))
        .watch();
  }

  // --- Texts ---

  Stream<List<TextEntry>> watchTexts({
    required String languageCode,
    String? cefrLevel,
    String? searchQuery,
    bool favoritesOnly = false,
    bool excludeCollectionItems = false,
  }) {
    final hasSearch = searchQuery != null && searchQuery.trim().isNotEmpty;
    final query = select(texts)
      ..where((t) {
        Expression<bool> predicate = t.languageCode.equals(languageCode);
        if (excludeCollectionItems && !hasSearch) {
          predicate = predicate & t.collectionId.isNull();
        }
        if (cefrLevel != null && cefrLevel.isNotEmpty) {
          predicate = predicate & t.cefrLevel.equals(cefrLevel);
        }
        if (favoritesOnly) {
          predicate = predicate & t.isFavorite.equals(true);
        }
        if (hasSearch) {
          final pattern = '%${searchQuery.trim().toLowerCase()}%';
          predicate = predicate &
              (t.title.lower().like(pattern) | t.body.lower().like(pattern));
        }
        return predicate;
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.isFavorite),
        (t) => OrderingTerm.desc(t.lastPracticedAt),
        (t) => OrderingTerm.asc(t.cefrLevel),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch();
  }

  Stream<TextEntry?> watchTextById(int id) {
    return (select(texts)..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<TextEntry?> getTextById(int id) {
    return (select(texts)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertSeedTexts(List<TextsCompanion> items) async {
    await transaction(() async {
      for (final item in items) {
        final lang = item.languageCode.value;
        final url = item.sourceUrl.value;
        if (url != null) {
          final existing = await (select(texts)
                ..where(
                  (t) => t.languageCode.equals(lang) & t.sourceUrl.equals(url),
                ))
              .getSingleOrNull();
          if (existing != null) {
            continue;
          }
        }
        await into(texts).insert(item);
      }
    });
  }

  Future<int> insertUserText({
    required String languageCode,
    required String title,
    required String body,
    required String cefrLevel,
    required int wordCount,
    String? sourceName,
    String? sourceUrl,
    String? author,
    String? license,
  }) {
    final cleanUrl =
        (sourceUrl != null && sourceUrl.trim().isNotEmpty) ? sourceUrl.trim() : null;
    final cleanSource = (sourceName != null && sourceName.trim().isNotEmpty)
        ? sourceName.trim()
        : 'Personal Text';
    final cleanAuthor =
        (author != null && author.trim().isNotEmpty) ? author.trim() : null;
    final cleanLicense = (license != null && license.trim().isNotEmpty)
        ? license.trim()
        : 'Private / Local';
    return into(texts).insert(
      TextsCompanion.insert(
        languageCode: languageCode,
        title: title.trim(),
        body: body.trim(),
        cefrLevel: cefrLevel,
        wordCount: wordCount,
        sourceType: 'user',
        sourceName: cleanSource,
        sourceUrl: Value(cleanUrl),
        author: Value(cleanAuthor),
        license: cleanLicense,
      ),
    );
  }

  Future<int?> findTextIdBySourceUrl({
    required String languageCode,
    required String sourceUrl,
  }) async {
    final cleanUrl = sourceUrl.trim();
    if (cleanUrl.isEmpty) return null;
    final existing = await (select(texts)
          ..where(
            (t) => t.languageCode.equals(languageCode) & t.sourceUrl.equals(cleanUrl),
          ))
        .getSingleOrNull();
    return existing?.id;
  }

  Future<void> toggleFavorite(int textId) async {
    final entry = await getTextById(textId);
    if (entry == null) return;
    await (update(texts)..where((t) => t.id.equals(textId))).write(
      TextsCompanion(isFavorite: Value(!entry.isFavorite)),
    );
  }

  Future<void> updateTextLevel(int textId, String cefrLevel) {
    return (update(texts)..where((t) => t.id.equals(textId))).write(
      TextsCompanion(cefrLevel: Value(cefrLevel)),
    );
  }

  Future<bool> hasConflictingSourceUrl({
    required int excludeTextId,
    required String languageCode,
    required String sourceUrl,
  }) async {
    final cleanUrl = sourceUrl.trim();
    if (cleanUrl.isEmpty) return false;
    final existing = await (select(texts)
          ..where(
            (t) =>
                t.languageCode.equals(languageCode) &
                t.sourceUrl.equals(cleanUrl) &
                t.id.equals(excludeTextId).not(),
          ))
        .getSingleOrNull();
    return existing != null;
  }

  Future<void> updateTextEntry({
    required int textId,
    required String title,
    required String body,
    required String cefrLevel,
    required int wordCount,
    String? sourceName,
    String? sourceUrl,
  }) async {
    final cleanUrl =
        (sourceUrl != null && sourceUrl.trim().isNotEmpty) ? sourceUrl.trim() : null;
    final existing = await getTextById(textId);
    final resolvedSourceName = (sourceName != null && sourceName.trim().isNotEmpty)
        ? sourceName.trim()
        : (existing?.sourceName ?? 'Personal Text');

    await (update(texts)..where((t) => t.id.equals(textId))).write(
      TextsCompanion(
        title: Value(title.trim()),
        body: Value(body.trim()),
        cefrLevel: Value(cefrLevel.toLowerCase()),
        wordCount: Value(wordCount),
        sourceName: Value(resolvedSourceName),
        sourceUrl: Value(cleanUrl),
      ),
    );
  }

  Future<List<Language>> getAllLanguages() => select(languages).get();

  Future<List<TextEntry>> getAllTexts() => select(texts).get();

  Future<List<CollectionEntry>> getAllCollections() => select(collections).get();

  Future<List<CollectionChapter>> getAllCollectionChapters() =>
      select(collectionChapters).get();

  Future<List<CollectionChapter>> getChaptersForCollection(int collectionId) {
    return (select(collectionChapters)
          ..where((c) => c.collectionId.equals(collectionId))
          ..orderBy([(c) => OrderingTerm.asc(c.chapterOrder)]))
        .get();
  }

  Future<CollectionEntry?> getCollectionById(int id) {
    return (select(collections)..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  Stream<CollectionEntry?> watchCollectionById(int id) {
    return (select(collections)..where((c) => c.id.equals(id)))
        .watchSingleOrNull();
  }

  Stream<Map<String, int>> watchSavedCollectionSourceUrls(String languageCode) {
    final query = select(collections)
      ..where((c) => c.languageCode.equals(languageCode) & c.sourceUrl.isNotNull());
    return query.watch().map((rows) {
      final map = <String, int>{};
      for (final row in rows) {
        final url = row.sourceUrl;
        if (url != null && url.isNotEmpty) {
          map[url] = row.id;
        }
      }
      return map;
    });
  }

  Stream<List<CollectionSummary>> watchCollections({
    required String languageCode,
    bool favoritesOnly = false,
    String? searchQuery,
  }) {
    final query = select(collections).join([
      leftOuterJoin(
        collectionChapters,
        collectionChapters.collectionId.equalsExp(collections.id),
      ),
      leftOuterJoin(
        texts,
        texts.id.equalsExp(collectionChapters.textId),
      ),
    ])
      ..where(() {
        Expression<bool> pred = collections.languageCode.equals(languageCode);
        if (favoritesOnly) {
          pred = pred & collections.isFavorite.equals(true);
        }
        if (searchQuery != null && searchQuery.trim().isNotEmpty) {
          final pattern = '%${searchQuery.trim().toLowerCase()}%';
          pred = pred &
              (collections.title.lower().like(pattern) |
                  collections.author.lower().like(pattern) |
                  collectionChapters.title.lower().like(pattern));
        }
        return pred;
      }());

    return query.watch().map((rows) {
      final grouped = <int, _CollectionAccumulator>{};
      for (final row in rows) {
        final col = row.readTable(collections);
        final acc = grouped.putIfAbsent(col.id, () => _CollectionAccumulator(col));
        final chapter = row.readTableOrNull(collectionChapters);
        if (chapter != null && acc.seenChapterIds.add(chapter.id)) {
          acc.totalChapters++;
          final textEntry = row.readTableOrNull(texts);
          if (textEntry != null) {
            acc.downloadedCount++;
            if (textEntry.lastPracticedAt != null) {
              acc.practicedCount++;
            }
          }
        }
      }

      final result = grouped.values
          .map(
            (a) => CollectionSummary(
              collection: a.collection,
              totalChapters: a.totalChapters,
              downloadedCount: a.downloadedCount,
              practicedCount: a.practicedCount,
            ),
          )
          .toList()
        ..sort((a, b) {
          if (a.collection.isFavorite != b.collection.isFavorite) {
            return b.collection.isFavorite ? 1 : -1;
          }
          final aPracticed = a.collection.lastPracticedAt;
          final bPracticed = b.collection.lastPracticedAt;
          if (aPracticed != null && bPracticed != null) {
            final cmp = bPracticed.compareTo(aPracticed);
            if (cmp != 0) return cmp;
          } else if (aPracticed != null || bPracticed != null) {
            return bPracticed != null ? 1 : -1;
          }
          return b.collection.id.compareTo(a.collection.id);
        });
      return result;
    });
  }

  Stream<CollectionDetail?> watchCollectionDetail(int collectionId) {
    final query = select(collections).join([
      leftOuterJoin(
        collectionChapters,
        collectionChapters.collectionId.equalsExp(collections.id),
      ),
      leftOuterJoin(
        texts,
        texts.id.equalsExp(collectionChapters.textId),
      ),
    ])
      ..where(collections.id.equals(collectionId))
      ..orderBy([OrderingTerm.asc(collectionChapters.chapterOrder)]);

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final collection = rows.first.readTable(collections);
      final chapters = <CollectionChapterWithText>[];
      for (final row in rows) {
        final chapter = row.readTableOrNull(collectionChapters);
        if (chapter != null) {
          chapters.add(
            CollectionChapterWithText(
              chapter: chapter,
              textEntry: row.readTableOrNull(texts),
            ),
          );
        }
      }
      return CollectionDetail(collection: collection, chapters: chapters);
    });
  }

  Future<int> createUserCollection({
    required String languageCode,
    required String title,
    String? description,
  }) {
    final cleanDesc =
        (description != null && description.trim().isNotEmpty) ? description.trim() : null;
    return into(collections).insert(
      CollectionsCompanion.insert(
        languageCode: languageCode,
        title: title.trim(),
        description: Value(cleanDesc),
        sourceType: 'user',
        sourceName: 'Custom Collection',
        license: 'Private / Local',
      ),
    );
  }

  Future<int> saveRemoteCollection({
    required String languageCode,
    required String title,
    String? description,
    required String sourceId,
    required String sourceName,
    required String sourceUrl,
    required String license,
    String? author,
    required List<({int order, String title, String sourceUrl})> chapters,
  }) {
    return transaction(() async {
      final cleanUrl = sourceUrl.trim();
      final existing = await (select(collections)
            ..where(
              (c) =>
                  c.languageCode.equals(languageCode) &
                  c.sourceUrl.equals(cleanUrl),
            ))
          .getSingleOrNull();
      if (existing != null) {
        return existing.id;
      }

      final cleanDesc = (description != null && description.trim().isNotEmpty)
          ? description.trim()
          : null;
      final collectionId = await into(collections).insert(
        CollectionsCompanion.insert(
          languageCode: languageCode,
          title: title.trim(),
          description: Value(cleanDesc),
          sourceType: sourceId,
          sourceName: sourceName,
          sourceUrl: Value(cleanUrl),
          author: Value(author),
          license: license,
        ),
      );

      for (final ch in chapters) {
        await into(collectionChapters).insert(
          CollectionChaptersCompanion.insert(
            collectionId: collectionId,
            chapterOrder: ch.order,
            title: ch.title.trim(),
            sourceUrl: Value(ch.sourceUrl.trim()),
          ),
        );
      }

      return collectionId;
    });
  }

  Future<int> saveDownloadedChapterText({
    required int collectionId,
    required int chapterId,
    required int chapterOrder,
    required String languageCode,
    required String title,
    required String body,
    required String cefrLevel,
    required int wordCount,
    required String sourceId,
    required String sourceName,
    required String sourceUrl,
    required String license,
    String? author,
  }) {
    return transaction(() async {
      final cleanUrl = sourceUrl.trim();
      final existing = await (select(texts)
            ..where(
              (t) =>
                  t.languageCode.equals(languageCode) &
                  t.sourceUrl.equals(cleanUrl),
            ))
          .getSingleOrNull();

      final int textId;
      if (existing != null) {
        textId = existing.id;
        await (update(texts)..where((t) => t.id.equals(textId))).write(
          TextsCompanion(
            title: Value(title.trim()),
            body: Value(body.trim()),
            cefrLevel: Value(cefrLevel.toLowerCase()),
            wordCount: Value(wordCount),
            collectionId: Value(collectionId),
            chapterOrder: Value(chapterOrder),
          ),
        );
      } else {
        textId = await into(texts).insert(
          TextsCompanion.insert(
            languageCode: languageCode,
            title: title.trim(),
            body: body.trim(),
            cefrLevel: cefrLevel.toLowerCase(),
            wordCount: wordCount,
            sourceType: sourceId,
            sourceName: sourceName,
            sourceUrl: Value(cleanUrl),
            author: Value(author),
            license: license,
            collectionId: Value(collectionId),
            chapterOrder: Value(chapterOrder),
          ),
        );
      }

      await (update(collectionChapters)..where((c) => c.id.equals(chapterId)))
          .write(
        CollectionChaptersCompanion(
          textId: Value(textId),
          title: Value(title.trim()),
        ),
      );

      return textId;
    });
  }

  Future<void> addExistingTextToCollection({
    required int collectionId,
    required int textId,
  }) async {
    await transaction(() async {
      final text = await getTextById(textId);
      if (text == null) return;
      final existingChapters = await (select(collectionChapters)
            ..where((c) => c.collectionId.equals(collectionId))
            ..orderBy([(c) => OrderingTerm.desc(c.chapterOrder)]))
          .get();
      final nextOrder = existingChapters.isEmpty
          ? 0
          : existingChapters.first.chapterOrder + 1;

      await (update(texts)..where((t) => t.id.equals(textId))).write(
        TextsCompanion(
          collectionId: Value(collectionId),
          chapterOrder: Value(nextOrder),
        ),
      );

      final existingLink = await (select(collectionChapters)
            ..where(
              (c) =>
                  c.collectionId.equals(collectionId) & c.textId.equals(textId),
            ))
          .getSingleOrNull();
      if (existingLink == null) {
        await into(collectionChapters).insert(
          CollectionChaptersCompanion.insert(
            collectionId: collectionId,
            chapterOrder: nextOrder,
            title: text.title,
            sourceUrl: Value(text.sourceUrl),
            textId: Value(textId),
          ),
        );
      }
    });
  }

  Future<void> removeChapterFromCollection({
    required int chapterId,
    bool deleteText = false,
  }) async {
    await transaction(() async {
      final chapter = await (select(collectionChapters)
            ..where((c) => c.id.equals(chapterId)))
          .getSingleOrNull();
      if (chapter == null) return;

      final linkedTextId = chapter.textId;
      await (delete(collectionChapters)..where((c) => c.id.equals(chapterId)))
          .go();
      if (linkedTextId != null) {
        if (deleteText) {
          await (delete(texts)..where((t) => t.id.equals(linkedTextId))).go();
        } else {
          await (update(texts)..where((t) => t.id.equals(linkedTextId))).write(
            const TextsCompanion(
              collectionId: Value(null),
              chapterOrder: Value(null),
            ),
          );
        }
      }
    });
  }

  Future<void> updateCollection({
    required int collectionId,
    required String title,
    String? description,
  }) {
    final cleanDesc =
        (description != null && description.trim().isNotEmpty) ? description.trim() : null;
    return (update(collections)..where((c) => c.id.equals(collectionId))).write(
      CollectionsCompanion(
        title: Value(title.trim()),
        description: Value(cleanDesc),
      ),
    );
  }

  Future<void> updateCollectionSettings({
    required int collectionId,
    String? defaultExerciseType,
    String? defaultInputMode,
    String? defaultDensity,
    int? defaultParagraphsPerPart,
    bool? defaultInstantFeedback,
    bool? defaultCaseSensitive,
  }) {
    return (update(collections)..where((c) => c.id.equals(collectionId))).write(
      CollectionsCompanion(
        defaultExerciseType: Value(defaultExerciseType),
        defaultInputMode: Value(defaultInputMode),
        defaultDensity: Value(defaultDensity),
        defaultParagraphsPerPart: Value(defaultParagraphsPerPart),
        defaultInstantFeedback: Value(defaultInstantFeedback),
        defaultCaseSensitive: Value(defaultCaseSensitive),
      ),
    );
  }

  Future<void> updateTextSettings({
    required int textId,
    String? defaultExerciseType,
    String? defaultInputMode,
    String? defaultDensity,
    int? defaultParagraphsPerPart,
    bool? defaultInstantFeedback,
    bool? defaultCaseSensitive,
  }) {
    return (update(texts)..where((t) => t.id.equals(textId))).write(
      TextsCompanion(
        defaultExerciseType: Value(defaultExerciseType),
        defaultInputMode: Value(defaultInputMode),
        defaultDensity: Value(defaultDensity),
        defaultParagraphsPerPart: Value(defaultParagraphsPerPart),
        defaultInstantFeedback: Value(defaultInstantFeedback),
        defaultCaseSensitive: Value(defaultCaseSensitive),
      ),
    );
  }

  Future<void> toggleCollectionFavorite(int collectionId) async {
    final entry = await getCollectionById(collectionId);
    if (entry == null) return;
    await (update(collections)..where((c) => c.id.equals(collectionId))).write(
      CollectionsCompanion(isFavorite: Value(!entry.isFavorite)),
    );
  }

  Future<int> deleteCollection(int collectionId) {
    return transaction(() async {
      await (delete(collectionChapters)
            ..where((c) => c.collectionId.equals(collectionId)))
          .go();
      await (delete(texts)..where((t) => t.collectionId.equals(collectionId)))
          .go();
      return (delete(collections)..where((c) => c.id.equals(collectionId))).go();
    });
  }

  Future<List<TextEntry>> getStandaloneTextsForLanguage(String languageCode) {
    return (select(texts)
          ..where(
            (t) => t.languageCode.equals(languageCode) & t.collectionId.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.title)]))
        .get();
  }

  Future<ChapterNavigationContext?> getChapterNavigationForText(int textId) async {
    final entry = await getTextById(textId);
    final collectionId = entry?.collectionId;
    if (entry == null || collectionId == null) return null;

    final collection = await getCollectionById(collectionId);
    if (collection == null) return null;

    final query = select(collectionChapters).join([
      leftOuterJoin(texts, texts.id.equalsExp(collectionChapters.textId)),
    ])
      ..where(collectionChapters.collectionId.equals(collectionId))
      ..orderBy([OrderingTerm.asc(collectionChapters.chapterOrder)]);

    final rows = await query.get();
    final chapters = rows
        .map(
          (row) => CollectionChapterWithText(
            chapter: row.readTable(collectionChapters),
            textEntry: row.readTableOrNull(texts),
          ),
        )
        .toList();

    final idx = chapters.indexWhere((c) => c.chapter.textId == textId);
    if (idx < 0) return null;

    return ChapterNavigationContext(
      collection: collection,
      currentIndex: idx,
      totalCount: chapters.length,
      previous: idx > 0 ? chapters[idx - 1] : null,
      next: idx + 1 < chapters.length ? chapters[idx + 1] : null,
    );
  }

  Future<List<TestSession>> getAllSessions() => select(testSessions).get();

  Future<List<AttemptItem>> getAllAttemptItems() => select(attemptItems).get();

  Future<int> deleteText(int textId) {
    return transaction(() async {
      await (delete(collectionChapters)
            ..where(
              (c) =>
                  c.textId.equals(textId) &
                  (c.sourceUrl.isNull() |
                      (c.sourceUrl.lower().like('http://%') |
                              c.sourceUrl.lower().like('https://%'))
                          .not()),
            ))
          .go();
      await (update(collectionChapters)..where((c) => c.textId.equals(textId)))
          .write(const CollectionChaptersCompanion(textId: Value(null)));
      return (delete(texts)..where((t) => t.id.equals(textId))).go();
    });
  }

  Stream<Map<String, int>> watchSavedSourceUrls(String languageCode) {
    final query = select(texts)
      ..where((t) => t.languageCode.equals(languageCode) & t.sourceUrl.isNotNull());
    return query.watch().map((rows) {
      final map = <String, int>{};
      for (final row in rows) {
        final url = row.sourceUrl;
        if (url != null && url.isNotEmpty) {
          map[url] = row.id;
        }
      }
      return map;
    });
  }

  Future<int> saveRemoteText({
    required String languageCode,
    required String title,
    required String body,
    required String cefrLevel,
    required int wordCount,
    required String sourceId,
    required String sourceName,
    required String sourceUrl,
    required String license,
    String? author,
  }) async {
    final cleanUrl = sourceUrl.trim();
    final existing = await (select(texts)
          ..where(
            (t) => t.languageCode.equals(languageCode) & t.sourceUrl.equals(cleanUrl),
          ))
        .getSingleOrNull();
    if (existing != null) {
      return existing.id;
    }

    return into(texts).insert(
      TextsCompanion.insert(
        languageCode: languageCode,
        title: title.trim(),
        body: body.trim(),
        cefrLevel: cefrLevel.toLowerCase(),
        wordCount: wordCount,
        sourceType: sourceId,
        sourceName: sourceName,
        sourceUrl: Value(cleanUrl),
        author: Value(author),
        license: license,
      ),
    );
  }

  Future<int> saveSharedText({
    required String languageCode,
    required String title,
    required String body,
    required String cefrLevel,
    required int wordCount,
    String? sourceName,
    String? sourceUrl,
    String? author,
    String? license,
    String? defaultExerciseType,
    String? defaultInputMode,
    String? defaultDensity,
    int? defaultParagraphsPerPart,
    bool? defaultInstantFeedback,
    bool? defaultCaseSensitive,
  }) {
    return transaction(() async {
      final normalizedLang = _normalizeAndValidateLanguageCode(languageCode);
      await _ensureLanguageExists(normalizedLang);
      final resolvedUrl = await _deduplicateTextSourceUrl(
        languageCode: normalizedLang,
        sourceUrl: sourceUrl,
      );
      return into(texts).insert(
        TextsCompanion.insert(
          languageCode: normalizedLang,
          title: title.trim(),
          body: body.trim(),
          cefrLevel: cefrLevel.toLowerCase(),
          wordCount: wordCount,
          sourceType: 'shared',
          sourceName: (sourceName != null && sourceName.trim().isNotEmpty)
              ? sourceName.trim()
              : 'Shared',
          sourceUrl: Value(resolvedUrl),
          author: Value(author),
          license: (license != null && license.trim().isNotEmpty)
              ? license.trim()
              : 'Shared',
          defaultExerciseType: Value(defaultExerciseType),
          defaultInputMode: Value(defaultInputMode),
          defaultDensity: Value(defaultDensity),
          defaultParagraphsPerPart: Value(defaultParagraphsPerPart),
          defaultInstantFeedback: Value(defaultInstantFeedback),
          defaultCaseSensitive: Value(defaultCaseSensitive),
        ),
      );
    });
  }

  Future<int> saveSharedCollection({
    required String languageCode,
    required String title,
    String? description,
    String? sourceName,
    String? sourceUrl,
    String? author,
    String? license,
    String? defaultExerciseType,
    String? defaultInputMode,
    String? defaultDensity,
    int? defaultParagraphsPerPart,
    bool? defaultInstantFeedback,
    bool? defaultCaseSensitive,
    required List<
            ({
              int chapterOrder,
              String title,
              String? body,
              String? cefrLevel,
              int wordCount,
              String? sourceName,
              String? sourceUrl,
              String? author,
              String? license,
              String? defaultExerciseType,
              String? defaultInputMode,
              String? defaultDensity,
              int? defaultParagraphsPerPart,
              bool? defaultInstantFeedback,
              bool? defaultCaseSensitive,
            })>
        items,
  }) {
    return transaction(() async {
      final normalizedLang = _normalizeAndValidateLanguageCode(languageCode);
      await _ensureLanguageExists(normalizedLang);
      String? resolvedCollectionUrl;
      if (sourceUrl != null && sourceUrl.trim().isNotEmpty) {
        final clean = sourceUrl.trim();
        final existing = await (select(collections)
              ..where(
                (c) =>
                    c.languageCode.equals(normalizedLang) &
                    c.sourceUrl.equals(clean),
              ))
            .getSingleOrNull();
        if (existing == null) {
          resolvedCollectionUrl = clean;
        }
      }

      final cleanDesc = (description != null && description.trim().isNotEmpty)
          ? description.trim()
          : null;
      final collectionId = await into(collections).insert(
        CollectionsCompanion.insert(
          languageCode: normalizedLang,
          title: title.trim(),
          description: Value(cleanDesc),
          sourceType: 'shared',
          sourceName: (sourceName != null && sourceName.trim().isNotEmpty)
              ? sourceName.trim()
              : 'Shared Collection',
          sourceUrl: Value(resolvedCollectionUrl),
          author: Value(author),
          license: (license != null && license.trim().isNotEmpty)
              ? license.trim()
              : 'Shared',
          defaultExerciseType: Value(defaultExerciseType),
          defaultInputMode: Value(defaultInputMode),
          defaultDensity: Value(defaultDensity),
          defaultParagraphsPerPart: Value(defaultParagraphsPerPart),
          defaultInstantFeedback: Value(defaultInstantFeedback),
          defaultCaseSensitive: Value(defaultCaseSensitive),
        ),
      );

      for (final item in items) {
        int? textId;
        final itemBody = item.body?.trim();
        final itemSourceName = item.sourceName?.trim();
        final itemLicense = item.license?.trim();
        final itemSourceUrl = item.sourceUrl?.trim();
        if (itemBody != null && itemBody.isNotEmpty) {
          final resolvedItemUrl = await _deduplicateTextSourceUrl(
            languageCode: normalizedLang,
            sourceUrl: itemSourceUrl,
          );
          textId = await into(texts).insert(
            TextsCompanion.insert(
              languageCode: normalizedLang,
              title: item.title.trim(),
              body: itemBody,
              cefrLevel: (item.cefrLevel ?? 'b1').toLowerCase(),
              wordCount: item.wordCount,
              sourceType: 'shared',
              sourceName:
                  (itemSourceName != null && itemSourceName.isNotEmpty)
                      ? itemSourceName
                      : 'Shared',
              sourceUrl: Value(resolvedItemUrl),
              author: Value(item.author ?? author),
              license: (itemLicense != null && itemLicense.isNotEmpty)
                  ? itemLicense
                  : (license ?? 'Shared'),
              collectionId: Value(collectionId),
              chapterOrder: Value(item.chapterOrder),
              defaultExerciseType: Value(item.defaultExerciseType),
              defaultInputMode: Value(item.defaultInputMode),
              defaultDensity: Value(item.defaultDensity),
              defaultParagraphsPerPart: Value(item.defaultParagraphsPerPart),
              defaultInstantFeedback: Value(item.defaultInstantFeedback),
              defaultCaseSensitive: Value(item.defaultCaseSensitive),
            ),
          );
        }

        await into(collectionChapters).insert(
          CollectionChaptersCompanion.insert(
            collectionId: collectionId,
            chapterOrder: item.chapterOrder,
            title: item.title.trim(),
            sourceUrl: Value(
              (itemSourceUrl != null && itemSourceUrl.isNotEmpty)
                  ? itemSourceUrl
                  : null,
            ),
            textId: Value(textId),
          ),
        );
      }

      return collectionId;
    });
  }

  String _normalizeAndValidateLanguageCode(String languageCode) {
    final normalized = languageCode.trim().toLowerCase();
    if (normalized.length < 2 || normalized.length > 10) {
      throw ArgumentError.value(
        languageCode,
        'languageCode',
        'Language code must be between 2 and 10 characters.',
      );
    }
    return normalized;
  }

  Future<void> _ensureLanguageExists(String languageCode) async {
    final normalized = _normalizeAndValidateLanguageCode(languageCode);
    final existing = await (select(languages)
          ..where((l) => l.code.equals(normalized)))
        .getSingleOrNull();
    if (existing == null) {
      await upsertLanguage(
        code: normalized,
        nativeName: normalized.toUpperCase(),
        englishName: normalized.toUpperCase(),
      );
    }
  }

  Future<String?> _deduplicateTextSourceUrl({
    required String languageCode,
    String? sourceUrl,
  }) async {
    if (sourceUrl == null || sourceUrl.trim().isEmpty) return null;
    final clean = sourceUrl.trim();
    final conflict = await hasConflictingSourceUrl(
      excludeTextId: -1,
      languageCode: languageCode,
      sourceUrl: clean,
    );
    return conflict ? null : clean;
  }

  // --- Test Sessions & Attempts ---

  static const sessionStatusCompleted = 'completed';
  static const sessionStatusInProgress = 'in_progress';

  static DateTime _sessionSortTimestamp(TestSession s) {
    return ExerciseSessionSnapshot.parse(s.snapshotJson).updatedAt ??
        s.startedAt;
  }

  static int _compareSessionsNewestFirst(TestSession a, TestSession b) {
    final cmp = _sessionSortTimestamp(b).compareTo(_sessionSortTimestamp(a));
    if (cmp != 0) return cmp;
    return b.id.compareTo(a.id);
  }

  Future<int> saveInProgressSession({
    int? sessionId,
    required int textId,
    required String languageCode,
    required String exerciseType,
    required String inputMode,
    required String density,
    required String cefrLevel,
    required int totalItems,
    required int correctFirstTry,
    required int correctFinal,
    required int hintsUsed,
    required int durationSeconds,
    required String snapshotJson,
  }) {
    return transaction(() async {
      if (sessionId != null) {
        final existing = await getSessionById(sessionId);
        if (existing != null && existing.status == sessionStatusInProgress) {
          await (update(testSessions)..where((s) => s.id.equals(sessionId)))
              .write(
            TestSessionsCompanion(
              exerciseType: Value(exerciseType),
              inputMode: Value(inputMode),
              density: Value(density),
              cefrLevel: Value(cefrLevel),
              totalItems: Value(totalItems),
              correctFirstTry: Value(correctFirstTry),
              correctFinal: Value(correctFinal),
              hintsUsed: Value(hintsUsed),
              durationSeconds: Value(durationSeconds),
              snapshotJson: Value(snapshotJson),
              completedAt: const Value(null),
            ),
          );
          return sessionId;
        }
      }

      return into(testSessions).insert(
        TestSessionsCompanion.insert(
          textId: textId,
          languageCode: languageCode,
          exerciseType: exerciseType,
          inputMode: inputMode,
          density: density,
          cefrLevel: cefrLevel,
          status: sessionStatusInProgress,
          totalItems: totalItems,
          correctFirstTry: correctFirstTry,
          correctFinal: correctFinal,
          hintsUsed: Value(hintsUsed),
          durationSeconds: Value(durationSeconds),
          snapshotJson: snapshotJson,
          completedAt: const Value(null),
        ),
      );
    });
  }

  Future<int> saveCompletedSession({
    int? existingSessionId,
    required int textId,
    required String languageCode,
    required String exerciseType,
    required String inputMode,
    required String density,
    required String cefrLevel,
    required int totalItems,
    required int correctFirstTry,
    required int correctFinal,
    required int hintsUsed,
    required int durationSeconds,
    required String snapshotJson,
    required List<AttemptItemsCompanion> attempts,
  }) {
    return transaction(() async {
      final now = DateTime.now();
      final int sessionId;
      final existing = existingSessionId != null
          ? await getSessionById(existingSessionId)
          : null;

      if (existing != null) {
        sessionId = existing.id;
        await (update(testSessions)..where((s) => s.id.equals(sessionId)))
            .write(
          TestSessionsCompanion(
            exerciseType: Value(exerciseType),
            inputMode: Value(inputMode),
            density: Value(density),
            cefrLevel: Value(cefrLevel),
            status: const Value(sessionStatusCompleted),
            totalItems: Value(totalItems),
            correctFirstTry: Value(correctFirstTry),
            correctFinal: Value(correctFinal),
            hintsUsed: Value(hintsUsed),
            durationSeconds: Value(durationSeconds),
            snapshotJson: Value(snapshotJson),
            completedAt: Value(now),
          ),
        );
        await (delete(attemptItems)..where((a) => a.sessionId.equals(sessionId)))
            .go();
      } else {
        sessionId = await into(testSessions).insert(
          TestSessionsCompanion.insert(
            textId: textId,
            languageCode: languageCode,
            exerciseType: exerciseType,
            inputMode: inputMode,
            density: density,
            cefrLevel: cefrLevel,
            status: sessionStatusCompleted,
            totalItems: totalItems,
            correctFirstTry: correctFirstTry,
            correctFinal: correctFinal,
            hintsUsed: Value(hintsUsed),
            durationSeconds: Value(durationSeconds),
            snapshotJson: snapshotJson,
            startedAt: Value(now.subtract(Duration(seconds: durationSeconds))),
            completedAt: Value(now),
          ),
        );
      }

      for (final attempt in attempts) {
        await into(attemptItems).insert(
          attempt.copyWith(sessionId: Value(sessionId)),
        );
      }

      final text = await getTextById(textId);
      await (update(texts)..where((t) => t.id.equals(textId))).write(
        TextsCompanion(lastPracticedAt: Value(now)),
      );
      if (text?.collectionId != null) {
        await (update(collections)
              ..where((c) => c.id.equals(text!.collectionId!)))
            .write(CollectionsCompanion(lastPracticedAt: Value(now)));
      }

      return sessionId;
    });
  }

  Future<int> deleteSession(int sessionId) {
    return (delete(testSessions)..where((s) => s.id.equals(sessionId))).go();
  }

  Future<TestSession?> getSessionById(int sessionId) {
    return (select(testSessions)..where((s) => s.id.equals(sessionId)))
        .getSingleOrNull();
  }

  Future<List<AttemptItem>> getAttemptItemsForSession(int sessionId) {
    return (select(attemptItems)
          ..where((a) => a.sessionId.equals(sessionId))
          ..orderBy([(a) => OrderingTerm.asc(a.itemIndex)]))
        .get();
  }

  Stream<List<SessionWithText>> watchInProgressSessions({
    String? languageCode,
    int limit = 25,
  }) {
    final query = select(testSessions).join([
      innerJoin(texts, texts.id.equalsExp(testSessions.textId)),
    ])
      ..where(
        languageCode == null
            ? testSessions.status.equals(sessionStatusInProgress)
            : (testSessions.languageCode.equals(languageCode) &
                testSessions.status.equals(sessionStatusInProgress)),
      );

    return query.watch().map((rows) {
      final items = rows
          .map(
            (row) => SessionWithText(
              session: row.readTable(testSessions),
              textTitle: row.readTable(texts).title,
            ),
          )
          .toList()
        ..sort((a, b) => _compareSessionsNewestFirst(a.session, b.session));
      return items.length > limit ? items.sublist(0, limit) : items;
    });
  }

  Stream<TestSession?> watchLatestInProgressSessionForText(int textId) {
    final query = select(testSessions)
      ..where(
        (s) =>
            s.textId.equals(textId) &
            s.status.equals(sessionStatusInProgress),
      );
    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final sorted = List<TestSession>.from(rows)
        ..sort(_compareSessionsNewestFirst);
      return sorted.first;
    });
  }

  Future<TestSession?> getLatestInProgressSessionForText(
    int textId, {
    int? partIndex,
    String? exerciseType,
    String? inputMode,
    String? density,
  }) async {
    final rows = await (select(testSessions)
          ..where(
            (s) =>
                s.textId.equals(textId) &
                s.status.equals(sessionStatusInProgress),
          ))
        .get();
    final filtered = rows.where((s) {
      if (exerciseType != null && s.exerciseType != exerciseType) return false;
      if (inputMode != null && s.inputMode != inputMode) return false;
      if (density != null && s.density != density) return false;
      if (partIndex != null) {
        final parsedPart =
            ExerciseSessionSnapshot.parse(s.snapshotJson).partIndex;
        if (parsedPart != partIndex) return false;
      }
      return true;
    }).toList()
      ..sort(_compareSessionsNewestFirst);
    return filtered.isEmpty ? null : filtered.first;
  }

  Future<TestSession?> getLatestInProgressSessionForCollection(
    int collectionId,
  ) async {
    final query = select(testSessions).join([
      innerJoin(texts, texts.id.equalsExp(testSessions.textId)),
    ])
      ..where(
        texts.collectionId.equals(collectionId) &
            testSessions.status.equals(sessionStatusInProgress),
      );
    final rows = await query.get();
    if (rows.isEmpty) return null;
    final sessions = rows.map((r) => r.readTable(testSessions)).toList()
      ..sort(_compareSessionsNewestFirst);
    return sessions.first;
  }

  Stream<Map<int, int>> watchBestScorePercentByText(String languageCode) {
    final query = select(testSessions)
      ..where(
        (s) =>
            s.languageCode.equals(languageCode) &
            s.status.equals(sessionStatusCompleted),
      );
    return query.watch().map((rows) {
      final map = <int, int>{};
      for (final row in rows) {
        if (row.totalItems <= 0) continue;
        final pct = ((row.correctFirstTry / row.totalItems) * 100).round();
        final current = map[row.textId];
        if (current == null || pct > current) {
          map[row.textId] = pct;
        }
      }
      return map;
    });
  }

  Stream<List<SessionWithText>> watchRecentSessions({
    String? languageCode,
    int limit = 25,
    bool completedOnly = true,
  }) {
    final query = select(testSessions).join([
      innerJoin(texts, texts.id.equalsExp(testSessions.textId)),
    ])
      ..where(() {
        Expression<bool> predicate = const Constant(true);
        if (languageCode != null) {
          predicate = predicate & testSessions.languageCode.equals(languageCode);
        }
        if (completedOnly) {
          predicate =
              predicate & testSessions.status.equals(sessionStatusCompleted);
        }
        return predicate;
      }())
      ..orderBy([
        if (completedOnly) OrderingTerm.desc(testSessions.completedAt),
        OrderingTerm.desc(testSessions.startedAt),
      ])
      ..limit(limit);

    return query.watch().map(
          (rows) => rows
              .map(
                (row) => SessionWithText(
                  session: row.readTable(testSessions),
                  textTitle: row.readTable(texts).title,
                ),
              )
              .toList(),
        );
  }

  Stream<ProgressStats> watchProgressStats(String languageCode) {
    final query = select(testSessions)
      ..where(
        (s) =>
            s.languageCode.equals(languageCode) &
            s.status.equals(sessionStatusCompleted),
      )
      ..orderBy([(s) => OrderingTerm.desc(s.completedAt)]);

    return query.watch().map((rows) {
      if (rows.isEmpty) return ProgressStats.empty;

      final distinctTexts = <int>{};
      final byTypeAcc = <String, List<double>>{};
      final byLevelAcc = <String, List<double>>{};
      final activeDays = <DateTime>{};
      double sumAccuracy = 0;

      for (final row in rows) {
        distinctTexts.add(row.textId);
        final acc = row.totalItems > 0
            ? (row.correctFirstTry / row.totalItems) * 100.0
            : 0.0;
        sumAccuracy += acc;
        byTypeAcc.putIfAbsent(row.exerciseType, () => []).add(acc);
        byLevelAcc.putIfAbsent(row.cefrLevel, () => []).add(acc);

        final dt = row.completedAt ?? row.startedAt;
        activeDays.add(DateTime(dt.year, dt.month, dt.day));
      }

      final streak = _calculateStreakDays(activeDays, DateTime.now());

      List<AccuracyBucket> toBuckets(Map<String, List<double>> source) {
        return source.entries.map((e) {
          final avg = e.value.reduce((a, b) => a + b) / e.value.length;
          return AccuracyBucket(
            key: e.key,
            sessionsCount: e.value.length,
            avgAccuracyPercent: avg,
          );
        }).toList();
      }

      return ProgressStats(
        completedCount: rows.length,
        avgAccuracyPercent: sumAccuracy / rows.length,
        streakDays: streak,
        textsPracticedCount: distinctTexts.length,
        byExerciseType: toBuckets(byTypeAcc),
        byCefrLevel: toBuckets(byLevelAcc),
      );
    });
  }

  static int _calculateStreakDays(Set<DateTime> days, DateTime now) {
    if (days.isEmpty) return 0;
    final today = DateTime(now.year, now.month, now.day);
    var cursor = days.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    if (!days.contains(cursor)) return 0;

    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  // --- Local Dictionary ---

  static String normalizeDictionaryWord(String raw) {
    return raw.trim().toLowerCase();
  }

  String? _cleanOptional(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Stream<List<DictionaryWord>> watchDictionaryWords({
    required String languageCode,
    String? searchQuery,
    bool favoritesOnly = false,
  }) {
    final normalizedLang = languageCode.trim().toLowerCase();
    final hasSearch = searchQuery != null && searchQuery.trim().isNotEmpty;
    final query = select(dictionaryWords)
      ..where((w) {
        Expression<bool> predicate = w.languageCode.equals(normalizedLang);
        if (favoritesOnly) {
          predicate = predicate & w.isFavorite.equals(true);
        }
        if (hasSearch) {
          final pattern = '%${searchQuery.trim().toLowerCase()}%';
          predicate = predicate &
              (w.headword.lower().like(pattern) |
                  w.primaryDefinition.lower().like(pattern) |
                  w.personalNote.lower().like(pattern) |
                  w.contextSentence.lower().like(pattern));
        }
        return predicate;
      })
      ..orderBy([
        (w) => OrderingTerm.desc(w.createdAt),
        (w) => OrderingTerm.desc(w.id),
      ]);
    return query.watch();
  }

  Stream<DictionaryWord?> watchDictionaryWord({
    required String languageCode,
    required String normalizedWord,
  }) {
    final normalizedLang = languageCode.trim().toLowerCase();
    final key = normalizeDictionaryWord(normalizedWord);
    return (select(dictionaryWords)
          ..where(
            (w) =>
                w.languageCode.equals(normalizedLang) &
                w.normalizedWord.equals(key),
          ))
        .watchSingleOrNull();
  }

  Stream<DictionaryWord?> watchDictionaryWordById(int id) {
    return (select(dictionaryWords)..where((w) => w.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<DictionaryWord?> getDictionaryWordById(int id) {
    return (select(dictionaryWords)..where((w) => w.id.equals(id)))
        .getSingleOrNull();
  }

  Future<DictionaryWord?> getDictionaryWordByKey({
    required String languageCode,
    required String normalizedWord,
  }) {
    final normalizedLang = languageCode.trim().toLowerCase();
    final key = normalizeDictionaryWord(normalizedWord);
    return (select(dictionaryWords)
          ..where(
            (w) =>
                w.languageCode.equals(normalizedLang) &
                w.normalizedWord.equals(key),
          ))
        .getSingleOrNull();
  }

  Future<List<DictionaryWord>> getAllDictionaryWords() =>
      select(dictionaryWords).get();

  Future<List<DictionaryWord>> getDictionaryWordsForLanguage(
    String languageCode,
  ) {
    final normalizedLang = languageCode.trim().toLowerCase();
    return (select(dictionaryWords)
          ..where((w) => w.languageCode.equals(normalizedLang))
          ..orderBy([
            (w) => OrderingTerm.desc(w.createdAt),
            (w) => OrderingTerm.desc(w.id),
          ]))
        .get();
  }

  Future<int> saveDictionaryWordFromWiktionary({
    required String languageCode,
    required String headword,
    required String primaryDefinition,
    String? partOfSpeech,
    String? ipa,
    String? wiktionaryEdition,
    String? sourceUrl,
    String sectionsJson = '[]',
    String audioUrlsJson = '[]',
    int? sourceTextId,
    String? contextSentence,
    String? personalNote,
  }) {
    return transaction(() async {
      final normalizedLang = _normalizeAndValidateLanguageCode(languageCode);
      await _ensureLanguageExists(normalizedLang);
      final cleanHeadword = headword.trim();
      final key = normalizeDictionaryWord(cleanHeadword);
      final cleanDef = primaryDefinition.trim();
      final now = DateTime.now();

      final existing = await getDictionaryWordByKey(
        languageCode: normalizedLang,
        normalizedWord: key,
      );
      if (existing != null) {
        final resolvedAudio =
            audioUrlsJson.trim().isNotEmpty && audioUrlsJson.trim() != '[]'
                ? audioUrlsJson
                : existing.audioUrlsJson;
        await (update(dictionaryWords)..where((w) => w.id.equals(existing.id)))
            .write(
          DictionaryWordsCompanion(
            headword: Value(cleanHeadword),
            partOfSpeech: Value(_cleanOptional(partOfSpeech) ?? existing.partOfSpeech),
            ipa: Value(_cleanOptional(ipa) ?? existing.ipa),
            primaryDefinition: Value(cleanDef),
            personalNote: personalNote != null
                ? Value(_cleanOptional(personalNote))
                : const Value.absent(),
            wiktionaryEdition:
                Value(_cleanOptional(wiktionaryEdition) ?? existing.wiktionaryEdition),
            sourceUrl: Value(_cleanOptional(sourceUrl) ?? existing.sourceUrl),
            sectionsJson: Value(sectionsJson),
            audioUrlsJson: Value(resolvedAudio),
            sourceTextId: sourceTextId != null
                ? Value(sourceTextId)
                : const Value.absent(),
            contextSentence: Value(
              _cleanOptional(contextSentence) ?? existing.contextSentence,
            ),
            updatedAt: Value(now),
          ),
        );
        return existing.id;
      }

      return into(dictionaryWords).insert(
        DictionaryWordsCompanion.insert(
          languageCode: normalizedLang,
          headword: cleanHeadword,
          normalizedWord: key,
          partOfSpeech: Value(_cleanOptional(partOfSpeech)),
          ipa: Value(_cleanOptional(ipa)),
          primaryDefinition: cleanDef,
          personalNote: Value(_cleanOptional(personalNote)),
          wiktionaryEdition: Value(_cleanOptional(wiktionaryEdition)),
          sourceUrl: Value(_cleanOptional(sourceUrl)),
          sectionsJson: Value(sectionsJson),
          audioUrlsJson: Value(audioUrlsJson),
          sourceTextId: Value(sourceTextId),
          contextSentence: Value(_cleanOptional(contextSentence)),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  Future<void> updateDictionaryWordAudioUrls({
    required String languageCode,
    required String normalizedWord,
    required String audioUrlsJson,
  }) async {
    final cleanAudio = audioUrlsJson.trim();
    if (cleanAudio.isEmpty || cleanAudio == '[]') return;
    final normalizedLang = languageCode.trim().toLowerCase();
    final key = normalizeDictionaryWord(normalizedWord);
    final existing = await getDictionaryWordByKey(
      languageCode: normalizedLang,
      normalizedWord: key,
    );
    if (existing == null) return;
    final currentAudio = existing.audioUrlsJson.trim();
    if (currentAudio.isNotEmpty && currentAudio != '[]') return;
    await (update(dictionaryWords)..where((w) => w.id.equals(existing.id)))
        .write(
      DictionaryWordsCompanion(
        audioUrlsJson: Value(cleanAudio),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> upsertManualDictionaryWord({
    required String languageCode,
    required String headword,
    required String primaryDefinition,
    String? partOfSpeech,
    String? ipa,
    String? personalNote,
    String? contextSentence,
    int? sourceTextId,
  }) {
    return transaction(() async {
      final normalizedLang = _normalizeAndValidateLanguageCode(languageCode);
      await _ensureLanguageExists(normalizedLang);
      final cleanHeadword = headword.trim();
      final key = normalizeDictionaryWord(cleanHeadword);
      final now = DateTime.now();

      final existing = await getDictionaryWordByKey(
        languageCode: normalizedLang,
        normalizedWord: key,
      );
      if (existing != null) {
        await (update(dictionaryWords)..where((w) => w.id.equals(existing.id)))
            .write(
          DictionaryWordsCompanion(
            headword: Value(cleanHeadword),
            primaryDefinition: Value(primaryDefinition.trim()),
            partOfSpeech: Value(_cleanOptional(partOfSpeech)),
            ipa: Value(_cleanOptional(ipa)),
            personalNote: Value(_cleanOptional(personalNote)),
            contextSentence: Value(_cleanOptional(contextSentence)),
            sourceTextId: sourceTextId != null
                ? Value(sourceTextId)
                : const Value.absent(),
            updatedAt: Value(now),
          ),
        );
        return existing.id;
      }

      return into(dictionaryWords).insert(
        DictionaryWordsCompanion.insert(
          languageCode: normalizedLang,
          headword: cleanHeadword,
          normalizedWord: key,
          primaryDefinition: primaryDefinition.trim(),
          partOfSpeech: Value(_cleanOptional(partOfSpeech)),
          ipa: Value(_cleanOptional(ipa)),
          personalNote: Value(_cleanOptional(personalNote)),
          contextSentence: Value(_cleanOptional(contextSentence)),
          sourceTextId: Value(sourceTextId),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  Future<bool> hasConflictingDictionaryWord({
    required int excludeWordId,
    required String languageCode,
    required String normalizedWord,
  }) async {
    final normalizedLang = languageCode.trim().toLowerCase();
    final key = normalizeDictionaryWord(normalizedWord);
    if (key.isEmpty) return false;
    final existing = await (select(dictionaryWords)
          ..where(
            (w) =>
                w.languageCode.equals(normalizedLang) &
                w.normalizedWord.equals(key) &
                w.id.equals(excludeWordId).not(),
          ))
        .getSingleOrNull();
    return existing != null;
  }

  Future<void> updateDictionaryWordDetails({
    required int wordId,
    required String headword,
    required String primaryDefinition,
    String? partOfSpeech,
    String? ipa,
    String? personalNote,
    String? contextSentence,
  }) {
    return transaction(() async {
      final existing = await getDictionaryWordById(wordId);
      if (existing == null) return;
      final cleanHeadword = headword.trim();
      final key = normalizeDictionaryWord(cleanHeadword);
      final cleanDef = primaryDefinition.trim();
      final cleanPos = _cleanOptional(partOfSpeech);
      final cleanIpa = _cleanOptional(ipa);
      final snapshotInvalidated = cleanDef != existing.primaryDefinition ||
          cleanPos != existing.partOfSpeech ||
          cleanIpa != existing.ipa;

      await (update(dictionaryWords)..where((w) => w.id.equals(wordId))).write(
        DictionaryWordsCompanion(
          headword: Value(cleanHeadword),
          normalizedWord: Value(key),
          primaryDefinition: Value(cleanDef),
          partOfSpeech: Value(cleanPos),
          ipa: Value(cleanIpa),
          personalNote: Value(_cleanOptional(personalNote)),
          contextSentence: Value(_cleanOptional(contextSentence)),
          sectionsJson: snapshotInvalidated
              ? const Value('[]')
              : const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<void> toggleDictionaryWordFavorite(int wordId) async {
    final entry = await getDictionaryWordById(wordId);
    if (entry == null) return;
    await (update(dictionaryWords)..where((w) => w.id.equals(wordId))).write(
      DictionaryWordsCompanion(
        isFavorite: Value(!entry.isFavorite),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> deleteDictionaryWord(int wordId) {
    return (delete(dictionaryWords)..where((w) => w.id.equals(wordId))).go();
  }

  Future<int> restoreDeletedDictionaryWord(DictionaryWord word) {
    return transaction(() async {
      await _ensureLanguageExists(word.languageCode);
      final existing = await getDictionaryWordByKey(
        languageCode: word.languageCode,
        normalizedWord: word.normalizedWord,
      );
      if (existing != null) {
        return existing.id;
      }
      return into(dictionaryWords).insert(
        DictionaryWordsCompanion.insert(
          languageCode: word.languageCode,
          headword: word.headword,
          normalizedWord: word.normalizedWord,
          partOfSpeech: Value(word.partOfSpeech),
          ipa: Value(word.ipa),
          primaryDefinition: word.primaryDefinition,
          personalNote: Value(word.personalNote),
          wiktionaryEdition: Value(word.wiktionaryEdition),
          sourceUrl: Value(word.sourceUrl),
          sectionsJson: Value(word.sectionsJson),
          audioUrlsJson: Value(word.audioUrlsJson),
          sourceTextId: Value(word.sourceTextId),
          contextSentence: Value(word.contextSentence),
          isFavorite: Value(word.isFavorite),
          repetitions: Value(word.repetitions),
          intervalDays: Value(word.intervalDays),
          easeFactor: Value(word.easeFactor),
          nextReviewAt: Value(word.nextReviewAt),
          lastReviewedAt: Value(word.lastReviewedAt),
          correctCount: Value(word.correctCount),
          incorrectCount: Value(word.incorrectCount),
          createdAt: Value(word.createdAt),
          updatedAt: Value(word.updatedAt),
        ),
      );
    });
  }

  Future<void> recordDictionaryWordReview({
    required int wordId,
    required int repetitions,
    required int intervalDays,
    required double easeFactor,
    required DateTime nextReviewAt,
    required DateTime reviewedAt,
    required bool wasCorrect,
  }) async {
    final entry = await getDictionaryWordById(wordId);
    if (entry == null) return;
    await (update(dictionaryWords)..where((w) => w.id.equals(wordId))).write(
      DictionaryWordsCompanion(
        repetitions: Value(repetitions),
        intervalDays: Value(intervalDays),
        easeFactor: Value(easeFactor),
        nextReviewAt: Value(nextReviewAt),
        lastReviewedAt: Value(reviewedAt),
        correctCount: Value(entry.correctCount + (wasCorrect ? 1 : 0)),
        incorrectCount: Value(entry.incorrectCount + (wasCorrect ? 0 : 1)),
        updatedAt: Value(reviewedAt),
      ),
    );
  }
}

class _CollectionAccumulator {
  _CollectionAccumulator(this.collection);

  final CollectionEntry collection;
  final Set<int> seenChapterIds = {};
  int totalChapters = 0;
  int downloadedCount = 0;
  int practicedCount = 0;
}
