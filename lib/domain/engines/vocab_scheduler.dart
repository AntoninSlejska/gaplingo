import 'dart:math' as math;

enum ReviewRating { again, hard, good, easy }

enum VocabMastery { newWord, learning, reviewing, mastered }

class VocabReviewState {
  const VocabReviewState({
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easeFactor = 2.5,
    this.correctCount = 0,
    this.incorrectCount = 0,
    this.nextReviewAt,
    this.lastReviewedAt,
  });

  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final int correctCount;
  final int incorrectCount;
  final DateTime? nextReviewAt;
  final DateTime? lastReviewedAt;

  int get totalReviews => correctCount + incorrectCount;

  int? get accuracyPercent {
    final total = totalReviews;
    if (total == 0) return null;
    return ((correctCount / total) * 100).round();
  }

  bool isDue(DateTime now) {
    final next = nextReviewAt;
    return next == null || !next.isAfter(now);
  }

  VocabMastery get mastery {
    if (totalReviews == 0) return VocabMastery.newWord;
    if (repetitions >= 3 && intervalDays >= 14) return VocabMastery.mastered;
    if (repetitions >= 2) return VocabMastery.reviewing;
    return VocabMastery.learning;
  }
}

class VocabScheduleResult {
  const VocabScheduleResult({
    required this.repetitions,
    required this.intervalDays,
    required this.easeFactor,
    required this.nextReviewAt,
    required this.reviewedAt,
    required this.wasCorrect,
  });

  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final DateTime nextReviewAt;
  final DateTime reviewedAt;
  final bool wasCorrect;
}

class VocabScheduler {
  static const double minEaseFactor = 1.3;

  static VocabScheduleResult schedule(
    VocabReviewState current,
    ReviewRating rating, {
    DateTime? now,
  }) {
    final t = now ?? DateTime.now();
    final ef = math.max(minEaseFactor, current.easeFactor);

    switch (rating) {
      case ReviewRating.again:
        return VocabScheduleResult(
          repetitions: 0,
          intervalDays: 0,
          easeFactor: math.max(minEaseFactor, ef - 0.2),
          nextReviewAt: t,
          reviewedAt: t,
          wasCorrect: false,
        );
      case ReviewRating.hard:
        final nextReps = current.repetitions == 0 ? 1 : current.repetitions + 1;
        final nextInterval = current.repetitions == 0
            ? 1
            : math.max(1, (current.intervalDays * 1.2).round());
        return VocabScheduleResult(
          repetitions: nextReps,
          intervalDays: nextInterval,
          easeFactor: math.max(minEaseFactor, ef - 0.15),
          nextReviewAt: t.add(Duration(days: nextInterval)),
          reviewedAt: t,
          wasCorrect: true,
        );
      case ReviewRating.good:
        final nextReps = current.repetitions + 1;
        final nextInterval = current.repetitions == 0
            ? 1
            : (current.repetitions == 1
                ? 6
                : math.max(1, (current.intervalDays * ef).round()));
        return VocabScheduleResult(
          repetitions: nextReps,
          intervalDays: nextInterval,
          easeFactor: ef,
          nextReviewAt: t.add(Duration(days: nextInterval)),
          reviewedAt: t,
          wasCorrect: true,
        );
      case ReviewRating.easy:
        final nextReps = current.repetitions + 1;
        final nextInterval = current.repetitions == 0
            ? 4
            : (current.repetitions == 1
                ? 10
                : math.max(2, (current.intervalDays * ef * 1.3).round()));
        return VocabScheduleResult(
          repetitions: nextReps,
          intervalDays: nextInterval,
          easeFactor: ef + 0.15,
          nextReviewAt: t.add(Duration(days: nextInterval)),
          reviewedAt: t,
          wasCorrect: true,
        );
    }
  }

  static int previewIntervalDays(VocabReviewState current, ReviewRating rating) {
    return schedule(current, rating).intervalDays;
  }
}
