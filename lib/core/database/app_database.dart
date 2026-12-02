import 'package:drift/drift.dart';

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

@DriftDatabase(tables: [Languages, Texts, TestSessions, AttemptItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? openDefaultConnection());

  @override
  int get schemaVersion => 1;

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
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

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
  }) {
    final query = select(texts)
      ..where((t) {
        Expression<bool> predicate = t.languageCode.equals(languageCode);
        if (cefrLevel != null && cefrLevel.isNotEmpty) {
          predicate = predicate & t.cefrLevel.equals(cefrLevel);
        }
        if (favoritesOnly) {
          predicate = predicate & t.isFavorite.equals(true);
        }
        if (searchQuery != null && searchQuery.trim().isNotEmpty) {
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
  }) {
    final cleanUrl =
        (sourceUrl != null && sourceUrl.trim().isNotEmpty) ? sourceUrl.trim() : null;
    final cleanSource = (sourceName != null && sourceName.trim().isNotEmpty)
        ? sourceName.trim()
        : 'Personal Text';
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
        license: 'Private / Local',
      ),
    );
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

  Future<List<TestSession>> getAllSessions() => select(testSessions).get();

  Future<List<AttemptItem>> getAllAttemptItems() => select(attemptItems).get();

  Future<int> deleteText(int textId) {
    return (delete(texts)..where((t) => t.id.equals(textId))).go();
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

  // --- Test Sessions & Attempts ---

  Future<int> saveCompletedSession({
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
      final sessionId = await into(testSessions).insert(
        TestSessionsCompanion.insert(
          textId: textId,
          languageCode: languageCode,
          exerciseType: exerciseType,
          inputMode: inputMode,
          density: density,
          cefrLevel: cefrLevel,
          status: 'completed',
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

      for (final attempt in attempts) {
        await into(attemptItems).insert(
          attempt.copyWith(sessionId: Value(sessionId)),
        );
      }

      await (update(texts)..where((t) => t.id.equals(textId))).write(
        TextsCompanion(lastPracticedAt: Value(now)),
      );

      return sessionId;
    });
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

  Stream<Map<int, int>> watchBestScorePercentByText(String languageCode) {
    final query = select(testSessions)
      ..where(
        (s) =>
            s.languageCode.equals(languageCode) & s.status.equals('completed'),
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
  }) {
    final query = select(testSessions).join([
      innerJoin(texts, texts.id.equalsExp(testSessions.textId)),
    ])
      ..where(
        languageCode == null
            ? const Constant(true)
            : testSessions.languageCode.equals(languageCode),
      )
      ..orderBy([OrderingTerm.desc(testSessions.startedAt)])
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
            s.languageCode.equals(languageCode) & s.status.equals('completed'),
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
}
