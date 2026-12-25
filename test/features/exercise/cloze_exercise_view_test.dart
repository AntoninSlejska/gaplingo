import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/exercise/presentation/cloze_exercise_view.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const englishPack = LanguagePack(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
    textDirection: 'ltr',
    quickChars: [],
    readabilityMetric: 'flesch_en',
    abbreviations: [],
    wordlists: {},
    sources: [],
  );

  ClozeExercise buildArticleExercise(List<String> articles) {
    final tokens = <TextToken>[];
    final blanks = <ClozeBlank>[];
    var offset = 0;
    final buffer = StringBuffer();

    for (var i = 0; i < articles.length; i++) {
      if (i > 0) {
        buffer.write(' ');
        tokens.add(
          TextToken(
            text: ' ',
            isWord: false,
            start: offset,
            end: offset + 1,
            paragraphIndex: 0,
          ),
        );
        offset += 1;
      }

      final article = articles[i];
      final tokenIndex = tokens.length;
      buffer.write(article);
      tokens.add(
        TextToken(
          text: article,
          isWord: true,
          start: offset,
          end: offset + article.length,
          paragraphIndex: 0,
        ),
      );
      offset += article.length;

      blanks.add(
        ClozeBlank(
          index: i,
          tokenIndex: tokenIndex,
          expected: article,
          choices: const [],
          paragraphIndex: 0,
          sentenceContext: '_____ word.',
        ),
      );

      const suffix = ' word.';
      buffer.write(suffix);
      tokens.add(
        TextToken(
          text: ' ',
          isWord: false,
          start: offset,
          end: offset + 1,
          paragraphIndex: 0,
        ),
      );
      offset += 1;
      tokens.add(
        TextToken(
          text: 'word',
          isWord: true,
          start: offset,
          end: offset + 4,
          paragraphIndex: 0,
        ),
      );
      offset += 4;
      tokens.add(
        TextToken(
          text: '.',
          isWord: false,
          start: offset,
          end: offset + 1,
          paragraphIndex: 0,
        ),
      );
      offset += 1;
    }

    return ClozeExercise(
      type: ExerciseType.articles,
      inputMode: ClozeInputMode.wordBank,
      originalText: buffer.toString(),
      tokens: tokens,
      blanks: blanks,
      wordBank: articles,
    );
  }

  ClozeExercise buildWordBankExercise(
    List<String> words, {
    ExerciseType type = ExerciseType.missingWords,
    List<String>? wordBankOverride,
  }) {
    final tokens = <TextToken>[];
    final blanks = <ClozeBlank>[];
    var offset = 0;
    final buffer = StringBuffer();

    for (var i = 0; i < words.length; i++) {
      if (i > 0) {
        buffer.write(' ');
        tokens.add(
          TextToken(
            text: ' ',
            isWord: false,
            start: offset,
            end: offset + 1,
            paragraphIndex: 0,
          ),
        );
        offset += 1;
      }

      final word = words[i];
      final tokenIndex = tokens.length;
      buffer.write(word);
      tokens.add(
        TextToken(
          text: word,
          isWord: true,
          start: offset,
          end: offset + word.length,
          paragraphIndex: 0,
        ),
      );
      offset += word.length;

      blanks.add(
        ClozeBlank(
          index: i,
          tokenIndex: tokenIndex,
          expected: word,
          choices: const [],
          paragraphIndex: 0,
          sentenceContext: '_____ word.',
        ),
      );

      const suffix = ' word.';
      buffer.write(suffix);
      tokens.add(
        TextToken(
          text: ' ',
          isWord: false,
          start: offset,
          end: offset + 1,
          paragraphIndex: 0,
        ),
      );
      offset += 1;
      tokens.add(
        TextToken(
          text: 'word',
          isWord: true,
          start: offset,
          end: offset + 4,
          paragraphIndex: 0,
        ),
      );
      offset += 4;
      tokens.add(
        TextToken(
          text: '.',
          isWord: false,
          start: offset,
          end: offset + 1,
          paragraphIndex: 0,
        ),
      );
      offset += 1;
    }

    return ClozeExercise(
      type: type,
      inputMode: ClozeInputMode.wordBank,
      originalText: buffer.toString(),
      tokens: tokens,
      blanks: blanks,
      wordBank: wordBankOverride ?? List<String>.from(words),
    );
  }

  Future<void> pumpClozeView(
    WidgetTester tester,
    ClozeExercise exercise, {
    Size? containerSize,
    ExerciseConfig? config,
    TargetPlatform platform = TargetPlatform.macOS,
    ValueChanged<int>? onProgressChanged,
    ValueChanged<ExerciseSubmission>? onComplete,
  }) async {
    final child = Scaffold(
      body: ClozeExerciseView(
        exercise: exercise,
        pack: englishPack,
        config: config ??
            ExerciseConfig(
              type: exercise.type,
              inputMode: exercise.inputMode,
            ),
        fontScale: 1.0,
        onWordTap: (_) {},
        onProgressChanged: onProgressChanged ?? (_) {},
        onComplete: onComplete ?? (_) {},
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light().copyWith(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: containerSize == null
            ? child
            : Center(
                child: SizedBox(
                  width: containerSize.width,
                  height: containerSize.height,
                  child: child,
                ),
              ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Article word bank chips stay horizontally centered before and after placement',
      (tester) async {
    final exercise = buildArticleExercise(const ['the', 'a', 'an']);
    await pumpClozeView(tester, exercise);

    final trayFinder = find.ancestor(
      of: find.byType(ActionChip).first,
      matching: find.byType(SingleChildScrollView),
    );
    final wrapFinder = find.descendant(
      of: trayFinder,
      matching: find.byType(Wrap),
    );

    expect(tester.widget<Wrap>(wrapFinder).alignment, WrapAlignment.center);

    void expectChipsCentered() {
      final trayRect = tester.getRect(trayFinder);
      final chipFinder = find.descendant(
        of: trayFinder,
        matching: find.byType(ActionChip),
      );
      final count = chipFinder.evaluate().length;
      var leftEdge = double.infinity;
      var rightEdge = double.negativeInfinity;
      for (var i = 0; i < count; i++) {
        final chip = chipFinder.at(i);
        leftEdge = math.min(leftEdge, tester.getTopLeft(chip).dx);
        rightEdge = math.max(rightEdge, tester.getTopRight(chip).dx);
      }
      final leftMargin = leftEdge - trayRect.left;
      final rightMargin = trayRect.right - rightEdge;
      expect((leftMargin - rightMargin).abs(), lessThan(1.0));
    }

    expectChipsCentered();

    await tester.tap(find.widgetWithText(ActionChip, 'the'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: trayFinder, matching: find.byType(ActionChip)),
      findsNWidgets(2),
    );
    expectChipsCentered();
  });

  testWidgets(
      'Wrapped multi-row article word bank chips are horizontally centered on every row',
      (tester) async {
    final exercise = buildArticleExercise(
      const ['the', 'a', 'an', 'some', 'every', 'these', 'those', 'another'],
    );
    await pumpClozeView(
      tester,
      exercise,
      containerSize: const Size(400, 600),
    );

    final trayFinder = find.ancestor(
      of: find.byType(ActionChip).first,
      matching: find.byType(SingleChildScrollView),
    );
    final wrapFinder = find.descendant(
      of: trayFinder,
      matching: find.byType(Wrap),
    );

    expect(tester.widget<Wrap>(wrapFinder).alignment, WrapAlignment.center);

    final trayRect = tester.getRect(trayFinder);
    final chipFinder = find.descendant(
      of: trayFinder,
      matching: find.byType(ActionChip),
    );
    final rows = <int, List<Rect>>{};
    for (var i = 0; i < chipFinder.evaluate().length; i++) {
      final rect = tester.getRect(chipFinder.at(i));
      final rowKey = rect.top.round();
      rows.putIfAbsent(rowKey, () => <Rect>[]).add(rect);
    }

    expect(rows.length, greaterThanOrEqualTo(2));

    for (final rowRects in rows.values) {
      final rowLeft = rowRects.map((r) => r.left).reduce(math.min);
      final rowRight = rowRects.map((r) => r.right).reduce(math.max);
      final leftMargin = rowLeft - trayRect.left;
      final rightMargin = trayRect.right - rowRight;
      expect((leftMargin - rightMargin).abs(), lessThan(1.0));
    }
  });

  testWidgets(
      'Large word bank shows scrollbar, uses LongPressDraggable on touch, and scrolls when dragging a chip',
      (tester) async {
    const words = [
      'because',
      'Antarctic',
      'contamination',
      'times',
      'across',
      'continent',
      'serves',
      'Denmark',
      'United',
      'cores',
      'carries',
      'fingerprints',
      'Pirie',
      'thousands',
      'after',
      'leaded',
    ];
    final exercise = buildWordBankExercise(words);

    // Touch platform (iOS): LongPressDraggable and visible Scrollbar.
    await pumpClozeView(
      tester,
      exercise,
      containerSize: const Size(390, 700),
      platform: TargetPlatform.iOS,
    );

    final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
    expect(scrollbar.thumbVisibility, isTrue);
    expect(find.byType(LongPressDraggable<int>), findsNWidgets(words.length));
    expect(find.byType(Draggable<int>), findsNothing);

    final trayFinder = find.ancestor(
      of: find.byType(ActionChip).first,
      matching: find.byType(SingleChildScrollView),
    );
    final scrollableState = tester.state<ScrollableState>(
      find.descendant(
        of: trayFinder,
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollableState.position.maxScrollExtent, greaterThan(0));

    // Drag vertically directly on a visible chip; it must scroll the tray.
    await tester.drag(
      find.widgetWithText(ActionChip, 'because'),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    expect(scrollableState.position.pixels, greaterThan(0));

    // Desktop platform (macOS): keeps immediate Draggable.
    await pumpClozeView(
      tester,
      exercise,
      containerSize: const Size(390, 700),
      platform: TargetPlatform.macOS,
    );
    expect(find.byType(Draggable<int>), findsNWidgets(words.length));
    expect(find.byType(LongPressDraggable<int>), findsNothing);
  });

  testWidgets(
      'Misplaced wrong chip stays available in instant-feedback mode and is reclaimed by Reveal in non-instant mode',
      (tester) async {
    final exercise = buildWordBankExercise(const ['Denmark', 'United']);

    // Instant feedback: wrong chip remains in the tray.
    await pumpClozeView(
      tester,
      exercise,
      config: const ExerciseConfig(
        type: ExerciseType.missingWords,
        inputMode: ClozeInputMode.wordBank,
        instantFeedback: true,
      ),
    );

    await tester.tap(find.widgetWithText(ActionChip, 'United'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ActionChip, 'United'), findsOneWidget);

    // Non-instant feedback: chip moves into blank 1; Reveal on blank 2 reclaims it.
    ExerciseSubmission? submitted;
    await pumpClozeView(
      tester,
      exercise,
      config: const ExerciseConfig(
        type: ExerciseType.missingWords,
        inputMode: ClozeInputMode.wordBank,
        instantFeedback: false,
      ),
      onComplete: (s) => submitted = s,
    );

    // Place 'United' incorrectly into blank 0 (which expects 'Denmark').
    await tester.tap(find.widgetWithText(ActionChip, 'United'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, 'United'), findsNothing);

    // Active blank auto-advanced to blank 1 (expects 'United').
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(find.text('Reveal'), findsOneWidget);
    await tester.tap(find.text('Reveal'));
    await tester.pumpAndSettle();

    // Now blank 1 is solved with 'United', and blank 0 was freed.
    await tester.tap(find.widgetWithText(ActionChip, 'Denmark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    expect(submitted!.correctFinal, 2);
  });

  testWidgets(
      'Progressive Hint then Reveal works in Word Bank mode and updates button per blank',
      (tester) async {
    var lastProgress = 0;
    ExerciseSubmission? submitted;
    final exercise = buildWordBankExercise(const ['United', 'Denmark']);

    await pumpClozeView(
      tester,
      exercise,
      onProgressChanged: (done) => lastProgress = done,
      onComplete: (s) => submitted = s,
    );

    // First tap on Hint shows clue without solving blank 0.
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(lastProgress, 0);
    expect(find.text('U_____'), findsOneWidget);
    expect(find.text('Reveal'), findsOneWidget);

    // Switching to unhinted blank 1 reverts button label to Hint.
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('Hint'), findsOneWidget);

    // Switching back to hinted blank 0 restores Reveal label.
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('Reveal'), findsOneWidget);

    // Tapping Reveal solves blank 0, marks hint used, and advances to blank 1.
    await tester.tap(find.text('Reveal'));
    await tester.pumpAndSettle();
    expect(lastProgress, 1);
    expect(find.text('Hint'), findsOneWidget);

    // Hint on blank 1, then solve by tapping the highlighted chip 'Denmark'.
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(lastProgress, 1);
    await tester.tap(find.widgetWithText(ActionChip, 'Denmark'));
    await tester.pumpAndSettle();
    expect(lastProgress, 2);

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(submitted, isNotNull);
    expect(submitted!.correctFirstTry, 0);
    expect(submitted!.correctFinal, 2);
    expect(submitted!.hintsUsed, 2);
  });

  testWidgets(
      'Progressive Hint then Reveal eliminates half the distractors in Multiple Choice mode',
      (tester) async {
    var lastProgress = 0;
    const exercise = ClozeExercise(
      type: ExerciseType.articles,
      inputMode: ClozeInputMode.multipleChoice,
      originalText: 'the dog',
      tokens: [
        TextToken(text: 'the', isWord: true, start: 0, end: 3, paragraphIndex: 0),
        TextToken(text: ' ', isWord: false, start: 3, end: 4, paragraphIndex: 0),
        TextToken(text: 'dog', isWord: true, start: 4, end: 7, paragraphIndex: 0),
      ],
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: 0,
          expected: 'the',
          choices: ['a', 'the', 'an', 'some'],
          paragraphIndex: 0,
          sentenceContext: '_____ dog',
        ),
      ],
      wordBank: [],
    );

    await pumpClozeView(
      tester,
      exercise,
      onProgressChanged: (done) => lastProgress = done,
    );

    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();

    expect(lastProgress, 0);
    expect(find.text('Reveal'), findsOneWidget);

    final chips = tester.widgetList<ActionChip>(find.byType(ActionChip)).toList();
    final enabledChips = chips.where((c) => c.onPressed != null).toList();
    final disabledChips = chips.where((c) => c.onPressed == null).toList();
    expect(enabledChips.length, 2);
    expect(disabledChips.length, 2);
    expect(find.widgetWithText(ActionChip, 'the'), findsOneWidget);

    await tester.tap(find.text('Reveal'));
    await tester.pumpAndSettle();
    expect(lastProgress, 1);
  });

  testWidgets(
      'Progressive Hint then Reveal shows masked clue banner in C-Test type-in mode',
      (tester) async {
    var lastProgress = 0;
    const exercise = ClozeExercise(
      type: ExerciseType.cTest,
      inputMode: ClozeInputMode.typeIn,
      originalText: 'frisches Brot',
      tokens: [
        TextToken(
          text: 'frisches',
          isWord: true,
          start: 0,
          end: 8,
          paragraphIndex: 0,
        ),
        TextToken(text: ' ', isWord: false, start: 8, end: 9, paragraphIndex: 0),
        TextToken(
          text: 'Brot',
          isWord: true,
          start: 9,
          end: 13,
          paragraphIndex: 0,
        ),
      ],
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: 0,
          expected: 'ches',
          choices: [],
          paragraphIndex: 0,
          sentenceContext: 'fris_____ Brot',
          visiblePrefix: 'fris',
        ),
      ],
      wordBank: [],
    );

    await pumpClozeView(
      tester,
      exercise,
      onProgressChanged: (done) => lastProgress = done,
    );

    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();

    expect(lastProgress, 0);
    expect(find.text('Hint: frisc___'), findsOneWidget);
    expect(find.text('Reveal'), findsOneWidget);

    await tester.tap(find.text('Reveal'));
    await tester.pumpAndSettle();
    expect(lastProgress, 1);
  });
}
