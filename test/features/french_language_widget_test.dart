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
import 'package:gaplingo/features/onboarding/presentation/onboarding_screen.dart';
import 'package:gaplingo/features/reader/presentation/reader_screen.dart';
import 'package:gaplingo/features/settings/data/app_release_service.dart';
import 'package:gaplingo/features/settings/presentation/settings_screen.dart';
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

  testWidgets('Onboarding displays French UI and dropdowns ordered EN -> FR -> DE -> CS',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': false,
      'ui_locale_code': 'fr',
      'target_language_code': 'fr',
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
          locale: const Locale('fr'),
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Apprenez avec de vrais textes'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Commencer'), 200);
    expect(find.text('Commencer'), findsOneWidget);

    final dropdowns = tester
        .widgetList<DropdownButton<String>>(find.byType(DropdownButton<String>))
        .toList();
    expect(dropdowns.length, 2);
    expect(
      dropdowns[0].items!.map((i) => i.value).toList(),
      ['en', 'fr', 'de', 'cs'],
    );
    expect(
      dropdowns[1].items!.map((i) => i.value).toList(),
      ['en', 'fr', 'de', 'cs'],
    );
  });

  testWidgets('Settings displays French UI and orders language dropdowns EN -> FR -> DE -> CS',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'fr',
      'target_language_code': 'fr',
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
          locale: const Locale('fr'),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text("Langue de l'interface"), findsOneWidget);
    expect(find.text("Langue d'apprentissage par défaut"), findsOneWidget);

    final dropdowns = tester
        .widgetList<DropdownButton<String>>(find.byType(DropdownButton<String>))
        .toList();
    expect(dropdowns[0].items!.map((i) => i.value).toList(), ['en', 'fr', 'de', 'cs']);
    expect(dropdowns[1].items!.map((i) => i.value).toList(), ['en', 'fr', 'de', 'cs']);
  });

  testWidgets('Reader shows all 4 study highlights and French exercises in picker',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'fr',
      'target_language_code': 'fr',
      'exercise_mode': ExerciseMode.advanced.name,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    await db.upsertLanguage(
      code: 'fr',
      nativeName: 'Français',
      englishName: 'French',
    );
    final textId = await db.insertUserText(
      languageCode: 'fr',
      title: 'Matin calme',
      body:
          'Chaque matin, Claire va dans un petit parc près de la maison. '
          'Elle est assise sur un banc mais le vent reste frais.\n\n'
          'Puis elle rentre chez elle et prépare le déjeuner.',
      cefrLevel: 'a1',
      wordCount: 30,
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
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: ReaderScreen(textId: textId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Articles'), findsOneWidget);
    expect(find.text('Prépositions'), findsOneWidget);
    expect(find.text('Conjonctions'), findsOneWidget);
    expect(find.text('Auxiliaires'), findsOneWidget);

    await tester.tap(find.text("S'exercer sur ce texte"));
    await tester.pumpAndSettle();

    expect(find.text('Choisir un exercice'), findsOneWidget);
    expect(find.text('Articles à compléter'), findsOneWidget);
    expect(find.text('Prépositions à compléter'), findsOneWidget);
  });
}
