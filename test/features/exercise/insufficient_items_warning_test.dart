import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/domain/nlp/unicode_tokenizer.dart';
import 'package:gaplingo/features/exercise/presentation/cloze_exercise_view.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/features/exercise/presentation/results_screen.dart';
import 'package:gaplingo/features/reader/presentation/reader_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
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
  wordlists: {
    'articles': {'the', 'a', 'an'},
    'prepositions': {'on', 'in', 'near', 'to', 'at', 'under'},
  },
  sources: [],
);

Future<int> _seedText(
  AppDatabase db, {
  required String title,
  required String body,
  int? paragraphsPerPart,
}) async {
  await db.upsertLanguage(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
  );
  return db.into(db.texts).insert(
        TextsCompanion.insert(
          languageCode: 'en',
          title: title,
          body: body,
          cefrLevel: 'a1',
          wordCount: UnicodeTokenizer.countWords(body),
          sourceType: 'user',
          sourceName: 'Test Source',
          license: 'CC0 1.0',
          defaultParagraphsPerPart: Value(paragraphsPerPart),
        ),
      );
}

Future<void> _pumpStandaloneRunner(
  WidgetTester tester, {
  required AppDatabase db,
  required SharedPreferences prefs,
  required int textId,
  required ExerciseConfig config,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        languagePacksProvider.overrideWith((ref) async => const {'en': _enPack}),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: ExerciseRunnerScreen(
          key: ValueKey('runner-$textId-${config.type.name}-${config.partIndex}'),
          textId: textId,
          config: config,
        ),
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
      'Multi-part text with no articles in Part 2 shows warning, stays readable, saves no session, and continues to Part 3',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    const body = 'The cat sleeps quietly on the warm rug.\n\n'
        'Birds fly high across silent mountains.\n\n'
        'A bright sun shines on the green garden.';
    final textId = await _seedText(
      db,
      title: 'Three Part Story',
      body: body,
      paragraphsPerPart: 1,
    );

    await _pumpStandaloneRunner(
      tester,
      db: db,
      prefs: prefs,
      textId: textId,
      config: const ExerciseConfig(
        type: ExerciseType.articles,
        partIndex: 1,
      ),
    );

    expect(find.textContaining('ExerciseGenerationException'), findsNothing);
    expect(
      find.text(
        'Not enough matching items in this part for Article Gap Fill.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'You can continue reading this part below and practice other parts of the text.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Birds fly high', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Part 2 of 3'), findsOneWidget);
    expect(find.text('Continue to Part 3 of 3'), findsOneWidget);
    expect(await db.getAllSessions(), isEmpty);

    await tester.tap(find.text('Continue to Part 3 of 3'));
    await tester.pumpAndSettle();

    expect(find.byType(ClozeExerciseView), findsOneWidget);
    expect(find.textContaining('0 / 2'), findsOneWidget);
    expect(find.text('Hint'), findsOneWidget);
    expect(
      find.text(
        'Not enough matching items in this part for Article Gap Fill.',
      ),
      findsNothing,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'Warning part exits directly without confirmation dialog and switches to earlier eligible part via chip',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    const body = 'Birds sit on trees in spring.\n\n'
        'Clouds drift slowly.\n\n'
        'Rain falls near rivers.';
    final textId = await _seedText(
      db,
      title: 'Seasons',
      body: body,
      paragraphsPerPart: 1,
    );

    final router = GoRouter(
      initialLocation: '/library',
      routes: [
        GoRoute(
          path: '/library',
          builder: (_, _) => const Scaffold(body: Text('Library Home')),
        ),
        GoRoute(
          path: '/exercise/:textId',
          builder: (_, state) => ExerciseRunnerScreen(
            textId: int.parse(state.pathParameters['textId']!),
            config: state.extra! as ExerciseConfig,
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider
              .overrideWith((ref) async => const {'en': _enPack}),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    router.push(
      '/exercise/$textId',
      extra: const ExerciseConfig(
        type: ExerciseType.prepositions,
        partIndex: 1,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Not enough matching items in this part for Preposition Gap Fill.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Leave exercise?'), findsNothing);
    expect(find.text('Library Home'), findsOneWidget);

    router.push(
      '/exercise/$textId',
      extra: const ExerciseConfig(
        type: ExerciseType.prepositions,
        partIndex: 1,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, '1'));
    await tester.pumpAndSettle();

    expect(find.byType(ClozeExerciseView), findsOneWidget);
    expect(
      find.text(
        'Not enough matching items in this part for Preposition Gap Fill.',
      ),
      findsNothing,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    router.dispose();
    await db.close();
  });

  testWidgets(
      'Single-part text shows localized warning for Missing Words and Paragraph Sequence without part bar',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    final shortId = await _seedText(
      db,
      title: 'Tiny Note',
      body: 'Hi ok.',
    );

    await _pumpStandaloneRunner(
      tester,
      db: db,
      prefs: prefs,
      textId: shortId,
      config: const ExerciseConfig(type: ExerciseType.missingWords),
    );

    expect(find.textContaining('ExerciseGenerationException'), findsNothing);
    expect(
      find.text('Not enough matching items in this text for Missing Words.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'You can continue reading the text below or try a different exercise.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Hi ok.', findRichText: true), findsOneWidget);
    expect(find.text('Another Exercise'), findsOneWidget);
    expect(find.text('Part 1 of 1'), findsNothing);

    final paraId = await _seedText(
      db,
      title: 'Single Paragraph',
      body: 'Just one single paragraph with enough words to read comfortably.',
    );

    await _pumpStandaloneRunner(
      tester,
      db: db,
      prefs: prefs,
      textId: paraId,
      config: const ExerciseConfig(type: ExerciseType.paragraphOrder),
    );

    expect(find.textContaining('ExerciseGenerationException'), findsNothing);
    expect(
      find.text(
        'This text needs at least 2 paragraphs for Paragraph Sequence.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'You can continue reading the text below or try a different exercise.',
      ),
      findsOneWidget,
    );
    expect(find.text('Another Exercise'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'ResultsScreen continues into warning Part 2 and then onto interactive Part 3',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    const body = 'The dog ran fast.\n\n'
        'Quiet winds blew past tall trees.\n\n'
        'A fox jumped over the fence.';
    final textId = await _seedText(
      db,
      title: 'Forest Run',
      body: body,
      paragraphsPerPart: 1,
    );

    final sessionId = await db.saveCompletedSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: ExerciseType.articles.name,
      inputMode: ClozeInputMode.multipleChoice.name,
      density: GapDensity.standard.name,
      cefrLevel: 'a1',
      totalItems: 1,
      correctFirstTry: 1,
      correctFinal: 1,
      hintsUsed: 0,
      durationSeconds: 10,
      snapshotJson: '{"partIndex":0,"partCount":3}',
      attempts: [
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: 0,
          expectedAnswer: 'The',
          userAnswer: 'The',
          isCorrect: true,
        ),
      ],
    );

    final router = GoRouter(
      initialLocation: '/results/$sessionId',
      routes: [
        GoRoute(
          path: '/results/:sessionId',
          builder: (_, state) => ResultsScreen(
            sessionId: int.parse(state.pathParameters['sessionId']!),
          ),
        ),
        GoRoute(
          path: '/exercise/:textId',
          builder: (_, state) => ExerciseRunnerScreen(
            textId: int.parse(state.pathParameters['textId']!),
            config: state.extra! as ExerciseConfig,
          ),
        ),
        GoRoute(
          path: '/reader/:textId',
          builder: (_, state) => ReaderScreen(
            textId: int.parse(state.pathParameters['textId']!),
            initialPartIndex:
                int.tryParse(state.uri.queryParameters['part'] ?? '') ?? 0,
          ),
        ),
        GoRoute(
          path: '/library',
          builder: (_, _) => const Scaffold(body: Text('Library Home')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider
              .overrideWith((ref) async => const {'en': _enPack}),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue to Part 2 of 3'));
    await tester.pumpAndSettle();

    expect(find.textContaining('ExerciseGenerationException'), findsNothing);
    expect(
      find.text(
        'Not enough matching items in this part for Article Gap Fill.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Quiet winds blew', findRichText: true),
      findsOneWidget,
    );

    await tester.tap(find.text('Continue to Part 3 of 3'));
    await tester.pumpAndSettle();

    expect(find.byType(ClozeExerciseView), findsOneWidget);
    expect(find.textContaining('0 / 2'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    router.dispose();
    await db.close();
  });
}
