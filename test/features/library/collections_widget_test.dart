import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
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
import 'package:gaplingo/features/discover/data/source_adapter_registry.dart';
import 'package:gaplingo/features/discover/data/url_import_service.dart';
import 'package:gaplingo/features/discover/domain/text_source_adapter.dart';
import 'package:gaplingo/features/exercise/presentation/exercise_runner_screen.dart';
import 'package:gaplingo/features/library/presentation/collection_detail_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FixedIndexRandom implements Random {
  _FixedIndexRandom(this.index);
  final int index;

  @override
  int nextInt(int max) => index % max;

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}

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

class _FakeBookSourceAdapter implements TextSourceAdapter {
  @override
  String get id => 'wikisource_en';

  @override
  String get displayName => 'Wikisource (EN)';

  @override
  List<String> get supportedLanguages => ['en'];

  @override
  String get licenseName => 'Public Domain / CC BY-SA';

  static const _goldBugUrl =
      'https://en.wikisource.org/wiki/Tales_(Poe)/The_Gold-Bug';
  static const _blackCatUrl =
      'https://en.wikisource.org/wiki/Tales_(Poe)/The_Black_Cat';

  @override
  Future<List<RemoteTextPreview>> fetchLatest({
    required String languageCode,
    int limit = 20,
    int page = 1,
  }) async {
    return const [
      RemoteTextPreview(
        sourceId: 'wikisource_en',
        sourceName: 'Wikisource (EN)',
        sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)',
        languageCode: 'en',
        title: 'Tales (Poe)',
        excerpt: '1846. CONTENTS.',
        license: 'Public Domain / CC BY-SA',
        remoteId: '101',
        isCollection: true,
        estimatedChapterCount: 2,
      ),
      RemoteTextPreview(
        sourceId: 'wikisource_en',
        sourceName: 'Wikisource (EN)',
        sourceUrl: 'https://en.wikisource.org/wiki/Facino_Cane',
        languageCode: 'en',
        title: 'Facino Cane',
        excerpt: 'I once used to live in a little street near the Place de la Bastille.',
        license: 'Public Domain / CC BY-SA',
        remoteId: '102',
      ),
    ];
  }

  @override
  Future<List<RemoteTextPreview>> search({
    required String languageCode,
    required String query,
    int limit = 20,
    int page = 1,
  }) async {
    return fetchLatest(languageCode: languageCode, limit: limit, page: page);
  }

  @override
  Future<RemoteTextFull> fetchFull(RemoteTextPreview preview) async {
    return const RemoteTextFull(
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)',
      languageCode: 'en',
      title: 'Tales (Poe)',
      body: '1846.\n\n[ENTERED AT STATIONERS\' HALL.]\n\nCONTENTS.',
      license: 'Public Domain / CC BY-SA',
      chapters: [
        RemoteChapterRef(
          order: 0,
          title: 'The Gold-Bug',
          sourceUrl: _goldBugUrl,
        ),
        RemoteChapterRef(
          order: 1,
          title: 'The Black Cat',
          sourceUrl: _blackCatUrl,
        ),
      ],
    );
  }

  @override
  Future<RemoteTextFull> fetchByUrl({
    required String languageCode,
    required String sourceUrl,
  }) async {
    if (sourceUrl == _goldBugUrl) {
      final body =
          'With the treasure under the tree near the shore across from the hill for him ${List.filled(24, 'gold').join(' ')}';
      return RemoteTextFull(
        sourceId: id,
        sourceName: displayName,
        sourceUrl: _goldBugUrl,
        languageCode: 'en',
        title: 'The Gold-Bug',
        body: 'Many years ago I met William Legrand on Sullivan Island in the summer.\n\n$body.',
        license: licenseName,
      );
    }
    if (sourceUrl == _blackCatUrl) {
      final body =
          'Under a dark shadow near the wall inside the cellar an animal waited ${List.filled(24, 'shadow').join(' ')}';
      return RemoteTextFull(
        sourceId: id,
        sourceName: displayName,
        sourceUrl: _blackCatUrl,
        languageCode: 'en',
        title: 'The Black Cat',
        body: 'For the most wild yet most homely narrative I write about a cat.\n\n$body.',
        license: licenseName,
      );
    }
    throw ArgumentError('Unexpected chapter URL: $sourceUrl');
  }
}

class _FakeUrlImportService extends UrlImportService {
  _FakeUrlImportService(this.adapter)
      : super(dio: Dio(), packs: const {});

  final _FakeBookSourceAdapter adapter;

  @override
  Future<RemoteTextFull> fetchArticleFromUrl({
    required String rawUrl,
    required String fallbackLanguageCode,
  }) {
    return adapter.fetchByUrl(
      languageCode: fallbackLanguageCode,
      sourceUrl: rawUrl,
    );
  }
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
      'Discover book -> Save as Collection -> downloads Chapter 1 -> downloads Chapter 2 on tap -> Reader shows breadcrumb -> Library groups collection',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b1',
      'paragraphs_per_part': 3,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);
    final fakeAdapter = _FakeBookSourceAdapter();
    final fakeUrlImport = _FakeUrlImportService(fakeAdapter);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((ref) async => packs),
          databaseSeedProvider.overrideWith((ref) async {}),
          sourceAdaptersForActiveLanguageProvider
              .overrideWith((ref) => [fakeAdapter]),
          urlImportServiceProvider.overrideWithValue(fakeUrlImport),
        ],
        child: const GapLingoApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Switch to Discover and verify visual distinction between Collection & single text cards
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Collection · 2 chapters'), findsOneWidget);
    expect(find.byIcon(Icons.collections_bookmark_outlined), findsWidgets);
    expect(find.byIcon(Icons.article_outlined), findsOneWidget);
    expect(find.text('Facino Cane'), findsOneWidget);

    await tester.tap(find.text('Tales (Poe)'));
    await tester.pumpAndSettle();

    // 2. Book detection badge + Save as Collection CTA appear
    expect(find.text('Book / Collection · 2 chapters'), findsOneWidget);
    expect(find.text('Save as Collection'), findsOneWidget);

    // 3. Save as Collection auto-downloads Chapter 1 and opens CollectionDetailScreen
    await tester.tap(find.text('Save as Collection'));
    await tester.pumpAndSettle();

    expect(find.text('Tales (Poe)'), findsWidgets);
    expect(find.text('The Gold-Bug'), findsOneWidget);
    expect(find.text('The Black Cat'), findsOneWidget);
    expect(find.text('Tap to download'), findsOneWidget);

    final collectionAppBar = tester.widget<AppBar>(find.byType(AppBar));
    final collectionActions = collectionAppBar.actions ?? const <Widget>[];
    final collectionEditIdx = collectionActions.indexWhere(
      (w) =>
          w is IconButton &&
          w.icon is Icon &&
          (w.icon as Icon).icon == Icons.edit_outlined,
    );
    final collectionDeleteIdx = collectionActions.indexWhere(
      (w) =>
          w is IconButton &&
          w.icon is Icon &&
          (w.icon as Icon).icon == Icons.delete_outline,
    );
    expect(collectionEditIdx, equals(collectionActions.length - 2));
    expect(collectionDeleteIdx, equals(collectionActions.length - 1));
    expect(
      (collectionActions.first as IconButton).tooltip,
      'Add to Favorites',
    );
    expect(
      (collectionActions[collectionDeleteIdx] as IconButton).tooltip,
      'Delete Collection',
    );

    // 4. Tap Chapter 2 ("The Black Cat") to download on demand and open ReaderScreen
    await tester.tap(find.text('The Black Cat'));
    await tester.pumpAndSettle();

    expect(find.text('Tales (Poe) · Chapter 2 of 2'), findsOneWidget);
    expect(find.textContaining('homely narrative'), findsOneWidget);

    // 5. Return to Library and verify grouped Collection card without chapter clutter
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(find.text('Collections'), findsOneWidget);
    expect(find.text('Tales (Poe)'), findsOneWidget);
    expect(find.text('2 chapters'), findsOneWidget);
    expect(find.text('The Gold-Bug'), findsNothing);
    expect(find.text('The Black Cat'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('Collection exercise settings configure Reader chunking and Exercise Picker defaults',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b1',
      'paragraphs_per_part': 3,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);
    final fakeAdapter = _FakeBookSourceAdapter();

    final colId = await db.saveRemoteCollection(
      languageCode: 'en',
      title: 'Tales (Poe)',
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)',
      license: 'Public Domain / CC BY-SA',
      chapters: const [
        (
          order: 0,
          title: 'The Gold-Bug',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Gold-Bug',
        ),
      ],
    );
    final chapters = await db.getChaptersForCollection(colId);
    final goldBugFull = await fakeAdapter.fetchByUrl(
      languageCode: 'en',
      sourceUrl: chapters.single.sourceUrl!,
    );
    await db.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: chapters.single.id,
      chapterOrder: 0,
      languageCode: 'en',
      title: 'The Gold-Bug',
      body: goldBugFull.body,
      cefrLevel: 'b2',
      wordCount: 40,
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: goldBugFull.sourceUrl,
      license: goldBugFull.license,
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

    // Open Tales (Poe) collection from Library
    await tester.tap(find.text('Tales (Poe)'));
    await tester.pumpAndSettle();

    expect(find.text('Exercise Settings'), findsOneWidget);
    expect(find.text('Using app default exercise settings'), findsOneWidget);

    // Open Exercise Settings sheet and configure Prepositions + Word Bank + Light + 1 paragraph per part
    await tester.tap(find.text('Exercise Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Preposition Gap Fill'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Medium (Bank)'));
    await tester.tap(find.text('Medium (Bank)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Light'));
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    final dropdown = find.byWidgetPredicate((w) => w is DropdownButton);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').last);
    await tester.pumpAndSettle();

    final saveBtn = find.text('Save');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Summary updated on CollectionDetailScreen
    expect(
      find.textContaining('Preposition Gap Fill'),
      findsOneWidget,
    );

    // Open Chapter 1 and verify collection paragraphs_per_part=1 overrides global 3 -> Part 1 of 2
    await tester.tap(find.text('The Gold-Bug'));
    await tester.pumpAndSettle();

    expect(find.text('Part 1 of 2'), findsOneWidget);

    // Open Practice picker and verify collection defaults are pre-selected
    await tester.tap(find.text('Practice This Text'));
    await tester.pumpAndSettle();

    final typeGroup = tester.widget<RadioGroup<ExerciseType>>(
      find.byType(RadioGroup<ExerciseType>),
    );
    expect(typeGroup.groupValue, ExerciseType.prepositions);

    final pickerScrollable = find
        .descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byType(SegmentedButton<ClozeInputMode>),
      200,
      scrollable: pickerScrollable,
    );
    await tester.pumpAndSettle();

    final modeSegmented = tester.widget<SegmentedButton<ClozeInputMode>>(
      find.byType(SegmentedButton<ClozeInputMode>),
    );
    expect(modeSegmented.selected, {ClozeInputMode.wordBank});

    await tester.scrollUntilVisible(
      find.byType(SegmentedButton<GapDensity>),
      200,
      scrollable: pickerScrollable,
    );
    await tester.pumpAndSettle();

    final densitySegmented = tester.widget<SegmentedButton<GapDensity>>(
      find.byType(SegmentedButton<GapDensity>),
    );
    expect(densitySegmented.selected, {GapDensity.light});

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('Per-chapter exercise settings override Collection defaults and show Custom settings badge',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b1',
      'paragraphs_per_part': 3,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);
    final fakeAdapter = _FakeBookSourceAdapter();

    final colId = await db.saveRemoteCollection(
      languageCode: 'en',
      title: 'Tales (Poe)',
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)',
      license: 'Public Domain / CC BY-SA',
      chapters: const [
        (
          order: 0,
          title: 'The Gold-Bug',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Gold-Bug',
        ),
        (
          order: 1,
          title: 'The Black Cat',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Black_Cat',
        ),
      ],
    );
    await db.updateCollectionSettings(
      collectionId: colId,
      defaultExerciseType: 'prepositions',
      defaultInputMode: 'wordBank',
      defaultDensity: 'light',
      defaultParagraphsPerPart: 2,
    );

    final chapters = await db.getChaptersForCollection(colId);
    final ch1Full = await fakeAdapter.fetchByUrl(
      languageCode: 'en',
      sourceUrl: chapters[0].sourceUrl!,
    );
    final ch2Full = await fakeAdapter.fetchByUrl(
      languageCode: 'en',
      sourceUrl: chapters[1].sourceUrl!,
    );
    await db.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: chapters[0].id,
      chapterOrder: 0,
      languageCode: 'en',
      title: 'The Gold-Bug',
      body: ch1Full.body,
      cefrLevel: 'b2',
      wordCount: 40,
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: ch1Full.sourceUrl,
      license: ch1Full.license,
    );
    await db.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: chapters[1].id,
      chapterOrder: 1,
      languageCode: 'en',
      title: 'The Black Cat',
      body: ch2Full.body,
      cefrLevel: 'b2',
      wordCount: 40,
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: ch2Full.sourceUrl,
      license: ch2Full.license,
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

    // Open Tales (Poe) collection from Library
    await tester.tap(find.text('Tales (Poe)'));
    await tester.pumpAndSettle();

    // Tap tune button on Chapter 1 ("The Gold-Bug")
    final ch1Tile = find.widgetWithText(ListTile, 'The Gold-Bug');
    final ch1TuneBtn = find.descendant(
      of: ch1Tile,
      matching: find.byIcon(Icons.tune_rounded),
    );
    await tester.tap(ch1TuneBtn);
    await tester.pumpAndSettle();

    // Subtitle reflects parent chapter title
    expect(find.text('The Gold-Bug'), findsWidgets);

    // Override Chapter 1 to Article Gap Fill + Hard (Type) + Full + 1 paragraph per part
    await tester.tap(find.text('Article Gap Fill'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Hard (Type)'));
    await tester.tap(find.text('Hard (Type)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Full'));
    await tester.tap(find.text('Full'));
    await tester.pumpAndSettle();

    final dropdown = find.byWidgetPredicate((w) => w is DropdownButton);
    await tester.ensureVisible(dropdown);
    await tester.pumpAndSettle();
    expect(find.text('Collection default (2)'), findsOneWidget);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').last);
    await tester.pumpAndSettle();

    final saveBtn = find.text('Save');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Custom settings badge appears once (for Chapter 1 only, not Chapter 2)
    expect(find.text('Custom settings'), findsOneWidget);

    // Open Chapter 1 in Reader -> splits into Part 1 of 2 (overriding Collection default 2)
    await tester.tap(find.text('The Gold-Bug'));
    await tester.pumpAndSettle();
    expect(find.text('Part 1 of 2'), findsOneWidget);

    // Open Practice picker -> Chapter 1's custom overrides are pre-selected
    await tester.tap(find.text('Practice This Text'));
    await tester.pumpAndSettle();

    final typeGroup = tester.widget<RadioGroup<ExerciseType>>(
      find.byType(RadioGroup<ExerciseType>),
    );
    expect(typeGroup.groupValue, ExerciseType.articles);

    final pickerScrollable = find
        .descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byType(SegmentedButton<ClozeInputMode>),
      200,
      scrollable: pickerScrollable,
    );
    await tester.pumpAndSettle();
    final modeSegmented = tester.widget<SegmentedButton<ClozeInputMode>>(
      find.byType(SegmentedButton<ClozeInputMode>),
    );
    expect(modeSegmented.selected, {ClozeInputMode.typeIn});

    await tester.scrollUntilVisible(
      find.byType(SegmentedButton<GapDensity>),
      200,
      scrollable: pickerScrollable,
    );
    await tester.pumpAndSettle();
    final densitySegmented = tester.widget<SegmentedButton<GapDensity>>(
      find.byType(SegmentedButton<GapDensity>),
    );
    expect(densitySegmented.selected, {GapDensity.full});

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('Collection Start Exercise button and chapter play button launch exercises directly',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b1',
      'paragraphs_per_part': 3,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final bundle = _TestAssetBundle();
    await DatabaseSeeder.seedIfNeeded(db, bundle: bundle);
    final packs = await DatabaseSeeder.loadLanguagePacks(bundle);
    final fakeAdapter = _FakeBookSourceAdapter();

    final colId = await db.saveRemoteCollection(
      languageCode: 'en',
      title: 'Tales (Poe)',
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)',
      license: 'Public Domain / CC BY-SA',
      chapters: const [
        (
          order: 0,
          title: 'The Gold-Bug',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Gold-Bug',
        ),
        (
          order: 1,
          title: 'The Black Cat',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Black_Cat',
        ),
      ],
    );
    await db.updateCollectionSettings(
      collectionId: colId,
      defaultExerciseType: 'prepositions',
      defaultInputMode: 'wordBank',
      defaultDensity: 'light',
      defaultParagraphsPerPart: 2,
    );

    final chapters = await db.getChaptersForCollection(colId);
    final ch1Full = await fakeAdapter.fetchByUrl(
      languageCode: 'en',
      sourceUrl: chapters[0].sourceUrl!,
    );
    final ch2Full = await fakeAdapter.fetchByUrl(
      languageCode: 'en',
      sourceUrl: chapters[1].sourceUrl!,
    );
    final ch1Id = await db.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: chapters[0].id,
      chapterOrder: 0,
      languageCode: 'en',
      title: 'The Gold-Bug',
      body: ch1Full.body,
      cefrLevel: 'b2',
      wordCount: 40,
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: ch1Full.sourceUrl,
      license: ch1Full.license,
    );
    final ch2Id = await db.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: chapters[1].id,
      chapterOrder: 1,
      languageCode: 'en',
      title: 'The Black Cat',
      body: ch2Full.body,
      cefrLevel: 'b2',
      wordCount: 40,
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: ch2Full.sourceUrl,
      license: ch2Full.license,
    );
    await db.updateTextSettings(
      textId: ch2Id,
      defaultExerciseType: 'articles',
      defaultInputMode: 'typeIn',
      defaultDensity: 'full',
      defaultParagraphsPerPart: 1,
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

    // Open Tales (Poe) collection
    await tester.tap(find.text('Tales (Poe)'));
    await tester.pumpAndSettle();

    expect(find.text('Start Exercise'), findsOneWidget);

    // 1. Tap top-level "Start Exercise" -> launches Chapter 1 directly with Collection defaults
    await tester.tap(find.text('Start Exercise'));
    await tester.pumpAndSettle();

    final runner1 = tester.widget<ExerciseRunnerScreen>(
      find.byType(ExerciseRunnerScreen),
    );
    expect(runner1.textId, ch1Id);
    expect(runner1.config.type, ExerciseType.prepositions);
    expect(runner1.config.inputMode, ClozeInputMode.wordBank);
    expect(runner1.config.density, GapDensity.light);

    // Exit exercise back to CollectionDetailScreen
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    // 2. Tap Chapter 2's direct play button -> launches Chapter 2 with its custom text overrides
    final ch2Tile = find.widgetWithText(ListTile, 'The Black Cat');
    final ch2PlayBtn = find.descendant(
      of: ch2Tile,
      matching: find.byIcon(Icons.play_arrow_rounded),
    );
    await tester.tap(ch2PlayBtn);
    await tester.pumpAndSettle();

    final runner2 = tester.widget<ExerciseRunnerScreen>(
      find.byType(ExerciseRunnerScreen),
    );
    expect(runner2.textId, ch2Id);
    expect(runner2.config.type, ExerciseType.articles);
    expect(runner2.config.inputMode, ClozeInputMode.typeIn);
    expect(runner2.config.density, GapDensity.full);
    expect(find.textContaining('Part 1 of 2'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets(
      'Collection Exercise Settings shows Auto (random) and picks a random enabled exercise when starting',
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
    final fakeAdapter = _FakeBookSourceAdapter();

    final colId = await db.saveRemoteCollection(
      languageCode: 'en',
      title: 'Tales (Poe)',
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)',
      license: 'Public Domain / CC BY-SA',
      chapters: const [
        (
          order: 0,
          title: 'The Gold-Bug',
          sourceUrl: 'https://en.wikisource.org/wiki/Tales_(Poe)/The_Gold-Bug',
        ),
      ],
    );
    final chapters = await db.getChaptersForCollection(colId);
    final ch1Full = await fakeAdapter.fetchByUrl(
      languageCode: 'en',
      sourceUrl: chapters[0].sourceUrl!,
    );
    await db.saveDownloadedChapterText(
      collectionId: colId,
      chapterId: chapters[0].id,
      chapterOrder: 0,
      languageCode: 'en',
      title: 'The Gold-Bug',
      body: ch1Full.body,
      cefrLevel: 'b2',
      wordCount: 40,
      sourceId: 'wikisource_en',
      sourceName: 'Wikisource (EN)',
      sourceUrl: ch1Full.sourceUrl,
      license: ch1Full.license,
    );

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => CollectionDetailScreen(
            collectionId: colId,
            // Always pick index 1 -> Word Order (not the first enabled type, Prepositions)
            random: _FixedIndexRandom(1),
          ),
        ),
        GoRoute(
          path: '/exercise/:id',
          builder: (_, state) => ExerciseRunnerScreen(
            textId: int.parse(state.pathParameters['id']!),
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

    // Ensure languagePacksProvider is resolved (in the real app LibraryScreen watches it)
    await ProviderScope.containerOf(
      tester.element(find.byType(CollectionDetailScreen)),
    ).read(languagePacksProvider.future);
    await tester.pumpAndSettle();

    // Settings sheet shows "Auto (random)" instead of "Auto (first available)"
    await tester.tap(find.text('Exercise Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Auto (random)'), findsOneWidget);
    expect(find.text('Auto (first available)'), findsNothing);
    Navigator.of(tester.element(find.text('Auto (random)'))).pop();
    await tester.pumpAndSettle();

    // Starting exercise with Auto (random) selects the random enabled type (Word Order)
    await tester.tap(find.text('Start Exercise'));
    await tester.pumpAndSettle();

    final runner = tester.widget<ExerciseRunnerScreen>(
      find.byType(ExerciseRunnerScreen),
    );
    expect(runner.config.type, ExerciseType.wordOrder);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    router.dispose();
    await db.close();
  });
}
