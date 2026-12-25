import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/router/app_router.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/features/settings/data/app_release_service.dart';
import 'package:gaplingo/features/tutorial/domain/tutorial_content.dart';
import 'package:gaplingo/features/tutorial/presentation/tutorial_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({ProviderContainer container, AppDatabase db})> pumpRouterApp(
    WidgetTester tester, {
    required Map<String, Object> initialPrefs,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues(initialPrefs);
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        languagePacksProvider.overrideWith((ref) async => const {}),
        isPlayStoreBuildProvider.overrideWithValue(true),
        currentAppVersionProvider.overrideWithValue('v1.0.0-test'),
      ],
    );

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      container.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final uiLocale = ref.watch(
              appPreferencesProvider.select((s) => s.uiLocale),
            );
            final router = ref.watch(routerProvider);
            return MaterialApp.router(
              theme: theme ?? AppTheme.light(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              locale: uiLocale,
              routerConfig: router,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (container: container, db: db);
  }

  Future<void> tapNext(WidgetTester tester, {int times = 1}) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
  }

  group('Tutorial navigation flows', () {
    testWidgets(
      'intro slide and Step 2 show app overview, real menu items, and exclude removed Reader slide',
      (tester) async {
        await pumpRouterApp(
          tester,
          initialPrefs: {
            'has_completed_onboarding': false,
            'ui_locale_code': 'en',
            'target_language_code': 'de',
          },
        );

        final tutorialBtn = find.text('Interactive Tutorial');
        await tester.ensureVisible(tutorialBtn);
        await tester.tap(tutorialBtn);
        await tester.pumpAndSettle();

        expect(find.text('Step 1 of 6'), findsOneWidget);
        expect(find.text('Welcome to GapLingo'), findsOneWidget);
        expect(find.textContaining('Works offline'), findsOneWidget);

        await tapNext(tester);
        expect(find.text('Step 2 of 6'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Library'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Discover'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Dictionary'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Progress'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Settings'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Practice'), findsNothing);

        await tester.tap(find.widgetWithText(ChoiceChip, 'Progress'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('exercise accuracy, completed sessions'),
          findsOneWidget,
        );

        await tester.tap(find.widgetWithText(ChoiceChip, 'Settings'));
        await tester.pumpAndSettle();
        expect(find.textContaining('JSON backups'), findsOneWidget);

        // Verify removed Reader slide never appears across the 6 steps.
        for (var step = 2; step <= 6; step++) {
          expect(find.text('Step $step of 6'), findsOneWidget);
          expect(
            find.text('Read with highlights and definitions'),
            findsNothing,
          );
          if (step < 6) {
            await tapNext(tester);
          }
        }
      },
    );

    testWidgets(
      'opens from Onboarding with selected target language and Skip preserves state',
      (tester) async {
        final ctx = await pumpRouterApp(
          tester,
          initialPrefs: {
            'has_completed_onboarding': false,
            'ui_locale_code': 'en',
            'target_language_code': 'de',
          },
        );

        await tester.tap(find.text('English (EN)'));
        await tester.pumpAndSettle();

        final tutorialBtn = find.text('Interactive Tutorial');
        await tester.ensureVisible(tutorialBtn);
        await tester.tap(tutorialBtn);
        await tester.pumpAndSettle();

        expect(find.byType(TutorialScreen), findsOneWidget);
        expect(find.text('Step 1 of 6'), findsOneWidget);

        await tapNext(tester, times: 3);
        expect(find.text('Step 4 of 6'), findsOneWidget);
        expect(find.textContaining('umbrella'), findsOneWidget);

        await tapNext(tester);
        expect(find.text('Step 5 of 6'), findsOneWidget);
        expect(find.text('fox'), findsOneWidget);
        expect(find.text('Fuchs'), findsNothing);

        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();

        expect(find.byType(TutorialScreen), findsNothing);
        expect(
          ctx.container.read(appPreferencesProvider).hasCompletedOnboarding,
          isFalse,
        );
        final enSegment = tester.widget<SegmentedButton<String>>(
          find.byWidgetPredicate(
            (w) =>
                w is SegmentedButton<String> &&
                w.segments.any((s) => s.value == 'de') &&
                w.segments.any((s) => s.value == 'en') &&
                w.segments.any(
                  (s) =>
                      s.label is Text &&
                      (s.label as Text).data == 'English (EN)',
                ),
          ),
        );
        expect(enSegment.selected, {'en'});
      },
    );

    testWidgets(
      'final step from Onboarding completes setup with draft choices and opens Library',
      (tester) async {
        final ctx = await pumpRouterApp(
          tester,
          initialPrefs: {
            'has_completed_onboarding': false,
            'ui_locale_code': 'en',
            'target_language_code': 'de',
            'preferred_cefr_level': 'b1',
          },
        );

        await tester.tap(find.text('B2'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Advanced'));
        await tester.pumpAndSettle();

        final tutorialBtn = find.text('Interactive Tutorial');
        await tester.ensureVisible(tutorialBtn);
        await tester.tap(tutorialBtn);
        await tester.pumpAndSettle();

        await tapNext(tester, times: 5);
        expect(find.text('Step 6 of 6'), findsOneWidget);
        expect(find.text('Back to Setup'), findsOneWidget);
        expect(find.text('Start Learning'), findsOneWidget);

        await tester.tap(find.text('Start Learning'));
        await tester.pumpAndSettle();

        final prefs = ctx.container.read(appPreferencesProvider);
        expect(prefs.hasCompletedOnboarding, isTrue);
        expect(prefs.targetLanguageCode, 'de');
        expect(prefs.preferredCefrLevel, 'b2');
        expect(prefs.exerciseMode, ExerciseMode.advanced);
        expect(
          ctx.container
              .read(routerProvider)
              .routerDelegate
              .currentConfiguration
              .uri
              .path,
          '/library',
        );
      },
    );

    testWidgets(
      'opens from Settings and Done returns cleanly to Settings',
      (tester) async {
        final ctx = await pumpRouterApp(
          tester,
          initialPrefs: {
            'has_completed_onboarding': true,
            'ui_locale_code': 'en',
            'target_language_code': 'en',
          },
        );

        ctx.container.read(routerProvider).go('/settings');
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Interactive Tutorial'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Interactive Tutorial'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Interactive Tutorial'));
        await tester.pumpAndSettle();

        expect(find.byType(TutorialScreen), findsOneWidget);

        await tapNext(tester, times: 5);
        expect(find.text('Step 6 of 6'), findsOneWidget);
        expect(find.text('Done'), findsOneWidget);
        expect(find.text('Start Learning'), findsNothing);

        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();

        expect(
          ctx.container
              .read(routerProvider)
              .routerDelegate
              .currentConfiguration
              .uri
              .path,
          '/settings',
        );
        expect(await ctx.db.select(ctx.db.dictionaryWords).get(), isEmpty);
      },
    );
  });

  group('Tutorial interactive demos', () {
    testWidgets(
      'cloze demo and flashcard flow work without DB writes',
      (tester) async {
        final ctx = await pumpRouterApp(
          tester,
          initialPrefs: {
            'has_completed_onboarding': false,
            'ui_locale_code': 'en',
            'target_language_code': 'de',
          },
        );

        final tutorialBtn = find.text('Interactive Tutorial');
        await tester.ensureVisible(tutorialBtn);
        await tester.tap(tutorialBtn);
        await tester.pumpAndSettle();

        // Step 4: Mini cloze demo
        await tapNext(tester, times: 3);
        expect(find.text('Step 4 of 6'), findsOneWidget);

        // Wrong answer first
        await tester.tap(find.text('Der'));
        await tester.pumpAndSettle();
        expect(find.text('Try another option or tap Hint.'), findsOneWidget);

        // Hint button
        await tester.tap(find.text('Hint'));
        await tester.pumpAndSettle();
        expect(find.textContaining('D...'), findsWidgets);

        // Toggle Original sentence
        await tester.tap(find.text('Original'));
        await tester.pumpAndSettle();
        expect(
          find.text('Die kleine Katze schläft auf dem warmen Sofa.'),
          findsOneWidget,
        );

        // Answer both blanks correctly
        await tester.tap(find.text('Die'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('auf'));
        await tester.pumpAndSettle();
        expect(find.text('All gaps solved.'), findsOneWidget);

        // Reset demo
        await tester.tap(find.text('Reset'));
        await tester.pumpAndSettle();
        expect(find.text('All gaps solved.'), findsNothing);

        // Step 5: Flashcard demo
        await tapNext(tester);
        expect(find.text('Step 5 of 6'), findsOneWidget);
        expect(find.text('Fuchs'), findsOneWidget);

        // Flip flashcard
        await tester.tap(find.text('Tap card to reveal answer'));
        await tester.pumpAndSettle();
        expect(find.text('Good'), findsOneWidget);

        await tester.tap(find.text('Good'));
        await tester.pumpAndSettle();
        expect(find.textContaining('1d'), findsWidgets);

        expect(await ctx.db.select(ctx.db.dictionaryWords).get(), isEmpty);
      },
    );

    testWidgets('renders German UI copy and definitions cleanly', (tester) async {
      SharedPreferences.setMockInitialValues({
        'has_completed_onboarding': true,
        'ui_locale_code': 'de',
        'target_language_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('de'),
            home: const TutorialScreen(
              args: TutorialLaunchArgs(targetLanguageCode: 'en'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Interaktives Tutorial'), findsOneWidget);
      expect(find.text('Schritt 1 von 6'), findsOneWidget);
      expect(find.text('Willkommen bei GapLingo'), findsOneWidget);

      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      expect(find.text('Schritt 2 von 6'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Fortschritt'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Einstellungen'), findsOneWidget);

      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();

      expect(find.text('Schritt 5 von 6'), findsOneWidget);
      final revealText = find.text('Karte antippen, um die Antwort zu zeigen');
      await tester.ensureVisible(revealText);
      await tester.pumpAndSettle();
      await tester.tap(revealText);
      await tester.pumpAndSettle();
      expect(find.text('Substantiv'), findsOneWidget);
      expect(find.textContaining('Rotfuchs'), findsOneWidget);
    });

    testWidgets(
      'Step 6 pre-onboarding actions wrap without overflow on narrow phone viewport',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        for (final localeCode in ['en', 'de']) {
          SharedPreferences.setMockInitialValues({
            'has_completed_onboarding': false,
            'ui_locale_code': localeCode,
            'target_language_code': 'de',
          });
          final prefs = await SharedPreferences.getInstance();

          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey(localeCode),
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
              ],
              child: MaterialApp(
                theme: AppTheme.light(),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                locale: Locale(localeCode),
                home: const TutorialScreen(
                  args: TutorialLaunchArgs(fromOnboarding: true),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final nextLabel = localeCode == 'de' ? 'Weiter' : 'Next';
          for (var i = 0; i < 5; i++) {
            await tester.tap(find.text(nextLabel));
            await tester.pumpAndSettle();
          }

          expect(
            find.text(
              localeCode == 'de' ? 'Zurück zur Einrichtung' : 'Back to Setup',
            ),
            findsOneWidget,
          );
          expect(
            find.text(localeCode == 'de' ? 'Jetzt starten' : 'Start Learning'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
