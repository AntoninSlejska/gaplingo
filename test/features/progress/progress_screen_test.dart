import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/exercise_progress.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/features/progress/presentation/progress_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<({AppDatabase db, SharedPreferences prefs})> _seedProgressData() async {
  SharedPreferences.setMockInitialValues({
    'has_completed_onboarding': true,
    'ui_locale_code': 'en',
    'target_language_code': 'en',
  });
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());

  await db.upsertLanguage(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
  );
  final textId = await db.insertUserText(
    languageCode: 'en',
    title: 'Sample Reading Text',
    body: 'This is a sample paragraph used to verify progress statistics.',
    cefrLevel: 'b1',
    wordCount: 10,
  );
  await db.saveCompletedSession(
    textId: textId,
    languageCode: 'en',
    exerciseType: 'prepositions',
    inputMode: 'tap',
    density: 'normal',
    cefrLevel: 'b1',
    totalItems: 4,
    correctFirstTry: 3,
    correctFinal: 4,
    hintsUsed: 0,
    durationSeconds: 30,
    snapshotJson: '{}',
    attempts: const [],
  );

  return (db: db, prefs: prefs);
}

Widget _buildTestApp({
  required AppDatabase db,
  required SharedPreferences prefs,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
    ],
    child: MaterialApp(
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: child!,
      ),
      home: const ProgressScreen(),
    ),
  );
}

List<Rect> _kpiCardRects(WidgetTester tester) {
  const labels = [
    'Tests Completed',
    'Avg Accuracy',
    'Day Streak',
    'Texts Practiced',
  ];
  return [
    for (final label in labels)
      tester.getRect(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(Card),
        ),
      ),
  ];
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('KPI cards sit in a compact single row on desktop and tablet',
      (tester) async {
    final seeded = await _seedProgressData();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    try {
      for (final viewport in const [Size(1280, 900), Size(768, 1024)]) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(_buildTestApp(db: seeded.db, prefs: seeded.prefs));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        final rects = _kpiCardRects(tester);
        final expectedTop = rects.first.top;
        final expectedHeight = rects.first.height;

        for (var i = 0; i < rects.length; i++) {
          expect(rects[i].top, closeTo(expectedTop, 0.1));
          expect(rects[i].height, closeTo(expectedHeight, 0.1));
          expect(rects[i].height, lessThanOrEqualTo(140));
          if (i > 0) {
            expect(rects[i].left, greaterThan(rects[i - 1].right));
          }
        }
      }
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await seeded.db.close();
    }
  });

  testWidgets('KPI cards render as a compact 2x2 grid on phone',
      (tester) async {
    final seeded = await _seedProgressData();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    try {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_buildTestApp(db: seeded.db, prefs: seeded.prefs));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final rects = _kpiCardRects(tester);
      expect(rects[0].top, closeTo(rects[1].top, 0.1));
      expect(rects[2].top, closeTo(rects[3].top, 0.1));
      expect(rects[2].top, greaterThan(rects[0].bottom));
      expect(rects[1].left, greaterThan(rects[0].right));
      expect(rects[3].left, greaterThan(rects[2].right));

      for (final rect in rects) {
        expect(rect.height, lessThanOrEqualTo(140));
      }
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await seeded.db.close();
    }
  });

  testWidgets('KPI cards handle large accessibility text scaling without overflow',
      (tester) async {
    final seeded = await _seedProgressData();
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    try {
      for (final viewport in const [
        Size(600, 800),
        Size(390, 844),
        Size(320, 640),
      ]) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          _buildTestApp(
            db: seeded.db,
            prefs: seeded.prefs,
            textScaler: const TextScaler.linear(1.5),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        for (final label in const [
          'Tests Completed',
          'Avg Accuracy',
          'Day Streak',
          'Texts Practiced',
        ]) {
          final finder = find.text(label);
          expect(finder, findsOneWidget);
          final paragraph = tester.renderObject<RenderParagraph>(finder);
          expect(paragraph.didExceedMaxLines, isFalse);
        }
        if (viewport.width <= 600) {
          final rects = _kpiCardRects(tester);
          expect(rects[0].top, closeTo(rects[1].top, 0.1));
          expect(rects[2].top, greaterThan(rects[0].bottom));
        }
      }
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await seeded.db.close();
    }
  });

  testWidgets(
      'Shows In Progress section when zero completed sessions exist and supports continue and discard',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    await db.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    final textId = await db.insertUserText(
      languageCode: 'en',
      title: 'Unfinished Story',
      body: 'First paragraph.\n\nSecond paragraph.',
      cefrLevel: 'a2',
      wordCount: 4,
    );
    const payload = ParagraphOrderExercise(
      originalParagraphs: ['First paragraph.', 'Second paragraph.'],
      shuffledOrder: [1, 0],
    );
    final sessionId = await db.saveInProgressSession(
      textId: textId,
      languageCode: 'en',
      exerciseType: 'paragraphOrder',
      inputMode: 'multipleChoice',
      density: 'standard',
      cefrLevel: 'a2',
      totalItems: 2,
      correctFirstTry: 0,
      correctFinal: 0,
      hintsUsed: 0,
      durationSeconds: 15,
      snapshotJson: ExerciseSessionSnapshot.encode(
        payload: payload,
        partIndex: 0,
        partCount: 1,
        config: const ExerciseConfig(type: ExerciseType.paragraphOrder),
        originalViewed: false,
        doneCount: 1,
      ),
    );

    String? navigatedLocation;
    int? resumedId;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const ProgressScreen(),
        ),
        GoRoute(
          path: '/exercise/:textId',
          builder: (_, state) {
            navigatedLocation = state.uri.toString();
            resumedId = int.tryParse(state.uri.queryParameters['sessionId'] ?? '');
            return ExerciseRunnerScreen(
              textId: int.parse(state.pathParameters['textId']!),
              config: state.extra! as ExerciseConfig,
              resumeSessionId: resumedId,
            );
          },
        ),
      ],
    );

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Unfinished Story'), findsOneWidget);
      expect(find.textContaining('1 / 2'), findsOneWidget);
      expect(
        find.text(
          'Complete your first exercise to see statistics and history here.',
        ),
        findsNothing,
      );

      // Tap Continue -> navigates to exercise route with sessionId
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(navigatedLocation, contains('/exercise/$textId'));
      expect(navigatedLocation, contains('sessionId=$sessionId'));
      expect(resumedId, sessionId);

      // Pop back and discard the session
      router.pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(find.text('Unfinished Story'), findsNothing);
      expect(
        find.text(
          'Complete your first exercise to see statistics and history here.',
        ),
        findsOneWidget,
      );
      expect(await db.getSessionById(sessionId), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      router.dispose();
      await db.close();
    }
  });
}
