import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/domain/nlp/unicode_tokenizer.dart';
import 'package:gaplingo/features/exercise/presentation/cloze_exercise_view.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/features/exercise/presentation/results_screen.dart';
import 'package:gaplingo/features/exercise/presentation/sequence_order_view.dart';
import 'package:gaplingo/features/exercise/presentation/word_order_view.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _enPack = LanguagePack(
  code: 'en',
  nativeName: 'English',
  englishName: 'English',
  textDirection: 'ltr',
  quickChars: [],
  readabilityMetric: 'flesch_kincaid_en',
  abbreviations: ['Mr.'],
  wordlists: {},
  sources: [],
);

const _dePack = LanguagePack(
  code: 'de',
  nativeName: 'Deutsch',
  englishName: 'German',
  textDirection: 'ltr',
  quickChars: ['ä', 'ö', 'ü', 'ß'],
  readabilityMetric: 'amstad_de',
  abbreviations: [],
  wordlists: {},
  sources: [],
);

Future<int> _seedText(
  AppDatabase db, {
  required String lang,
  required String title,
  required String body,
}) async {
  await db.upsertLanguage(
    code: lang,
    nativeName: lang == 'de' ? 'Deutsch' : 'English',
    englishName: lang == 'de' ? 'German' : 'English',
  );
  return db.into(db.texts).insert(
        TextsCompanion.insert(
          languageCode: lang,
          title: title,
          body: body,
          cefrLevel: 'a1',
          wordCount: UnicodeTokenizer.countWords(body),
          sourceType: 'user',
          sourceName: 'Test',
          license: 'CC0 1.0',
        ),
      );
}

Future<void> _pumpResultsScreen(
  WidgetTester tester, {
  required AppDatabase db,
  required SharedPreferences prefs,
  required int sessionId,
  required Map<String, LanguagePack> packs,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        languagePacksProvider.overrideWith((ref) async => packs),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: ResultsScreen(sessionId: sessionId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
      'Cloze instant feedback preserves first wrong answer and renders complete marked sentence',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    const text = 'I met the old captain yesterday. He smiled warmly.';
    final textId = await _seedText(
      db,
      lang: 'en',
      title: 'Captain Story',
      body: text,
    );
    final tokens = UnicodeTokenizer.tokenize(text);
    final theIdx = tokens.indexWhere((t) => t.isWord && t.text == 'the');
    final exercise = ClozeExercise(
      type: ExerciseType.articles,
      inputMode: ClozeInputMode.multipleChoice,
      originalText: text,
      tokens: tokens,
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: theIdx,
          expected: 'the',
          choices: const ['a', 'the', 'an'],
          paragraphIndex: 0,
          sentenceContext: 'I met _____ old captain yesterday.',
        ),
      ],
      wordBank: const [],
    );

    ExerciseSubmission? submitted;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ClozeExerciseView(
            exercise: exercise,
            pack: _enPack,
            config: const ExerciseConfig(
              type: ExerciseType.articles,
              inputMode: ClozeInputMode.multipleChoice,
              instantFeedback: true,
            ),
            fontScale: 1.0,
            onWordTap: (_) {},
            onProgressChanged: (_) {},
            onComplete: (s) => submitted = s,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Pick wrong answer first, then correct it.
    await tester.tap(find.widgetWithText(ActionChip, 'a'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'the'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    final attempt = submitted!.attempts.single;
    expect(attempt.expectedAnswer.value, 'the');
    expect(attempt.userAnswer.value, 'a');
    expect(attempt.isCorrect.value, isTrue);
    expect(attempt.attemptsCount.value, 2);

    final sessionId = await db.saveCompletedSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: ExerciseType.articles.name,
      inputMode: ClozeInputMode.multipleChoice.name,
      density: GapDensity.standard.name,
      cefrLevel: 'a1',
      totalItems: 1,
      correctFirstTry: submitted!.correctFirstTry,
      correctFinal: submitted!.correctFinal,
      hintsUsed: submitted!.hintsUsed,
      durationSeconds: 12,
      snapshotJson: exercise.toJsonString(),
      attempts: submitted!.attempts,
    );

    await _pumpResultsScreen(
      tester,
      db: db,
      prefs: prefs,
      sessionId: sessionId,
      packs: const {'en': _enPack},
    );

    expect(find.text('Correct: the'), findsOneWidget);
    expect(find.text('Your answer: a'), findsOneWidget);
    expect(find.text('Your answer: the'), findsNothing);
    expect(find.text('the'), findsOneWidget);
    expect(find.text('a'), findsNothing);
    expect(find.textContaining('I met ', findRichText: true), findsOneWidget);
    expect(
      find.textContaining(' old captain yesterday.', findRichText: true),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'C-Test preserves full wrong answer without duplicating prefix and shows sentence context',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    const text = 'Sie kauft frisches Brot.';
    final textId = await _seedText(
      db,
      lang: 'de',
      title: 'Brot',
      body: text,
    );
    final tokens = UnicodeTokenizer.tokenize(text);
    final idx = tokens.indexWhere((t) => t.isWord && t.text == 'frisches');
    final exercise = ClozeExercise(
      type: ExerciseType.cTest,
      inputMode: ClozeInputMode.typeIn,
      originalText: text,
      tokens: tokens,
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: idx,
          expected: 'ches',
          choices: const [],
          paragraphIndex: 0,
          sentenceContext: 'Sie kauft fris_____ Brot.',
          visiblePrefix: 'fris',
        ),
      ],
      wordBank: const [],
    );

    ExerciseSubmission? submitted;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ClozeExerciseView(
            exercise: exercise,
            pack: _dePack,
            config: const ExerciseConfig(
              type: ExerciseType.cTest,
              instantFeedback: true,
            ),
            fontScale: 1.0,
            onWordTap: (_) {},
            onProgressChanged: (_) {},
            onComplete: (s) => submitted = s,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Type full wrong word, submit, then type the right ending.
    await tester.enterText(find.byType(TextField), 'frischer');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ches');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    final attempt = submitted!.attempts.single;
    expect(attempt.expectedAnswer.value, 'frisches');
    expect(attempt.userAnswer.value, 'frischer');
    expect(attempt.isCorrect.value, isTrue);
    expect(attempt.attemptsCount.value, 2);

    final sessionId = await db.saveCompletedSession(
      textId: textId,
      languageCode: 'de',
      exerciseType: ExerciseType.cTest.name,
      inputMode: ClozeInputMode.typeIn.name,
      density: GapDensity.standard.name,
      cefrLevel: 'a1',
      totalItems: 1,
      correctFirstTry: submitted!.correctFirstTry,
      correctFinal: submitted!.correctFinal,
      hintsUsed: submitted!.hintsUsed,
      durationSeconds: 10,
      snapshotJson: exercise.toJsonString(),
      attempts: submitted!.attempts,
    );

    await _pumpResultsScreen(
      tester,
      db: db,
      prefs: prefs,
      sessionId: sessionId,
      packs: const {'de': _dePack},
    );

    expect(find.text('Correct: frisches'), findsOneWidget);
    expect(find.text('Your answer: frischer'), findsOneWidget);
    expect(find.text('frischer'), findsNothing);
    expect(find.text('ches'), findsOneWidget);
    expect(find.textContaining('frisfrischer'), findsNothing);
    expect(
      find.textContaining('Sie kauft fris', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining(' Brot.', findRichText: true), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'Legacy session where userAnswer matches expectedAnswer shows attempt count instead of repeating answer',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    const text =
        'Many years ago, I contracted an intimacy with a Mr. William Legrand. We walked along the beach.';
    final textId = await _seedText(
      db,
      lang: 'en',
      title: 'The Gold-Bug',
      body: text,
    );
    final tokens = UnicodeTokenizer.tokenize(text);
    final theIdx = tokens.indexWhere((t) => t.isWord && t.text == 'the');
    final exercise = ClozeExercise(
      type: ExerciseType.articles,
      inputMode: ClozeInputMode.multipleChoice,
      originalText: text,
      tokens: tokens,
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: theIdx,
          expected: 'the',
          choices: const ['the', 'a'],
          paragraphIndex: 0,
          sentenceContext: 'We walked along _____ beach.',
        ),
      ],
      wordBank: const [],
    );

    final sessionId = await db.saveCompletedSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: ExerciseType.articles.name,
      inputMode: ClozeInputMode.multipleChoice.name,
      density: GapDensity.standard.name,
      cefrLevel: 'a1',
      totalItems: 1,
      correctFirstTry: 0,
      correctFinal: 1,
      hintsUsed: 0,
      durationSeconds: 30,
      snapshotJson: exercise.toJsonString(),
      attempts: [
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: 0,
          expectedAnswer: 'the',
          userAnswer: 'the',
          isCorrect: true,
          attemptsCount: const Value(2),
        ),
      ],
    );

    await _pumpResultsScreen(
      tester,
      db: db,
      prefs: prefs,
      sessionId: sessionId,
      packs: const {'en': _enPack},
    );

    expect(find.text('Correct: the'), findsOneWidget);
    expect(find.text('Solved in 2 attempts'), findsOneWidget);
    expect(find.text('Your answer: the'), findsNothing);
    expect(
      find.textContaining('We walked along ', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining(' beach.', findRichText: true), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'WordOrderView preserves first wrong ordering and ResultsScreen shows complete original sentence',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    const originalSentence = 'Birds sing softly!';
    final textId = await _seedText(
      db,
      lang: 'en',
      title: 'Morning',
      body: originalSentence,
    );
    const exercise = WordOrderExercise(
      sentences: [
        WordOrderSentence(
          index: 0,
          originalSentence: originalSentence,
          expectedWords: ['Birds', 'sing', 'softly'],
          shuffledWords: ['sing', 'Birds', 'softly'],
        ),
      ],
    );

    ExerciseSubmission? submitted;
    await tester.pumpWidget(
      MaterialApp(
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
            onComplete: (s) => submitted = s,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Place wrong order: sing Birds softly
    await tester.tap(find.widgetWithText(ActionChip, 'sing'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'Birds'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'softly'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    // Remove all placed chips and assemble the correct order.
    await tester.tap(find.widgetWithText(InputChip, 'sing'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InputChip, 'Birds'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InputChip, 'softly'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ActionChip, 'Birds'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'sing'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'softly'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    final attempt = submitted!.attempts.single;
    expect(attempt.expectedAnswer.value, 'Birds sing softly');
    expect(attempt.userAnswer.value, 'sing Birds softly');
    expect(attempt.isCorrect.value, isTrue);
    expect(attempt.attemptsCount.value, 2);

    final sessionId = await db.saveCompletedSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: ExerciseType.wordOrder.name,
      inputMode: ClozeInputMode.wordBank.name,
      density: GapDensity.standard.name,
      cefrLevel: 'a1',
      totalItems: 1,
      correctFirstTry: submitted!.correctFirstTry,
      correctFinal: submitted!.correctFinal,
      hintsUsed: submitted!.hintsUsed,
      durationSeconds: 18,
      snapshotJson: exercise.toJsonString(),
      attempts: submitted!.attempts,
    );

    await _pumpResultsScreen(
      tester,
      db: db,
      prefs: prefs,
      sessionId: sessionId,
      packs: const {'en': _enPack},
    );

    expect(find.text('Correct: Birds sing softly'), findsOneWidget);
    expect(find.text('Your answer: sing Birds softly'), findsOneWidget);
    expect(find.textContaining('!', findRichText: true), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'SequenceOrderView marks only wrong positions with attemptsCount > 1 and preserves first wrong item',
      (tester) async {
    ExerciseSubmission? submitted;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: SequenceOrderView(
            items: const ['First item.', 'Second item.', 'Third item.'],
            shuffledOrder: const [0, 2, 1],
            itemKeyPrefix: 'seq',
            instructionText: 'Order items.',
            perfectText: 'Perfect!',
            wrongCountBuilder: (w, t) => '$w of $t wrong',
            fontScale: 1.0,
            onWordTap: (_) {},
            onProgressChanged: (_) {},
            onComplete: (s) => submitted = s,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Check initial order: pos 0 correct, pos 1 and pos 2 wrong.
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();

    // Swap pos 1 ('Third item.') down to pos 2 to fix the order.
    final downButtons = find.byIcon(Icons.keyboard_arrow_down);
    await tester.tap(downButtons.at(1));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    final attempts = submitted!.attempts;
    expect(attempts.length, 3);

    expect(attempts[0].itemIndex.value, 0);
    expect(attempts[0].isCorrect.value, isTrue);
    expect(attempts[0].attemptsCount.value, 1);

    expect(attempts[1].itemIndex.value, 1);
    expect(attempts[1].isCorrect.value, isTrue);
    expect(attempts[1].attemptsCount.value, 2);
    expect(attempts[1].expectedAnswer.value, 'Second item.');
    expect(attempts[1].userAnswer.value, 'Third item.');

    expect(attempts[2].itemIndex.value, 2);
    expect(attempts[2].isCorrect.value, isTrue);
    expect(attempts[2].attemptsCount.value, 2);
    expect(attempts[2].expectedAnswer.value, 'Third item.');
    expect(attempts[2].userAnswer.value, 'Second item.');
  });

  testWidgets(
      'Non-instant type-in cloze increments attempts when editing a wrong blank after Check',
      (tester) async {
    const text = 'I met the old captain yesterday.';
    final tokens = UnicodeTokenizer.tokenize(text);
    final theIdx = tokens.indexWhere((t) => t.isWord && t.text == 'the');
    final exercise = ClozeExercise(
      type: ExerciseType.articles,
      inputMode: ClozeInputMode.typeIn,
      originalText: text,
      tokens: tokens,
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: theIdx,
          expected: 'the',
          choices: const [],
          paragraphIndex: 0,
          sentenceContext: 'I met _____ old captain yesterday.',
        ),
      ],
      wordBank: const [],
    );

    ExerciseSubmission? submitted;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ClozeExerciseView(
            exercise: exercise,
            pack: _enPack,
            config: const ExerciseConfig(
              type: ExerciseType.articles,
              inputMode: ClozeInputMode.typeIn,
              instantFeedback: false,
            ),
            fontScale: 1.0,
            onWordTap: (_) {},
            onProgressChanged: (_) {},
            onComplete: (s) => submitted = s,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'a');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();

    // Fix the wrong answer after checking, then re-check and finish.
    await tester.enterText(find.byType(TextField), 'the');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    final attempt = submitted!.attempts.single;
    expect(attempt.isCorrect.value, isTrue);
    expect(attempt.expectedAnswer.value, 'the');
    expect(attempt.userAnswer.value, 'a');
    expect(attempt.attemptsCount.value, 2);
  });
}
