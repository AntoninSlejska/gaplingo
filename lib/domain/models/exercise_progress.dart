import 'dart:convert';

import 'exercise_config.dart';
import 'exercise_model.dart';

sealed class ExerciseProgressSnapshot {
  const ExerciseProgressSnapshot();

  int get doneCount;

  Map<String, dynamic> toJson();

  static ExerciseProgressSnapshot? tryFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    try {
      final kind = json['kind'] as String?;
      return switch (kind) {
        'cloze' => ClozeProgressSnapshot.fromJson(json),
        'sequenceOrder' => SequenceOrderProgressSnapshot.fromJson(json),
        'wordOrder' => WordOrderProgressSnapshot.fromJson(json),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }
}

class ClozeProgressSnapshot extends ExerciseProgressSnapshot {
  const ClozeProgressSnapshot({
    required this.answers,
    required this.states,
    required this.attempts,
    required this.usedHints,
    required this.firstTryCorrect,
    required this.firstWrongAnswers,
    required this.placedBankIndex,
    required this.activeBlankIndex,
    required this.checkedAll,
    required this.doneCount,
    this.hintLevels,
  });

  factory ClozeProgressSnapshot.fromJson(Map<String, dynamic> json) {
    return ClozeProgressSnapshot(
      answers: (json['answers'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      states: (json['states'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      attempts: (json['attempts'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      usedHints: (json['usedHints'] as List<dynamic>)
          .map((e) => e as bool)
          .toList(),
      firstTryCorrect: (json['firstTryCorrect'] as List<dynamic>)
          .map((e) => e as bool?)
          .toList(),
      firstWrongAnswers: (json['firstWrongAnswers'] as List<dynamic>)
          .map((e) => e as String?)
          .toList(),
      placedBankIndex: (json['placedBankIndex'] as List<dynamic>)
          .map((e) => e == null ? null : (e as num).toInt())
          .toList(),
      activeBlankIndex: (json['activeBlankIndex'] as num?)?.toInt() ?? 0,
      checkedAll: json['checkedAll'] as bool? ?? false,
      doneCount: (json['doneCount'] as num?)?.toInt() ?? 0,
      hintLevels: (json['hintLevels'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
    );
  }

  final List<String> answers;
  final List<String> states;
  final List<int> attempts;
  final List<bool> usedHints;
  final List<bool?> firstTryCorrect;
  final List<String?> firstWrongAnswers;
  final List<int?> placedBankIndex;
  final int activeBlankIndex;
  final bool checkedAll;
  @override
  final int doneCount;
  final List<int>? hintLevels;

  bool matchesLength(int count) {
    return answers.length == count &&
        states.length == count &&
        attempts.length == count &&
        usedHints.length == count &&
        firstTryCorrect.length == count &&
        firstWrongAnswers.length == count &&
        placedBankIndex.length == count &&
        (hintLevels == null || hintLevels!.length == count);
  }

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'cloze',
        'answers': answers,
        'states': states,
        'attempts': attempts,
        'usedHints': usedHints,
        'firstTryCorrect': firstTryCorrect,
        'firstWrongAnswers': firstWrongAnswers,
        'placedBankIndex': placedBankIndex,
        'activeBlankIndex': activeBlankIndex,
        'checkedAll': checkedAll,
        'doneCount': doneCount,
        if (hintLevels != null) 'hintLevels': hintLevels,
      };
}

class SequenceOrderProgressSnapshot extends ExerciseProgressSnapshot {
  const SequenceOrderProgressSnapshot({
    required this.currentOrder,
    required this.checkResults,
    required this.checkCount,
    required this.firstCheckCorrect,
    required this.firstWrongAtPos,
  });

  factory SequenceOrderProgressSnapshot.fromJson(Map<String, dynamic> json) {
    final rawFirstCorrect =
        json['firstCheckCorrect'] as Map<String, dynamic>? ?? const {};
    final rawFirstWrong =
        json['firstWrongAtPos'] as Map<String, dynamic>? ?? const {};
    return SequenceOrderProgressSnapshot(
      currentOrder: (json['currentOrder'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      checkResults: json['checkResults'] == null
          ? null
          : (json['checkResults'] as List<dynamic>)
              .map((e) => e as bool)
              .toList(),
      checkCount: (json['checkCount'] as num?)?.toInt() ?? 0,
      firstCheckCorrect: {
        for (final entry in rawFirstCorrect.entries)
          int.parse(entry.key): entry.value as bool,
      },
      firstWrongAtPos: {
        for (final entry in rawFirstWrong.entries)
          int.parse(entry.key): entry.value as String,
      },
    );
  }

  final List<int> currentOrder;
  final List<bool>? checkResults;
  final int checkCount;
  final Map<int, bool> firstCheckCorrect;
  final Map<int, String> firstWrongAtPos;

  @override
  int get doneCount =>
      checkResults?.where((ok) => ok).length ?? 0;

  bool matchesLength(int count) {
    if (currentOrder.length != count) return false;
    final seen = <int>{};
    for (final value in currentOrder) {
      if (value < 0 || value >= count || !seen.add(value)) {
        return false;
      }
    }
    if (checkResults != null && checkResults!.length != count) {
      return false;
    }
    return true;
  }

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'sequenceOrder',
        'currentOrder': currentOrder,
        'checkResults': checkResults,
        'checkCount': checkCount,
        'firstCheckCorrect': {
          for (final entry in firstCheckCorrect.entries)
            '${entry.key}': entry.value,
        },
        'firstWrongAtPos': {
          for (final entry in firstWrongAtPos.entries)
            '${entry.key}': entry.value,
        },
      };
}

class SavedWordOrderAttempt {
  const SavedWordOrderAttempt({
    required this.itemIndex,
    required this.expectedAnswer,
    required this.userAnswer,
    required this.isCorrect,
    required this.usedHint,
    required this.attemptsCount,
  });

  factory SavedWordOrderAttempt.fromJson(Map<String, dynamic> json) {
    return SavedWordOrderAttempt(
      itemIndex: (json['itemIndex'] as num).toInt(),
      expectedAnswer: json['expectedAnswer'] as String,
      userAnswer: json['userAnswer'] as String,
      isCorrect: json['isCorrect'] as bool,
      usedHint: json['usedHint'] as bool? ?? false,
      attemptsCount: (json['attemptsCount'] as num?)?.toInt() ?? 1,
    );
  }

  final int itemIndex;
  final String expectedAnswer;
  final String userAnswer;
  final bool isCorrect;
  final bool usedHint;
  final int attemptsCount;

  Map<String, dynamic> toJson() => {
        'itemIndex': itemIndex,
        'expectedAnswer': expectedAnswer,
        'userAnswer': userAnswer,
        'isCorrect': isCorrect,
        'usedHint': usedHint,
        'attemptsCount': attemptsCount,
      };
}

class WordOrderProgressSnapshot extends ExerciseProgressSnapshot {
  const WordOrderProgressSnapshot({
    required this.currentSentenceIdx,
    required this.placedChipIndices,
    this.placedSlotIndices,
    required this.currentSentenceCorrect,
    required this.hintsUsed,
    required this.currentUsedHint,
    required this.currentAttempts,
    required this.currentFirstWrongAnswer,
    required this.firstTryCount,
    required this.finalCount,
    required this.recordedAttempts,
  });

  factory WordOrderProgressSnapshot.fromJson(Map<String, dynamic> json) {
    final rawAttempts =
        json['recordedAttempts'] as List<dynamic>? ?? const <dynamic>[];
    final rawSlots = json['placedSlotIndices'] as List<dynamic>?;
    return WordOrderProgressSnapshot(
      currentSentenceIdx: (json['currentSentenceIdx'] as num?)?.toInt() ?? 0,
      placedChipIndices: (json['placedChipIndices'] as List<dynamic>? ??
              const <dynamic>[])
          .map((e) => (e as num).toInt())
          .toList(),
      placedSlotIndices: rawSlots
          ?.map((e) => e == null ? null : (e as num).toInt())
          .toList(),
      currentSentenceCorrect: json['currentSentenceCorrect'] as bool?,
      hintsUsed: (json['hintsUsed'] as num?)?.toInt() ?? 0,
      currentUsedHint: json['currentUsedHint'] as bool? ?? false,
      currentAttempts: (json['currentAttempts'] as num?)?.toInt() ?? 0,
      currentFirstWrongAnswer: json['currentFirstWrongAnswer'] as String?,
      firstTryCount: (json['firstTryCount'] as num?)?.toInt() ?? 0,
      finalCount: (json['finalCount'] as num?)?.toInt() ?? 0,
      recordedAttempts: rawAttempts
          .map((e) => SavedWordOrderAttempt.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final int currentSentenceIdx;
  final List<int> placedChipIndices;
  final List<int?>? placedSlotIndices;
  final bool? currentSentenceCorrect;
  final int hintsUsed;
  final bool currentUsedHint;
  final int currentAttempts;
  final String? currentFirstWrongAnswer;
  final int firstTryCount;
  final int finalCount;
  final List<SavedWordOrderAttempt> recordedAttempts;

  @override
  int get doneCount => currentSentenceIdx;

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'wordOrder',
        'currentSentenceIdx': currentSentenceIdx,
        'placedChipIndices': placedChipIndices,
        if (placedSlotIndices != null) 'placedSlotIndices': placedSlotIndices,
        'currentSentenceCorrect': currentSentenceCorrect,
        'hintsUsed': hintsUsed,
        'currentUsedHint': currentUsedHint,
        'currentAttempts': currentAttempts,
        'currentFirstWrongAnswer': currentFirstWrongAnswer,
        'firstTryCount': firstTryCount,
        'finalCount': finalCount,
        'recordedAttempts': recordedAttempts.map((a) => a.toJson()).toList(),
      };
}

class ExerciseSessionSnapshot {
  const ExerciseSessionSnapshot({
    this.payload,
    this.partIndex = 0,
    this.partCount = 1,
    this.caseSensitive = false,
    this.instantFeedback = true,
    this.originalViewed = false,
    this.doneCount = 0,
    this.updatedAt,
    this.progress,
  });

  final ExercisePayload? payload;
  final int partIndex;
  final int partCount;
  final bool caseSensitive;
  final bool instantFeedback;
  final bool originalViewed;
  final int doneCount;
  final DateTime? updatedAt;
  final ExerciseProgressSnapshot? progress;

  static String encode({
    required ExercisePayload payload,
    required int partIndex,
    required int partCount,
    required ExerciseConfig config,
    required bool originalViewed,
    required int doneCount,
    ExerciseProgressSnapshot? progress,
    DateTime? updatedAt,
  }) {
    final map = jsonDecode(payload.toJsonString()) as Map<String, dynamic>;
    map['partIndex'] = partIndex;
    map['partCount'] = partCount;
    map['caseSensitive'] = config.caseSensitive;
    map['instantFeedback'] = config.instantFeedback;
    map['originalViewed'] = originalViewed;
    map['doneCount'] = doneCount;
    map['updatedAt'] = (updatedAt ?? DateTime.now()).toUtc().toIso8601String();
    if (progress != null) {
      map['progress'] = progress.toJson();
    }
    return jsonEncode(map);
  }

  static ExerciseSessionSnapshot parse(String snapshotJson) {
    if (snapshotJson.trim().isEmpty) {
      return const ExerciseSessionSnapshot();
    }
    try {
      final decoded = jsonDecode(snapshotJson);
      if (decoded is! Map<String, dynamic>) {
        return const ExerciseSessionSnapshot();
      }
      ExercisePayload? payload;
      if (decoded['kind'] is String) {
        try {
          payload = ExercisePayload.fromJsonString(snapshotJson);
        } catch (_) {
          payload = null;
        }
      }
      final rawProgress = decoded['progress'];
      final progress = rawProgress is Map<String, dynamic>
          ? ExerciseProgressSnapshot.tryFromJson(rawProgress)
          : null;
      final rawUpdatedAt = decoded['updatedAt'];
      final updatedAt =
          rawUpdatedAt is String ? DateTime.tryParse(rawUpdatedAt) : null;
      final rawDone = (decoded['doneCount'] as num?)?.toInt();

      return ExerciseSessionSnapshot(
        payload: payload,
        partIndex: (decoded['partIndex'] as num?)?.toInt() ?? 0,
        partCount: (decoded['partCount'] as num?)?.toInt() ?? 1,
        caseSensitive: decoded['caseSensitive'] as bool? ?? false,
        instantFeedback: decoded['instantFeedback'] as bool? ?? true,
        originalViewed: decoded['originalViewed'] as bool? ?? false,
        doneCount: rawDone ?? progress?.doneCount ?? 0,
        updatedAt: updatedAt,
        progress: progress,
      );
    } catch (_) {
      return const ExerciseSessionSnapshot();
    }
  }

  ExerciseConfig toExerciseConfig({
    required String exerciseType,
    required String inputMode,
    required String density,
  }) {
    return ExerciseConfig(
      type: ExerciseType.fromName(exerciseType),
      inputMode: ClozeInputMode.fromName(inputMode),
      density: GapDensity.fromName(density),
      caseSensitive: caseSensitive,
      instantFeedback: instantFeedback,
      partIndex: partIndex,
    );
  }

  static ExerciseConfig resolveConfig({
    required String exerciseType,
    required String inputMode,
    required String density,
    required String snapshotJson,
  }) {
    return parse(snapshotJson).toExerciseConfig(
      exerciseType: exerciseType,
      inputMode: inputMode,
      density: density,
    );
  }
}
