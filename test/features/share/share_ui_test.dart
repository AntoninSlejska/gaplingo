import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/features/share/data/gist_share_service.dart';
import 'package:gaplingo/features/share/domain/share_payload.dart';
import 'package:gaplingo/features/share/presentation/import_share_dialog.dart';
import 'package:gaplingo/features/share/presentation/share_collection_sheet.dart';
import 'package:gaplingo/features/share/presentation/share_exercise_sheet.dart';
import 'package:gaplingo/features/share/presentation/share_import_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockGistShareService extends Mock implements GistShareService {}

void main() {
  late AppDatabase db;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase(NativeDatabase.memory());
    await db.upsertLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
    );
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('ShareImportScreen renders decoded exercise and config',
      (tester) async {
    const payload = SharedExercisePayload(
      languageCode: 'de',
      title: 'Der Morgen',
      body: 'Die Sonne geht ueber den Bergen auf.',
      cefrLevel: 'a2',
      config: SharedExerciseConfig(
        exerciseType: 'prepositions',
        inputMode: 'wordBank',
        density: 'full',
      ),
    );
    final encoded = ShareCodec.encodeExercise(payload);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ShareImportScreen(encodedData: encoded),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Der Morgen'), findsOneWidget);
    expect(find.text('DE'), findsOneWidget);
    expect(find.text('A2'), findsOneWidget);
    expect(find.text('Save & Practice'), findsOneWidget);
    expect(find.text('Save to Library'), findsOneWidget);
  });

  testWidgets('ShareImportScreen fetches and renders Gist collection',
      (tester) async {
    final mockGist = MockGistShareService();
    const gistId = '0123456789abcdef0123456789abcdef';
    when(() => mockGist.fetchCollectionFromGist(gistId)).thenAnswer(
      (_) async => const SharedCollectionPayload(
        languageCode: 'de',
        title: 'Gist Collection',
        description: 'Shared via Gist',
        items: [
          SharedCollectionItem(
            chapterOrder: 0,
            title: 'Chapter 1',
            body: 'Ein kleiner Text.',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          gistShareServiceProvider.overrideWithValue(mockGist),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ShareImportScreen(gistId: gistId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gist Collection'), findsOneWidget);
    expect(find.text('Shared via Gist'), findsOneWidget);
    expect(find.text('Chapter 1'), findsOneWidget);
    expect(find.text('Save Collection to Library'), findsOneWidget);
  });

  testWidgets('showImportShareDialog works on macOS and navigates to /share',
      (tester) async {
    const payload = SharedExercisePayload(
      languageCode: 'de',
      title: 'Dialog Test Exercise',
      body: 'Ein kleiner Beispieltext fuer den Dialog.',
      cefrLevel: 'a2',
    );
    final shareUrl = ShareCodec.buildExerciseShareUrl(payload);

    final router = GoRouter(
      initialLocation: '/library',
      routes: [
        GoRoute(
          path: '/library',
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showImportShareDialog(context),
                child: const Text('Import Share'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/share',
          builder: (context, state) => ShareImportScreen(
            encodedData: state.uri.queryParameters['d'],
            gistId: state.uri.queryParameters['gist'],
            rawJson: state.extra is String ? state.extra! as String : null,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp.router(
          theme: ThemeData(platform: TargetPlatform.macOS),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Import Share'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Could not recognize a valid share link, Gist URL, or JSON.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), shareUrl);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Dialog Test Exercise'), findsOneWidget);
  });

  testWidgets('leaving ExerciseRunnerScreen without back stack goes to /library',
      (tester) async {
    final textId = await db.insertUserText(
      languageCode: 'de',
      title: 'Root Exercise',
      body: 'Der Mann geht durch den Park.',
      cefrLevel: 'a1',
      wordCount: 6,
      sourceName: 'Example Site',
      sourceUrl: 'https://example.org/root-exercise',
    );

    const germanPack = LanguagePack(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
      textDirection: 'ltr',
      quickChars: ['ä', 'ö', 'ü', 'ß'],
      readabilityMetric: 'lix',
      abbreviations: [],
      wordlists: {
        'articles': {'der', 'die', 'das', 'den', 'dem', 'des'},
        'prepositions': {'in', 'an', 'auf', 'durch'},
        'conjunctions': {'und', 'oder', 'aber'},
        'auxiliaries': {'sein', 'haben', 'werden'},
      },
      sources: [],
    );

    final router = GoRouter(
      initialLocation: '/exercise/$textId',
      routes: [
        GoRoute(
          path: '/library',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Library Screen')),
          ),
        ),
        GoRoute(
          path: '/exercise/:textId',
          builder: (context, state) => ExerciseRunnerScreen(
            textId: int.parse(state.pathParameters['textId']!),
            config: const ExerciseConfig(type: ExerciseType.articles),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith(
            (ref) async => {'de': germanPack},
          ),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Root Exercise'), findsOneWidget);
    expect(find.text('https://example.org/root-exercise'), findsOneWidget);
    expect(router.canPop(), isFalse);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Leave exercise?'), findsOneWidget);

    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Library Screen'), findsOneWidget);
  });

  testWidgets('ShareExerciseSheet supports paragraphsPerPart value 4',
      (tester) async {
    final textId = await db.insertUserText(
      languageCode: 'de',
      title: 'Paragraph Four Test',
      body: 'Erster Absatz.\n\nZweiter Absatz.',
      cefrLevel: 'a1',
      wordCount: 4,
    );
    await db.updateTextSettings(textId: textId, defaultParagraphsPerPart: 4);
    final textEntry = (await db.getTextById(textId))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ShareExerciseSheet(textEntry: textEntry),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Copy Share Link'), findsOneWidget);

    final copyButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Copy Share Link'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(copyButton.onPressed, isNull);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();

    final enabledCopyButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Copy Share Link'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(enabledCopyButton.onPressed, isNotNull);
  });

  testWidgets('ShareCollectionSheet gates sharing until rights checkbox is checked',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ShareCollectionSheet(
              collectionId: 1,
              title: 'Sample Collection',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final publishFinder = find.ancestor(
      of: find.text('Create GitHub Gist'),
      matching: find.byType(FilledButton),
    );
    final jsonFinder = find.ancestor(
      of: find.text('Copy Collection JSON'),
      matching: find.byType(OutlinedButton),
    );

    expect(tester.widget<FilledButton>(publishFinder).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(jsonFinder).onPressed, isNull);

    await tester.tap(find.byType(CheckboxListTile).last);
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(publishFinder).onPressed, isNotNull);
    expect(tester.widget<OutlinedButton>(jsonFinder).onPressed, isNotNull);
  });
}
