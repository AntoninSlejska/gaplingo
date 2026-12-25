import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/app.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/database/database_seeder.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_progress.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/features/library/presentation/collection_detail_screen.dart';
import 'package:gaplingo/features/progress/presentation/progress_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAssetBundle extends AssetBundle {
  @override
  Future<ByteData> load(String key) async {
    return ByteData.sublistView(File(key).readAsBytesSync());
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return File(key).readAsStringSync();
  }
}

class _SequenceRandom implements Random {
  _SequenceRandom(this._values);
  final List<int> _values;
  int _idx = 0;

  @override
  int nextInt(int max) {
    final val = _values[_idx % _values.length];
    _idx++;
    return val % max;
  }

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
      'Cloze exercise saves progress on Leave, Reader shows Continue, and finishing converts session to completed',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            languagePacksProvider.overrideWith((ref) async => packs),
            databaseSeedProvider.overrideWith((ref) async {}),
          ],
          child: const GapLingoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('A Quiet Morning in the Park'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Practice This Text'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Start Exercise'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Start Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start Exercise'));
      await tester.pumpAndSettle();

      // First tap on Hint shows a non-solving clue and switches button to Reveal
      await tester.tap(find.text('Hint'));
      await tester.pumpAndSettle();
      expect(find.text('Reveal'), findsOneWidget);

      final sessionsAfterClue = await db.getAllSessions();
      expect(sessionsAfterClue.length, 1);
      final savedId = sessionsAfterClue.single.id;
      expect(
        sessionsAfterClue.single.status,
        AppDatabase.sessionStatusInProgress,
      );
      final totalItems = sessionsAfterClue.single.totalItems;
      expect(find.textContaining('0 / $totalItems'), findsOneWidget);

      // Second tap (Reveal) solves the blank and advances progress to 1 / total
      await tester.tap(find.text('Reveal'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 / $totalItems'), findsOneWidget);

      // Leave the exercise
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();

      // Reader shows Continue Exercise and in-progress banner
      expect(find.text('Continue Exercise'), findsOneWidget);
      expect(find.textContaining('1/$totalItems'), findsOneWidget);

      // Resume from Reader -> exact same session and progress
      await tester.tap(find.text('Continue Exercise'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 / $totalItems'), findsOneWidget);

      // Finish remaining blanks with Hint -> Reveal
      for (var i = 0; i < totalItems * 2 + 4; i++) {
        final finishFinder = find.text('Finish');
        if (finishFinder.evaluate().isNotEmpty) {
          await tester.tap(finishFinder);
          await tester.pumpAndSettle();
          break;
        }
        final revealFinder = find.text('Reveal');
        if (revealFinder.evaluate().isNotEmpty) {
          await tester.tap(revealFinder);
        } else {
          await tester.tap(find.text('Hint'));
        }
        await tester.pumpAndSettle();
      }

      expect(find.text('Exercise Results'), findsOneWidget);

      final allSessionsAfter = await db.getAllSessions();
      expect(allSessionsAfter.length, 1);
      expect(allSessionsAfter.single.id, savedId);
      expect(
        allSessionsAfter.single.status,
        AppDatabase.sessionStatusCompleted,
      );
      expect(
        allSessionsAfter.where(
          (s) => s.status == AppDatabase.sessionStatusInProgress,
        ),
        isEmpty,
      );
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  testWidgets(
      'Word Order exercise resumes at sentence 2 from Progress and completes cleanly',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

    final textId = await db.insertUserText(
      languageCode: 'en',
      title: 'Word Order Resume Text',
      body: 'The cat sleeps now. The dog runs fast.',
      cefrLevel: 'a1',
      wordCount: 8,
    );

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const ProgressScreen(),
        ),
        GoRoute(
          path: '/exercise/:textId',
          builder: (_, state) => ExerciseRunnerScreen(
            textId: int.parse(state.pathParameters['textId']!),
            config: state.extra! as ExerciseConfig,
            resumeSessionId:
                int.tryParse(state.uri.queryParameters['sessionId'] ?? ''),
            forceNew: state.uri.queryParameters['fresh'] == '1',
          ),
        ),
        GoRoute(
          path: '/results/:sessionId',
          builder: (_, _) => const Scaffold(body: Text('Results View')),
        ),
      ],
    );

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            languagePacksProvider.overrideWith((ref) async => packs),
            databaseSeedProvider.overrideWith((ref) async {}),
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
        extra: const ExerciseConfig(type: ExerciseType.wordOrder),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sentence 1 of 2'), findsOneWidget);

      // Assemble sentence 1 using Hint repeatedly and tap Next
      for (var i = 0; i < 6; i++) {
        final hintBtn = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'Hint'),
        );
        if (hintBtn.onPressed == null) break;
        await tester.tap(find.text('Hint'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Sentence 2 of 2'), findsOneWidget);

      // Leave exercise
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();

      // Resume from Progress screen
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Word Order Resume Text'), findsOneWidget);
      expect(find.textContaining('1 / 2'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Sentence 2 of 2'), findsOneWidget);
      expect(find.textContaining('The cat sleeps now.'), findsOneWidget);

      // Finish sentence 2
      for (var i = 0; i < 6; i++) {
        final hintBtn = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'Hint'),
        );
        if (hintBtn.onPressed == null) break;
        await tester.tap(find.text('Hint'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();

      expect(find.text('Results View'), findsOneWidget);
      final sessions = await db.getAllSessions();
      expect(sessions.length, 1);
      expect(sessions.single.status, AppDatabase.sessionStatusCompleted);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      router.dispose();
      await db.close();
    }
  });

  testWidgets(
      'Paragraph Order preserves reordered cards and check state after leaving and resuming',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

    final textId = await db.insertUserText(
      languageCode: 'en',
      title: 'Sequence Resume Text',
      body: 'Alpha paragraph.\n\nBeta paragraph.\n\nGamma paragraph.',
      cefrLevel: 'a1',
      wordCount: 6,
    );

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Home')),
        ),
        GoRoute(
          path: '/exercise/:textId',
          builder: (_, state) => ExerciseRunnerScreen(
            textId: int.parse(state.pathParameters['textId']!),
            config: state.extra! as ExerciseConfig,
            resumeSessionId:
                int.tryParse(state.uri.queryParameters['sessionId'] ?? ''),
          ),
        ),
      ],
    );

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            languagePacksProvider.overrideWith((ref) async => packs),
            databaseSeedProvider.overrideWith((ref) async {}),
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
        extra: const ExerciseConfig(type: ExerciseType.paragraphOrder),
      );
      await tester.pumpAndSettle();

      // Swap first two paragraphs and press Check
      await tester.tap(find.byIcon(Icons.keyboard_arrow_down).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();

      final savedBefore = (await db.getAllSessions()).single;
      final progressBefore = ExerciseSessionSnapshot.parse(
        savedBefore.snapshotJson,
      ).progress! as SequenceOrderProgressSnapshot;
      expect(progressBefore.checkResults, isNotNull);
      expect(progressBefore.checkCount, 1);

      // Leave
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();

      // Resume explicitly
      router.push(
        '/exercise/$textId?sessionId=${savedBefore.id}',
        extra: const ExerciseConfig(type: ExerciseType.paragraphOrder),
      );
      await tester.pumpAndSettle();

      // Check feedback banner is immediately restored
      expect(find.textContaining('paragraphs'), findsWidgets);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      router.dispose();
      await db.close();
    }
  });

  testWidgets(
      'Collection Start Exercise resumes same exercise type without re-rolling random choice',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b1',
      'exercise_mode': 'advanced',
      'advanced_enabled_exercises': ['prepositions', 'wordOrder'],
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

    final colId = await db.saveRemoteCollection(
      languageCode: 'en',
      title: 'Random Col',
      sourceId: 'user',
      sourceName: 'Custom',
      sourceUrl: 'https://example.org/random-col',
      license: 'Private',
      chapters: const [
        (
          order: 0,
          title: 'Chapter 1',
          sourceUrl: 'https://example.org/random-col/ch1',
        ),
      ],
    );
    final ch = (await db.getChaptersForCollection(colId)).single;
    await db.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: ch.id,
      chapterOrder: 0,
      languageCode: 'en',
      title: 'Chapter 1',
      body:
          'The traveler walked under the bridge near the river in the morning. He rested beside a tree with a cup of tea.',
      cefrLevel: 'b1',
      wordCount: 23,
      sourceId: 'user',
      sourceName: 'Custom',
      sourceUrl: 'https://example.org/random-col/ch1',
      license: 'Private',
    );

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => CollectionDetailScreen(
            collectionId: colId,
            // First call picks index 1 (wordOrder); second call would pick index 0 (prepositions)
            random: _SequenceRandom([1, 0]),
          ),
        ),
        GoRoute(
          path: '/exercise/:id',
          builder: (_, state) => ExerciseRunnerScreen(
            textId: int.parse(state.pathParameters['id']!),
            config: state.extra! as ExerciseConfig,
            resumeSessionId:
                int.tryParse(state.uri.queryParameters['sessionId'] ?? ''),
          ),
        ),
      ],
    );

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            languagePacksProvider.overrideWith((ref) async => packs),
            databaseSeedProvider.overrideWith((ref) async {}),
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
      await ProviderScope.containerOf(
        tester.element(find.byType(CollectionDetailScreen)),
      ).read(languagePacksProvider.future);
      await tester.pumpAndSettle();

      // First start -> picks wordOrder
      await tester.tap(find.text('Start Exercise'));
      await tester.pumpAndSettle();
      final runner1 = tester.widget<ExerciseRunnerScreen>(
        find.byType(ExerciseRunnerScreen),
      );
      expect(runner1.config.type, ExerciseType.wordOrder);

      // Leave immediately (even with 0 answered items)
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();

      // Second start -> resumes wordOrder instead of re-rolling prepositions
      await tester.tap(find.text('Start Exercise'));
      await tester.pumpAndSettle();
      final runner2 = tester.widget<ExerciseRunnerScreen>(
        find.byType(ExerciseRunnerScreen),
      );
      expect(runner2.config.type, ExerciseType.wordOrder);
      expect(runner2.resumeSessionId, isNotNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      router.dispose();
      await db.close();
    }
  });
}
