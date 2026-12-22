import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/exercise_progress.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/features/exercise/presentation/word_order_view.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildTestApp({
  required WordOrderExercise exercise,
  WordOrderProgressSnapshot? initialProgress,
  ValueChanged<WordOrderProgressSnapshot>? onProgressSnapshotChanged,
  ValueChanged<ExerciseSubmission>? onComplete,
}) {
  return MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: WordOrderView(
        exercise: exercise,
        fontScale: 1.0,
        onWordTap: (_) {},
        onProgressChanged: (_) {},
        onComplete: onComplete ?? (_) {},
        initialProgress: initialProgress,
        onProgressSnapshotChanged: onProgressSnapshotChanged,
      ),
    ),
  );
}

const _commaSentenceExercise = WordOrderExercise(
  sentences: [
    WordOrderSentence(
      index: 0,
      originalSentence: 'Every morning, Mia walks.',
      expectedWords: ['Every', 'morning', 'Mia', 'walks'],
      shuffledWords: ['walks', 'Every', 'Mia', 'morning'],
    ),
  ],
);

Future<void> _dragTo(
  WidgetTester tester,
  Finder from,
  Finder to,
) async {
  final start = tester.getCenter(from);
  final end = tester.getCenter(to);
  await tester.timedDragFrom(
    start,
    end - start,
    const Duration(milliseconds: 300),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'prefills punctuation and shows all empty word slots on initial render',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(exercise: _commaSentenceExercise));
    await tester.pumpAndSettle();

    for (var i = 0; i < 4; i++) {
      expect(find.byKey(ValueKey('word_order_slot_$i')), findsOneWidget);
    }
    expect(find.textContaining(',', findRichText: true), findsWidgets);
    expect(find.textContaining('.', findRichText: true), findsWidgets);
    expect(find.byType(InputChip), findsNothing);
  });

  testWidgets(
      'tapping a specific empty slot targets it for the next tapped pool word',
      (tester) async {
    WordOrderProgressSnapshot? latest;
    await tester.pumpWidget(
      _buildTestApp(
        exercise: _commaSentenceExercise,
        onProgressSnapshotChanged: (s) => latest = s,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('word_order_slot_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'Mia'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('word_order_placed_2')), findsOneWidget);
    expect(find.byKey(const ValueKey('word_order_placed_0')), findsNothing);
    expect(find.byKey(const ValueKey('word_order_placed_1')), findsNothing);
    expect(find.byKey(const ValueKey('word_order_placed_3')), findsNothing);
    expect(latest?.placedSlotIndices, [null, null, 2, null]);
  });

  testWidgets(
      'dragging a placed word to an empty slot moves it and leaves source empty',
      (tester) async {
    WordOrderProgressSnapshot? latest;
    await tester.pumpWidget(
      _buildTestApp(
        exercise: _commaSentenceExercise,
        onProgressSnapshotChanged: (s) => latest = s,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ActionChip, 'Mia'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('word_order_placed_0')), findsOneWidget);

    await _dragTo(
      tester,
      find.byKey(const ValueKey('word_order_placed_0')),
      find.byKey(const ValueKey('word_order_slot_2')),
    );

    expect(find.byKey(const ValueKey('word_order_placed_0')), findsNothing);
    expect(find.byKey(const ValueKey('word_order_placed_2')), findsOneWidget);
    final placedChip = tester.widget<InputChip>(
      find.byKey(const ValueKey('word_order_placed_2')),
    );
    expect((placedChip.label as Text).data, 'Mia');
    expect(latest?.placedSlotIndices, [null, null, 2, null]);
  });

  testWidgets(
      'dragging a placed word onto an occupied slot reorders and submits',
      (tester) async {
    ExerciseSubmission? submission;
    await tester.pumpWidget(
      _buildTestApp(
        exercise: _commaSentenceExercise,
        onComplete: (s) => submission = s,
      ),
    );
    await tester.pumpAndSettle();

    // Place with first two words swapped: morning Every Mia walks
    for (final word in ['morning', 'Every', 'Mia', 'walks']) {
      await tester.tap(find.widgetWithText(ActionChip, word));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    // Drag 'Every' from slot 1 onto slot 0
    await _dragTo(
      tester,
      find.byKey(const ValueKey('word_order_placed_1')),
      find.byKey(const ValueKey('word_order_slot_0')),
    );

    final ordered = List.generate(4, (i) {
      final chip = tester.widget<InputChip>(
        find.byKey(ValueKey('word_order_placed_$i')),
      );
      return (chip.label as Text).data;
    });
    expect(ordered, ['Every', 'morning', 'Mia', 'walks']);

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(submission, isNotNull);
    expect(submission!.correctFirstTry, 1);
    expect(submission!.correctFinal, 1);
  });

  testWidgets('dragging a pool word onto a specific slot places it there',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(exercise: _commaSentenceExercise));
    await tester.pumpAndSettle();

    await _dragTo(
      tester,
      find.widgetWithText(ActionChip, 'walks'),
      find.byKey(const ValueKey('word_order_slot_3')),
    );

    expect(find.byKey(const ValueKey('word_order_placed_3')), findsOneWidget);
    final placedChip = tester.widget<InputChip>(
      find.byKey(const ValueKey('word_order_placed_3')),
    );
    expect((placedChip.label as Text).data, 'walks');
    expect(find.byKey(const ValueKey('word_order_placed_0')), findsNothing);
  });

  testWidgets(
      'resumes words in their exact sparse slot positions from snapshot',
      (tester) async {
    const snapshot = WordOrderProgressSnapshot(
      currentSentenceIdx: 0,
      placedChipIndices: [2, 1],
      placedSlotIndices: [null, 2, null, 0],
      currentSentenceCorrect: null,
      hintsUsed: 0,
      currentUsedHint: false,
      currentAttempts: 0,
      currentFirstWrongAnswer: null,
      firstTryCount: 0,
      finalCount: 0,
      recordedAttempts: [],
    );

    await tester.pumpWidget(
      _buildTestApp(
        exercise: _commaSentenceExercise,
        initialProgress: snapshot,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('word_order_placed_0')), findsNothing);
    expect(find.byKey(const ValueKey('word_order_placed_1')), findsOneWidget);
    expect(find.byKey(const ValueKey('word_order_placed_2')), findsNothing);
    expect(find.byKey(const ValueKey('word_order_placed_3')), findsOneWidget);

    final chip1 = tester.widget<InputChip>(
      find.byKey(const ValueKey('word_order_placed_1')),
    );
    final chip3 = tester.widget<InputChip>(
      find.byKey(const ValueKey('word_order_placed_3')),
    );
    expect((chip1.label as Text).data, 'Mia');
    expect((chip3.label as Text).data, 'walks');
  });
}
