import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/exercise/presentation/cloze_exercise_view.dart';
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

  Future<void> pumpClozeView(
    WidgetTester tester,
    ClozeExercise exercise, {
    Size? containerSize,
  }) async {
    final child = Scaffold(
      body: ClozeExerciseView(
        exercise: exercise,
        pack: englishPack,
        config: const ExerciseConfig(
          type: ExerciseType.articles,
          inputMode: ClozeInputMode.wordBank,
        ),
        fontScale: 1.0,
        onWordTap: (_) {},
        onProgressChanged: (_) {},
        onComplete: (_) {},
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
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
}
