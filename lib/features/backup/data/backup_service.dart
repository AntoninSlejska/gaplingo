import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import 'backup_models.dart';

class BackupService {
  BackupService({
    required this.db,
    required this.prefsState,
    required this.prefsNotifier,
  });

  static const String appIdentifier = 'GapLingo';
  static const int currentSchemaVersion = 1;

  final AppDatabase db;
  final AppPreferencesState prefsState;
  final AppPreferencesNotifier prefsNotifier;

  Future<({String json, int textsCount, int sessionsCount})> exportBackupJson() async {
    final languages = await db.getAllLanguages();
    final texts = await db.getAllTexts();
    final sessions = await db.getAllSessions();
    final attempts = await db.getAllAttemptItems();

    final attemptsBySession = <int, List<Map<String, dynamic>>>{};
    for (final item in attempts) {
      attemptsBySession.putIfAbsent(item.sessionId, () => []).add({
        'itemIndex': item.itemIndex,
        'expectedAnswer': item.expectedAnswer,
        'userAnswer': item.userAnswer,
        'isCorrect': item.isCorrect,
        'usedHint': item.usedHint,
        'attemptsCount': item.attemptsCount,
      });
    }

    final payload = <String, dynamic>{
      'app': appIdentifier,
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'preferences': prefsState.toBackupMap(),
      'languages': languages
          .map(
            (l) => {
              'code': l.code,
              'nativeName': l.nativeName,
              'englishName': l.englishName,
              'isEnabled': l.isEnabled,
            },
          )
          .toList(),
      'texts': texts
          .map(
            (t) => {
              'id': t.id,
              'languageCode': t.languageCode,
              'title': t.title,
              'body': t.body,
              'cefrLevel': t.cefrLevel,
              'wordCount': t.wordCount,
              'sourceType': t.sourceType,
              'sourceName': t.sourceName,
              'sourceUrl': t.sourceUrl,
              'author': t.author,
              'license': t.license,
              'isFavorite': t.isFavorite,
              'createdAt': t.createdAt.toUtc().toIso8601String(),
              'lastPracticedAt': t.lastPracticedAt?.toUtc().toIso8601String(),
            },
          )
          .toList(),
      'sessions': sessions
          .map(
            (s) => {
              'textId': s.textId,
              'languageCode': s.languageCode,
              'exerciseType': s.exerciseType,
              'inputMode': s.inputMode,
              'density': s.density,
              'cefrLevel': s.cefrLevel,
              'status': s.status,
              'totalItems': s.totalItems,
              'correctFirstTry': s.correctFirstTry,
              'correctFinal': s.correctFinal,
              'hintsUsed': s.hintsUsed,
              'durationSeconds': s.durationSeconds,
              'snapshotJson': s.snapshotJson,
              'startedAt': s.startedAt.toUtc().toIso8601String(),
              'completedAt': s.completedAt?.toUtc().toIso8601String(),
              'attempts': attemptsBySession[s.id] ?? const <Map<String, dynamic>>[],
            },
          )
          .toList(),
    };

    const encoder = JsonEncoder.withIndent('  ');
    return (
      json: encoder.convert(payload),
      textsCount: texts.length,
      sessionsCount: sessions.length,
    );
  }

  BackupPreview parseAndValidate(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }
    if (decoded['app'] != appIdentifier) {
      throw const FormatException('Not a GapLingo backup file.');
    }
    if (decoded['schemaVersion'] != currentSchemaVersion) {
      throw const FormatException('Unsupported backup schema version.');
    }
    final texts = decoded['texts'];
    final sessions = decoded['sessions'];
    if (texts is! List || sessions is! List) {
      throw const FormatException('Backup is missing texts or sessions arrays.');
    }

    return BackupPreview(
      exportedAt: _parseDateTime(decoded['exportedAt']),
      textsCount: texts.length,
      sessionsCount: sessions.length,
      rawJson: decoded,
    );
  }

  Future<BackupImportSummary> restoreBackup({
    required BackupPreview preview,
    required BackupImportMode mode,
  }) async {
    final raw = preview.rawJson;
    final rawLanguages = raw['languages'] as List<dynamic>? ?? const [];
    final rawTexts = raw['texts'] as List<dynamic>;
    final rawSessions = raw['sessions'] as List<dynamic>;

    var textsImported = 0;
    var sessionsImported = 0;

    await db.transaction(() async {
      if (mode == BackupImportMode.replace) {
        await db.delete(db.attemptItems).go();
        await db.delete(db.testSessions).go();
        await db.delete(db.texts).go();
      }

      for (final item in rawLanguages) {
        if (item is! Map) continue;
        final code = (item['code'] ?? '').toString().trim();
        final nativeName = (item['nativeName'] ?? '').toString().trim();
        final englishName = (item['englishName'] ?? '').toString().trim();
        if (code.isEmpty || nativeName.isEmpty || englishName.isEmpty) continue;
        await db.upsertLanguage(
          code: code,
          nativeName: nativeName,
          englishName: englishName,
          isEnabled: item['isEnabled'] as bool? ?? true,
        );
      }

      final existingTexts = List<TextEntry>.from(await db.getAllTexts());
      final backupIdToLocalId = <int, int>{};

      for (final item in rawTexts) {
        if (item is! Map) continue;
        final backupId = (item['id'] as num?)?.toInt();
        final languageCode = (item['languageCode'] ?? '').toString().trim();
        final title = (item['title'] ?? '').toString().trim();
        final body = (item['body'] ?? '').toString().trim();
        if (languageCode.isEmpty || title.isEmpty || body.isEmpty) continue;

        final rawUrl = item['sourceUrl'] as String?;
        final cleanUrl =
            (rawUrl != null && rawUrl.trim().isNotEmpty) ? rawUrl.trim() : null;

        TextEntry? existing;
        for (final candidate in existingTexts) {
          if (candidate.languageCode != languageCode) continue;
          if (cleanUrl != null && candidate.sourceUrl == cleanUrl) {
            existing = candidate;
            break;
          }
          if (cleanUrl == null &&
              candidate.sourceUrl == null &&
              candidate.title == title &&
              candidate.body == body) {
            existing = candidate;
            break;
          }
        }

        if (existing != null) {
          if (backupId != null) {
            backupIdToLocalId[backupId] = existing.id;
          }
          continue;
        }

        final createdAt = _parseDateTime(item['createdAt']) ?? DateTime.now();
        final lastPracticedAt = _parseDateTime(item['lastPracticedAt']);

        final insertedId = await db.into(db.texts).insert(
              TextsCompanion.insert(
                languageCode: languageCode,
                title: title,
                body: body,
                cefrLevel: (item['cefrLevel'] ?? 'b1').toString().toLowerCase(),
                wordCount: (item['wordCount'] as num?)?.toInt() ?? 0,
                sourceType: (item['sourceType'] ?? 'user').toString(),
                sourceName: (item['sourceName'] ?? 'Personal Text').toString(),
                sourceUrl: Value(cleanUrl),
                author: Value(item['author'] as String?),
                license: (item['license'] ?? 'Private / Local').toString(),
                isFavorite: Value(item['isFavorite'] as bool? ?? false),
                createdAt: Value(createdAt),
                lastPracticedAt: Value(lastPracticedAt),
              ),
            );

        textsImported++;
        if (backupId != null) {
          backupIdToLocalId[backupId] = insertedId;
        }
        final insertedRow = await db.getTextById(insertedId);
        if (insertedRow != null) {
          existingTexts.add(insertedRow);
        }
      }

      final existingSessions = List<TestSession>.from(await db.getAllSessions());

      for (final item in rawSessions) {
        if (item is! Map) continue;
        final backupTextId = (item['textId'] as num?)?.toInt();
        final localTextId =
            backupTextId != null ? backupIdToLocalId[backupTextId] : null;
        if (localTextId == null) continue;

        final languageCode = (item['languageCode'] ?? '').toString().trim();
        final exerciseType = (item['exerciseType'] ?? '').toString().trim();
        final inputMode = (item['inputMode'] ?? 'multipleChoice').toString();
        final density = (item['density'] ?? 'standard').toString();
        final cefrLevel = (item['cefrLevel'] ?? 'b1').toString().toLowerCase();
        final status = (item['status'] ?? 'completed').toString();
        final totalItems = (item['totalItems'] as num?)?.toInt() ?? 0;
        final correctFirstTry = (item['correctFirstTry'] as num?)?.toInt() ?? 0;
        final correctFinal = (item['correctFinal'] as num?)?.toInt() ?? 0;
        final hintsUsed = (item['hintsUsed'] as num?)?.toInt() ?? 0;
        final durationSeconds = (item['durationSeconds'] as num?)?.toInt() ?? 0;
        final snapshotJson = (item['snapshotJson'] ?? '{}').toString();
        final startedAt = _parseDateTime(item['startedAt']) ?? DateTime.now();
        final completedAt = _parseDateTime(item['completedAt']);

        final isDuplicate = existingSessions.any(
          (s) =>
              s.textId == localTextId &&
              s.exerciseType == exerciseType &&
              s.totalItems == totalItems &&
              s.startedAt.millisecondsSinceEpoch ==
                  startedAt.millisecondsSinceEpoch,
        );
        if (isDuplicate) continue;

        final sessionId = await db.into(db.testSessions).insert(
              TestSessionsCompanion.insert(
                textId: localTextId,
                languageCode: languageCode,
                exerciseType: exerciseType,
                inputMode: inputMode,
                density: density,
                cefrLevel: cefrLevel,
                status: status,
                totalItems: totalItems,
                correctFirstTry: correctFirstTry,
                correctFinal: correctFinal,
                hintsUsed: Value(hintsUsed),
                durationSeconds: Value(durationSeconds),
                snapshotJson: snapshotJson,
                startedAt: Value(startedAt),
                completedAt: Value(completedAt),
              ),
            );

        final rawAttempts = item['attempts'] as List<dynamic>? ?? const [];
        for (final att in rawAttempts) {
          if (att is! Map) continue;
          await db.into(db.attemptItems).insert(
                AttemptItemsCompanion.insert(
                  sessionId: sessionId,
                  itemIndex: (att['itemIndex'] as num?)?.toInt() ?? 0,
                  expectedAnswer: (att['expectedAnswer'] ?? '').toString(),
                  userAnswer: (att['userAnswer'] ?? '').toString(),
                  isCorrect: att['isCorrect'] as bool? ?? false,
                  usedHint: Value(att['usedHint'] as bool? ?? false),
                  attemptsCount: Value((att['attemptsCount'] as num?)?.toInt() ?? 1),
                ),
              );
        }

        sessionsImported++;
      }
    });

    final rawPrefs = raw['preferences'];
    if (rawPrefs is Map<String, dynamic>) {
      await prefsNotifier.restoreFromBackupMap(rawPrefs);
    }

    return BackupImportSummary(
      textsImported: textsImported,
      sessionsImported: sessionsImported,
      exportedAt: preview.exportedAt,
    );
  }

  static DateTime? _parseDateTime(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }
}

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    db: ref.watch(appDatabaseProvider),
    prefsState: ref.watch(appPreferencesProvider),
    prefsNotifier: ref.read(appPreferencesProvider.notifier),
  );
});
