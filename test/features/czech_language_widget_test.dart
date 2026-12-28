import 'dart:io';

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
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/library/presentation/exercise_settings_sheet.dart';
import 'package:gaplingo/features/onboarding/presentation/onboarding_screen.dart';
import 'package:gaplingo/features/reader/presentation/reader_screen.dart';
import 'package:gaplingo/features/settings/data/app_release_service.dart';
import 'package:gaplingo/features/settings/presentation/settings_screen.dart';
import 'package:gaplingo/features/share/presentation/share_exercise_sheet.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  late Map<String, LanguagePack> allPacks;

  setUp(() {
    allPacks = {
      'en': LanguagePack.fromJsonString(
        File('assets/language_packs/en.json').readAsStringSync(),
      ),
      'fr': LanguagePack.fromJsonString(
        File('assets/language_packs/fr.json').readAsStringSync(),
      ),
      'de': LanguagePack.fromJsonString(
        File('assets/language_packs/de.json').readAsStringSync(),
      ),
      'cs': LanguagePack.fromJsonString(
        File('assets/language_packs/cs.json').readAsStringSync(),
      ),
    };
  });

  testWidgets('Onboarding displays Czech UI and orders languages EN -> FR -> DE -> CS',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': false,
      'ui_locale_code': 'cs',
      'target_language_code': 'cs',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          languagePacksProvider.overrideWith((_) async => allPacks),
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
          locale: const Locale('cs'),
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Učte se z opravdových textů'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Začít se učit'), 200);
    expect(find.text('Začít se učit'), findsOneWidget);

    final uiDropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byKey(const Key('onboarding_ui_language_dropdown')),
    );
    final targetDropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byKey(const Key('onboarding_target_language_dropdown')),
    );
    expect(uiDropdown, isNotNull);
    expect(targetDropdown, isNotNull);

    final dropdowns = tester
        .widgetList<DropdownButton<String>>(find.byType(DropdownButton<String>))
        .toList();
    expect(dropdowns.length, 2);

    expect(
      dropdowns[0].items!.map((i) => i.value).toList(),
      ['en', 'fr', 'de', 'cs'],
    );
    expect(
      dropdowns[0].items!.map((i) => (i.child as Text).data).toList(),
      ['English', 'Français', 'Deutsch', 'Čeština'],
    );
    expect(
      dropdowns[1].items!.map((i) => i.value).toList(),
      ['en', 'fr', 'de', 'cs'],
    );
    expect(
      dropdowns[1].items!.map((i) => (i.child as Text).data).toList(),
      ['English (EN)', 'Français (FR)', 'Deutsch (DE)', 'Čeština (CS)'],
    );
  });

  testWidgets('Settings displays Czech UI and orders language dropdowns EN -> FR -> DE -> CS',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'cs',
      'target_language_code': 'cs',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((_) async => allPacks),
          isPlayStoreBuildProvider.overrideWithValue(true),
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
          locale: const Locale('cs'),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nastavení'), findsOneWidget);
    expect(find.text('Jazyk rozhraní'), findsOneWidget);
    expect(find.text('Výchozí jazyk učení'), findsOneWidget);

    final dropdowns = tester
        .widgetList<DropdownButton<String>>(find.byType(DropdownButton<String>))
        .toList();
    expect(dropdowns[0].items!.map((i) => i.value).toList(), ['en', 'fr', 'de', 'cs']);
    expect(dropdowns[1].items!.map((i) => i.value).toList(), ['en', 'fr', 'de', 'cs']);
  });

  testWidgets(
      'Reader hides Articles highlight and picker entry for Czech even with articles-only Advanced Mode',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'cs',
      'exercise_mode': ExerciseMode.advanced.name,
      'advanced_enabled_exercises': [ExerciseType.articles.name],
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    await db.upsertLanguage(
      code: 'cs',
      nativeName: 'Čeština',
      englishName: 'Czech',
    );
    final textId = await db.insertUserText(
      languageCode: 'cs',
      title: 'Klidné ráno',
      body:
          'Každé ráno chodí Jana do parku a sedí pod stromem. '
          'Ptáci zpívají ve větvích a den začíná klidně.\n\n'
          'Potom jde domů, protože má ještě práci.',
      cefrLevel: 'a1',
      wordCount: 22,
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((_) async => allPacks),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: ReaderScreen(textId: textId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Articles highlight chip is hidden for Czech (and only Articles was
    // enabled in Advanced Mode, so no unsupported highlight chips appear).
    expect(find.text('Articles'), findsNothing);
    expect(find.text('Prepositions'), findsNothing);

    // Opening the exercise picker succeeds and falls back to supported types
    // without showing Article Gap Fill.
    await tester.tap(find.text('Practice This Text'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Exercise'), findsOneWidget);
    expect(find.text('Article Gap Fill'), findsNothing);
    expect(find.text('Preposition Gap Fill'), findsOneWidget);
  });

  testWidgets('ExerciseSettingsSheet and ShareExerciseSheet omit Articles for Czech',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'cs',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    await db.upsertLanguage(
      code: 'cs',
      nativeName: 'Čeština',
      englishName: 'Czech',
    );
    final textId = await db.insertUserText(
      languageCode: 'cs',
      title: 'Český text',
      body:
          'Ráno svítí slunce a lidé jdou do práce nebo do školy. '
          'Večer se vracejí domů.',
      cefrLevel: 'a1',
      wordCount: 15,
    );
    final textEntry = (await db.getTextById(textId))!;
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((_) async => allPacks),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: ExerciseSettingsSheet.forText(textEntry: textEntry),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Article Gap Fill'), findsNothing);
    expect(find.text('Preposition Gap Fill'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((_) async => allPacks),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: ShareExerciseSheet(textEntry: textEntry),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final dropdown = tester.widget<DropdownButtonFormField<ExerciseType>>(
      find.byType(DropdownButtonFormField<ExerciseType>),
    );
    expect(dropdown, isNotNull);
    final dropdownBtn = tester.widget<DropdownButton<ExerciseType>>(
      find.byType(DropdownButton<ExerciseType>),
    );
    expect(
      dropdownBtn.items!.map((i) => i.value),
      isNot(contains(ExerciseType.articles)),
    );
    expect(
      dropdownBtn.items!.map((i) => i.value),
      contains(ExerciseType.prepositions),
    );
  });
}
