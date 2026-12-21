import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/engines/vocab_scheduler.dart';

void main() {
  final baseTime = DateTime.utc(2026, 6, 1, 12, 0);

  test('new word starts as due and newWord mastery', () {
    const state = VocabReviewState();
    expect(state.totalReviews, 0);
    expect(state.accuracyPercent, isNull);
    expect(state.isDue(baseTime), isTrue);
    expect(state.mastery, VocabMastery.newWord);
  });

  test('SM-2 good rating progresses 1 -> 6 -> interval*EF and reaches mastered', () {
    const s0 = VocabReviewState();

    final r1 = VocabScheduler.schedule(s0, ReviewRating.good, now: baseTime);
    expect(r1.repetitions, 1);
    expect(r1.intervalDays, 1);
    expect(r1.easeFactor, closeTo(2.5, 0.001));
    expect(r1.nextReviewAt, baseTime.add(const Duration(days: 1)));
    expect(r1.wasCorrect, isTrue);

    final s1 = VocabReviewState(
      repetitions: r1.repetitions,
      intervalDays: r1.intervalDays,
      easeFactor: r1.easeFactor,
      correctCount: 1,
      nextReviewAt: r1.nextReviewAt,
      lastReviewedAt: r1.reviewedAt,
    );
    expect(s1.mastery, VocabMastery.learning);
    expect(s1.isDue(baseTime), isFalse);
    expect(s1.isDue(baseTime.add(const Duration(days: 1))), isTrue);

    final r2 = VocabScheduler.schedule(s1, ReviewRating.good, now: baseTime);
    expect(r2.repetitions, 2);
    expect(r2.intervalDays, 6);
    expect(r2.wasCorrect, isTrue);

    final s2 = VocabReviewState(
      repetitions: r2.repetitions,
      intervalDays: r2.intervalDays,
      easeFactor: r2.easeFactor,
      correctCount: 2,
      nextReviewAt: r2.nextReviewAt,
      lastReviewedAt: r2.reviewedAt,
    );
    expect(s2.mastery, VocabMastery.reviewing);

    final r3 = VocabScheduler.schedule(s2, ReviewRating.good, now: baseTime);
    expect(r3.repetitions, 3);
    expect(r3.intervalDays, 15);
    final s3 = VocabReviewState(
      repetitions: r3.repetitions,
      intervalDays: r3.intervalDays,
      easeFactor: r3.easeFactor,
      correctCount: 3,
      nextReviewAt: r3.nextReviewAt,
      lastReviewedAt: r3.reviewedAt,
    );
    expect(s3.mastery, VocabMastery.mastered);
    expect(s3.accuracyPercent, 100);
  });

  test('again resets repetitions and interval while flooring easeFactor at 1.3', () {
    const tough = VocabReviewState(
      repetitions: 4,
      intervalDays: 20,
      easeFactor: 1.35,
      correctCount: 4,
      incorrectCount: 1,
    );

    final res = VocabScheduler.schedule(tough, ReviewRating.again, now: baseTime);
    expect(res.repetitions, 0);
    expect(res.intervalDays, 0);
    expect(res.easeFactor, closeTo(1.3, 0.001));
    expect(res.nextReviewAt, baseTime);
    expect(res.wasCorrect, isFalse);
  });

  test('hard and easy ratings adjust interval and easeFactor as expected', () {
    const initial = VocabReviewState();

    final hard1 = VocabScheduler.schedule(initial, ReviewRating.hard, now: baseTime);
    expect(hard1.repetitions, 1);
    expect(hard1.intervalDays, 1);
    expect(hard1.easeFactor, closeTo(2.35, 0.001));
    expect(hard1.wasCorrect, isTrue);

    final hard2 = VocabScheduler.schedule(
      const VocabReviewState(repetitions: 2, intervalDays: 10, easeFactor: 1.3),
      ReviewRating.hard,
      now: baseTime,
    );
    expect(hard2.repetitions, 3);
    expect(hard2.intervalDays, 12);
    expect(hard2.easeFactor, closeTo(1.3, 0.001));

    final easy1 = VocabScheduler.schedule(initial, ReviewRating.easy, now: baseTime);
    expect(easy1.repetitions, 1);
    expect(easy1.intervalDays, 4);
    expect(easy1.easeFactor, closeTo(2.65, 0.001));
    expect(easy1.wasCorrect, isTrue);

    final easy2 = VocabScheduler.schedule(
      const VocabReviewState(repetitions: 1, intervalDays: 4, easeFactor: 2.65),
      ReviewRating.easy,
      now: baseTime,
    );
    expect(easy2.repetitions, 2);
    expect(easy2.intervalDays, 10);
    expect(easy2.easeFactor, closeTo(2.8, 0.001));

    expect(VocabScheduler.previewIntervalDays(initial, ReviewRating.again), 0);
    expect(VocabScheduler.previewIntervalDays(initial, ReviewRating.good), 1);
    expect(VocabScheduler.previewIntervalDays(initial, ReviewRating.easy), 4);
  });
}
