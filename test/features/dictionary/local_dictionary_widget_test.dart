import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/engines/vocab_practice_engine.dart';
import 'package:gaplingo/features/dictionary/data/pronunciation_player.dart';
import 'package:gaplingo/features/dictionary/presentation/dictionary_screen.dart';
import 'package:gaplingo/features/dictionary/presentation/vocab_practice_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopPronunciationPlayer implements PronunciationPlayer {
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get playingStream => _controller.stream;

  @override
  Future<bool> play(List<String> candidateUrls) async => true;

  @override
  Future<void> stop() async {
    if (!_controller.isClosed) _controller.add(false);
  }

  @override
  void dispose() {
    unawaited(_controller.close());
  }
}

Widget _wrapApp({
  required SharedPreferences prefs,
  required AppDatabase db,
  required Widget home,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      languagePacksProvider.overrideWith((ref) async => const {}),
      pronunciationPlayerProvider.overrideWith((ref) {
        final p = _NoopPronunciationPlayer();
        ref.onDispose(p.dispose);
        return p;
      }),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: home,
    ),
  );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('DictionaryScreen supports empty state, manual add, search, filter, detail, edit, and delete',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      _wrapApp(prefs: prefs, db: db, home: const DictionaryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('No saved words yet'), findsOneWidget);

    // Add a manual word via FAB.
    await tester.tap(find.text('Add Word'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Word or phrase'),
      'meadow',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Definition'),
      'A field of grass.',
    );
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Personal note or translation (optional)',
      ),
      'Wiese',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('meadow'), findsOneWidget);
    expect(find.text('A field of grass.'), findsOneWidget);
    expect(find.text('Wiese'), findsOneWidget);

    // Add a second word directly in DB and test search + favorites filter.
    final id2 = await db.upsertManualDictionaryWord(
      languageCode: 'en',
      headword: 'river',
      primaryDefinition: 'A flowing stream of water.',
    );
    await db.toggleDictionaryWordFavorite(id2);
    await tester.pumpAndSettle();

    expect(find.text('river'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('river'), findsOneWidget);
    expect(find.text('meadow'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'meadow');
    await tester.pumpAndSettle();
    expect(find.text('A field of grass.'), findsOneWidget);
    expect(find.text('river'), findsNothing);

    // Open offline detail sheet, edit, then delete.
    await tester.tap(find.text('A field of grass.'));
    await tester.pumpAndSettle();
    expect(find.text('Personal note'), findsOneWidget);
    expect(find.text('Wiese'), findsWidgets);

    await tester.tap(find.byTooltip('Edit word'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Personal note or translation (optional)',
      ),
      'Blumenwiese',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Blumenwiese'), findsWidgets);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(
      await db.getDictionaryWordByKey(
        languageCode: 'en',
        normalizedWord: 'meadow',
      ),
      isNull,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('VocabPracticeScreen completes Flashcards session and persists SM-2 state',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    final id = await db.upsertManualDictionaryWord(
      languageCode: 'en',
      headword: 'lantern',
      primaryDefinition: 'A portable lamp.',
      personalNote: 'Laterne',
    );

    await tester.pumpWidget(
      _wrapApp(
        prefs: prefs,
        db: db,
        home: const VocabPracticeScreen(
          config: VocabPracticeConfig(
            languageCode: 'en',
            mode: VocabPracticeMode.flashcards,
            scope: VocabPracticeScope.allWords,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('lantern'), findsOneWidget);
    await tester.tap(find.text('Show Answer'));
    await tester.pumpAndSettle();

    expect(find.text('A portable lamp.'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);

    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();

    expect(find.text('Session Complete'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    final updated = await db.getDictionaryWordById(id);
    expect(updated!.repetitions, 1);
    expect(updated.intervalDays, 1);
    expect(updated.correctCount, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('VocabPracticeScreen completes Multiple Choice and Type-in Recall modes',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    final id1 = await db.upsertManualDictionaryWord(
      languageCode: 'en',
      headword: 'cat',
      primaryDefinition: 'A small feline.',
      contextSentence: 'The cat slept on the chair.',
    );
    await db.upsertManualDictionaryWord(
      languageCode: 'en',
      headword: 'dog',
      primaryDefinition: 'A loyal canine.',
    );

    // Multiple Choice
    await tester.pumpWidget(
      _wrapApp(
        prefs: prefs,
        db: db,
        home: const VocabPracticeScreen(
          config: VocabPracticeConfig(
            languageCode: 'en',
            mode: VocabPracticeMode.multipleChoice,
            direction: VocabPracticeDirection.wordToDefinition,
            scope: VocabPracticeScope.allWords,
            fixedWordIds: [1],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('cat'), findsOneWidget);
    await tester.tap(find.text('A small feline.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Session Complete'), findsOneWidget);

    final afterMc = await db.getDictionaryWordById(id1);
    expect(afterMc!.correctCount, 1);

    // Type-in Recall with Hint
    await tester.pumpWidget(
      _wrapApp(
        prefs: prefs,
        db: db,
        home: VocabPracticeScreen(
          key: const ValueKey('typeIn'),
          config: VocabPracticeConfig(
            languageCode: 'en',
            mode: VocabPracticeMode.typeIn,
            scope: VocabPracticeScope.allWords,
            fixedWordIds: [id1],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A small feline.'), findsOneWidget);
    expect(find.textContaining('The ____ slept'), findsOneWidget);

    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(find.text('c__'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'cat');
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Session Complete'), findsOneWidget);

    final afterType = await db.getDictionaryWordById(id1);
    expect(afterType!.correctCount, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('EditWordSheet rejects duplicate headword in add mode and LocalWordDetailSheet hides non-HTTP sourceUrl',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    await db.saveDictionaryWordFromWiktionary(
      languageCode: 'en',
      headword: 'river',
      primaryDefinition: 'A flowing stream of water.',
      sourceUrl: 'javascript:alert(1)',
      contextSentence: 'The river ran past the mill.',
    );

    await tester.pumpWidget(
      _wrapApp(prefs: prefs, db: db, home: const DictionaryScreen()),
    );
    await tester.pumpAndSettle();

    // Open detail sheet and confirm unsafe sourceUrl button is suppressed while contextSentence renders.
    await tester.tap(find.text('river'));
    await tester.pumpAndSettle();
    expect(find.text('Open on Wiktionary'), findsNothing);
    expect(find.text('“The river ran past the mill.”'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Adding an existing word reports a duplicate error instead of overwriting.
    await tester.tap(find.text('Add Word'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Word or phrase'),
      'River',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Definition'),
      'Overwrite attempt',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Another saved entry already uses this word.'),
      findsOneWidget,
    );
    final preserved = await db.getDictionaryWordByKey(
      languageCode: 'en',
      normalizedWord: 'river',
    );
    expect(preserved!.primaryDefinition, 'A flowing stream of water.');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
