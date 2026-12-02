import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/features/exercise/presentation/word_order_view.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildWordOrderTestApp({
  required WordOrderExercise exercise,
}) {
  return MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: WordOrderView(
        exercise: exercise,
        fontScale: 1.0,
        onWordTap: (_) {},
        onProgressChanged: (_) {},
        onComplete: (_) {},
      ),
    ),
  );
}

List<String> _placedWords(WidgetTester tester) {
  return tester
      .widgetList<InputChip>(find.byType(InputChip))
      .map((chip) => (chip.label as Text).data!)
      .toList();
}

void main() {
  testWidgets(
      'Hint clears misplaced trailing words and places next correct word',
      (tester) async {
    const exercise = WordOrderExercise(
      sentences: [
        WordOrderSentence(
          index: 0,
          originalSentence: 'This article by Carlos appeared first in Spanish',
          expectedWords: [
            'This',
            'article',
            'by',
            'Carlos',
            'appeared',
            'first',
            'in',
            'Spanish',
          ],
          shuffledWords: [
            'Spanish',
            'by',
            'appeared',
            'article',
            'This',
            'in',
            'Carlos',
            'first',
          ],
        ),
      ],
    );

    await tester.pumpWidget(_buildWordOrderTestApp(exercise: exercise));
    await tester.pumpAndSettle();

    // Place valid prefix ("This", "article") followed by misplaced words
    // including an already-consumed later word ("appeared").
    for (final word in ['This', 'article', 'appeared', 'first', 'in', 'Spanish']) {
      await tester.tap(find.widgetWithText(ActionChip, word));
      await tester.pump();
    }

    expect(
      _placedWords(tester),
      ['This', 'article', 'appeared', 'first', 'in', 'Spanish'],
    );

    // Tapping Hint trims back to the valid prefix ("This", "article") and
    // places the next expected word ("by").
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(_placedWords(tester), ['This', 'article', 'by']);

    // Further Hint taps continue advancing cleanly even to "appeared" (which
    // was returned to the pool).
    await tester.tap(find.text('Hint'));
    await tester.pump();
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(_placedWords(tester), ['This', 'article', 'by', 'Carlos', 'appeared']);
  });

  testWidgets(
      'Hint stays enabled when all words are placed in wrong order and disables once correct',
      (tester) async {
    const exercise = WordOrderExercise(
      sentences: [
        WordOrderSentence(
          index: 0,
          originalSentence: 'Bright morning light',
          expectedWords: ['Bright', 'morning', 'light'],
          shuffledWords: ['light', 'Bright', 'morning'],
        ),
      ],
    );

    await tester.pumpWidget(_buildWordOrderTestApp(exercise: exercise));
    await tester.pumpAndSettle();

    // Place all 3 words in the wrong order.
    await tester.tap(find.widgetWithText(ActionChip, 'Bright'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ActionChip, 'light'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ActionChip, 'morning'));
    await tester.pumpAndSettle();

    expect(_placedWords(tester), ['Bright', 'light', 'morning']);

    // Hint must still be enabled because the placed order is wrong.
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(_placedWords(tester), ['Bright', 'morning']);

    // Hint places final word and then becomes disabled once sentence matches.
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(_placedWords(tester), ['Bright', 'morning', 'light']);

    final hintButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Hint'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(hintButton.onPressed, isNull);
  });
}
