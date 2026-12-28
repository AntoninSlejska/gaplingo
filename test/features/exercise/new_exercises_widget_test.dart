import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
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
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/dictionary/presentation/interactive_reader_text.dart';
import 'package:gaplingo/features/exercise/presentation/cloze_exercise_view.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/features/exercise/presentation/sentence_order_view.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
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

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
      'ClozeExerciseView in cTest mode shows inline prefix, accepts suffix and full word, and reports full words',
      (tester) async {
    ExerciseSubmission? submitted;
    const pack = LanguagePack(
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
    const exercise = ClozeExercise(
      type: ExerciseType.cTest,
      inputMode: ClozeInputMode.typeIn,
      originalText: 'Sie kauft frisches Brot.',
      tokens: [
        TextToken(text: 'Sie', isWord: true, start: 0, end: 3, paragraphIndex: 0),
        TextToken(text: ' ', isWord: false, start: 3, end: 4, paragraphIndex: 0),
        TextToken(text: 'kauft', isWord: true, start: 4, end: 9, paragraphIndex: 0),
        TextToken(text: ' ', isWord: false, start: 9, end: 10, paragraphIndex: 0),
        TextToken(text: 'frisches', isWord: true, start: 10, end: 18, paragraphIndex: 0),
        TextToken(text: ' ', isWord: false, start: 18, end: 19, paragraphIndex: 0),
        TextToken(text: 'Brot', isWord: true, start: 19, end: 23, paragraphIndex: 0),
        TextToken(text: '.', isWord: false, start: 23, end: 24, paragraphIndex: 0),
      ],
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: 2,
          expected: 'uft',
          choices: [],
          paragraphIndex: 0,
          sentenceContext: 'Sie ka_____ frisches Brot.',
          visiblePrefix: 'ka',
        ),
        ClozeBlank(
          index: 1,
          tokenIndex: 4,
          expected: 'ches',
          choices: [],
          paragraphIndex: 0,
          sentenceContext: 'Sie kauft fris_____ Brot.',
          visiblePrefix: 'fris',
        ),
      ],
      wordBank: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ClozeExerciseView(
            exercise: exercise,
            pack: pack,
            config: const ExerciseConfig(type: ExerciseType.cTest),
            fontScale: 1.0,
            onWordTap: (_) {},
            onProgressChanged: (_) {},
            onComplete: (s) => submitted = s,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ka'), findsWidgets);
    expect(find.text('fris'), findsWidgets);
    expect(find.text('Type missing ending...'), findsOneWidget);

    // Solve blank 1 by typing only the suffix
    await tester.enterText(find.byType(TextField), 'uft');
    await tester.pumpAndSettle();
    expect(find.text('uft'), findsWidgets);

    // Solve blank 2 by typing the full word; inline pill stores only the suffix
    await tester.enterText(find.byType(TextField), 'frisches');
    await tester.pumpAndSettle();
    expect(find.text('ches'), findsWidgets);
    expect(find.text('frisches'), findsNothing);

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    expect(submitted!.correctFirstTry, 2);
    expect(submitted!.correctFinal, 2);
    expect(submitted!.attempts[0].expectedAnswer.value, 'kauft');
    expect(submitted!.attempts[0].userAnswer.value, 'kauft');
    expect(submitted!.attempts[1].expectedAnswer.value, 'frisches');
    expect(submitted!.attempts[1].userAnswer.value, 'frisches');
  });

  testWidgets(
      'SentenceOrderView renders cards, invokes onWordTap, validates order, and submits results',
      (tester) async {
    final tapped = <String>[];
    ExerciseSubmission? submitted;

    const exercise = SentenceOrderExercise(
      originalSentences: ['Sunshine warms.', 'Breezes blow gently.'],
      shuffledOrder: [1, 0],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: SentenceOrderView(
            exercise: exercise,
            fontScale: 1.0,
            onWordTap: tapped.add,
            onProgressChanged: (_) {},
            onComplete: (s) => submitted = s,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.drag_handle), findsNWidgets(2));
    expect(
      find.text('Drag sentences or use arrows to put them in the right order.'),
      findsOneWidget,
    );

    // Tap first word in first displayed card ("Breezes")
    final richFinder = find.descendant(
      of: find.byType(InteractiveReaderText).first,
      matching: find.byType(RichText),
    );
    final paragraph = tester.renderObject<RenderParagraph>(richFinder);
    final topLeft = tester.getTopLeft(richFinder);
    final box = paragraph
        .getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 7))
        .first;
    await tester.tapAt(topLeft + Offset(box.left + 8, box.top + 6));
    await tester.pump();
    expect(tapped, ['Breezes']);

    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2 sentences are out of place.'), findsOneWidget);

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(submitted, isNotNull);
    expect(submitted!.attempts.length, 2);
  });

  testWidgets(
      'Reader Study Highlight supports Conjunctions & Auxiliaries and Exercise Picker disables Sentence Sequence on single-sentence text',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
      'exercise_mode': 'advanced',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

    await db.into(db.texts).insert(
          TextsCompanion.insert(
            languageCode: 'en',
            title: 'One Short Sentence',
            body: 'The cat was sleeping because it had played.',
            cefrLevel: 'a1',
            wordCount: 8,
            sourceType: 'user',
            sourceName: 'Test',
            license: 'CC0 1.0',
          ),
        );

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

    await tester.tap(find.text('One Short Sentence'));
    await tester.pumpAndSettle();

    // Study Highlight bar includes Conjunctions and Auxiliaries
    await tester.ensureVisible(find.text('Conjunctions'));
    await tester.tap(find.text('Conjunctions'));
    await tester.pumpAndSettle();
    expect(find.text('Test Highlighted Words'), findsOneWidget);

    await tester.ensureVisible(find.text('Auxiliaries'));
    await tester.tap(find.text('Auxiliaries'));
    await tester.pumpAndSettle();
    expect(find.text('Test Highlighted Words'), findsOneWidget);

    // Open Exercise Picker and verify all 9 exercise types appear
    await tester.tap(find.text('Practice This Text'));
    await tester.pumpAndSettle();

    final pickerScrollable = find
        .descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.byType(Scrollable),
        )
        .first;

    for (final title in [
      'Article Gap Fill',
      'Preposition Gap Fill',
      'Conjunctions & Connectors',
      'Auxiliary & Modal Verbs',
      'Missing Words',
      'C-Test (Word Endings)',
      'Paragraph Sequence',
      'Sentence Sequence',
      'Word Order',
    ]) {
      await tester.scrollUntilVisible(
        find.text(title),
        120,
        scrollable: pickerScrollable,
      );
      expect(find.text(title), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.text('Sentence Sequence'),
      120,
      scrollable: pickerScrollable,
    );
    await tester.ensureVisible(find.text('Sentence Sequence'));
    await tester.pumpAndSettle();
    expect(find.text('Needs at least 2 sentences'), findsOneWidget);

    final sentTile = tester.widget<ListTile>(
      find.widgetWithText(ListTile, 'Sentence Sequence'),
    );
    expect(sentTile.enabled, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'Onboarding defaults to Simple mode (4 core exercises) and Advanced enables all 9',
      (tester) async {
    Future<void> runOnboardingCase({required bool chooseAdvanced}) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final bundle = _TestAssetBundle();
      await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
      final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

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

      await tester.tap(find.byKey(const Key('onboarding_target_language_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English (EN)').last);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byType(SegmentedButton<ExerciseMode>),
        150,
      );
      await tester.ensureVisible(find.byType(SegmentedButton<ExerciseMode>));
      await tester.pumpAndSettle();

      final modeSegmented = tester.widget<SegmentedButton<ExerciseMode>>(
        find.byType(SegmentedButton<ExerciseMode>),
      );
      expect(modeSegmented.selected, {ExerciseMode.simple});

      if (chooseAdvanced) {
        await tester.ensureVisible(find.text('Advanced'));
        await tester.tap(find.text('Advanced'));
        await tester.pumpAndSettle();
      }

      await tester.scrollUntilVisible(find.text('Start Learning'), 150);
      await tester.ensureVisible(find.text('Start Learning'));
      await tester.tap(find.text('Start Learning'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('A Quiet Morning in the Park'));
      await tester.pumpAndSettle();

      if (chooseAdvanced) {
        expect(find.text('Articles'), findsOneWidget);
        expect(find.text('Prepositions'), findsOneWidget);
        expect(find.text('Conjunctions'), findsOneWidget);
        expect(find.text('Auxiliaries'), findsOneWidget);
      } else {
        expect(find.text('Articles'), findsOneWidget);
        expect(find.text('Prepositions'), findsOneWidget);
        expect(find.text('Conjunctions'), findsNothing);
        expect(find.text('Auxiliaries'), findsNothing);
      }

      await tester.tap(find.text('Practice This Text'));
      await tester.pumpAndSettle();

      final pickerScrollable = find
          .descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(Scrollable),
          )
          .first;

      if (chooseAdvanced) {
        for (final title in [
          'Article Gap Fill',
          'Preposition Gap Fill',
          'Conjunctions & Connectors',
          'Auxiliary & Modal Verbs',
          'Missing Words',
          'C-Test (Word Endings)',
          'Paragraph Sequence',
          'Sentence Sequence',
          'Word Order',
        ]) {
          await tester.scrollUntilVisible(
            find.text(title),
            120,
            scrollable: pickerScrollable,
          );
          expect(find.text(title), findsOneWidget);
        }
      } else {
        expect(find.text('Article Gap Fill'), findsOneWidget);
        expect(find.text('Preposition Gap Fill'), findsOneWidget);
        expect(find.text('Missing Words'), findsOneWidget);
        expect(find.text('Word Order'), findsOneWidget);
        expect(find.text('Conjunctions & Connectors'), findsNothing);
        expect(find.text('Auxiliary & Modal Verbs'), findsNothing);
        expect(find.text('C-Test (Word Endings)'), findsNothing);
        expect(find.text('Paragraph Sequence'), findsNothing);
        expect(find.text('Sentence Sequence'), findsNothing);
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }

    await runOnboardingCase(chooseAdvanced: false);
    await runOnboardingCase(chooseAdvanced: true);
  });

  testWidgets(
      'Settings switches between Simple and Advanced, enforces at least one exercise, and preserves Advanced selection',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'a1',
      'exercise_mode': 'simple',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);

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

    // Open Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Exercise Mode'), 200);
    await tester.ensureVisible(find.text('Advanced'));
    await tester.pumpAndSettle();

    // In Simple mode, per-exercise switches are hidden
    expect(find.text('Available Exercises'), findsNothing);

    // Switch to Advanced mode -> 9 switches appear
    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();
    expect(find.text('Available Exercises'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNWidgets(9));

    // Disable all except Word Order (verifying the last switch cannot be disabled)
    for (final title in [
      'Article Gap Fill',
      'Preposition Gap Fill',
      'Conjunctions & Connectors',
      'Auxiliary & Modal Verbs',
      'Missing Words',
      'C-Test (Word Endings)',
      'Paragraph Sequence',
      'Sentence Sequence',
    ]) {
      final tileFinder = find.widgetWithText(SwitchListTile, title);
      await tester.scrollUntilVisible(tileFinder, 150);
      await tester.ensureVisible(tileFinder);
      await tester.pumpAndSettle();
      await tester.tap(tileFinder);
      await tester.pumpAndSettle();
    }

    final wordOrderTileFinder = find.widgetWithText(SwitchListTile, 'Word Order');
    await tester.scrollUntilVisible(wordOrderTileFinder, 150);
    await tester.ensureVisible(wordOrderTileFinder);
    await tester.pumpAndSettle();
    final lastSwitch = tester.widget<SwitchListTile>(wordOrderTileFinder);
    expect(lastSwitch.value, isTrue);
    expect(lastSwitch.onChanged, isNull);

    // Switch back to Library -> Reader: Study Highlight bar is hidden and only Word Order is in Picker
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A Quiet Morning in the Park'));
    await tester.pumpAndSettle();
    expect(find.text('Study Highlight:'), findsNothing);

    await tester.tap(find.text('Practice This Text'));
    await tester.pumpAndSettle();
    expect(find.text('Word Order'), findsOneWidget);
    expect(find.text('Article Gap Fill'), findsNothing);
    expect(find.text('Preposition Gap Fill'), findsNothing);

    // Dismiss picker and go back to Settings -> toggle Simple, then back to Advanced
    Navigator.of(tester.element(find.text('Choose Exercise'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Exercise Mode'), 200);
    await tester.ensureVisible(find.text('Simple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simple'));
    await tester.pumpAndSettle();
    expect(find.text('Available Exercises'), findsNothing);

    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();
    final preservedWordOrder = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Word Order'),
    );
    expect(preservedWordOrder.value, isTrue);
    expect(preservedWordOrder.onChanged, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
