import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/domain/models/exercise_model.dart';
import 'package:gaplingo/domain/models/language_pack.dart';
import 'package:gaplingo/features/dictionary/data/pronunciation_player.dart';
import 'package:gaplingo/features/dictionary/data/wiktionary_service.dart';
import 'package:gaplingo/features/dictionary/presentation/interactive_reader_text.dart';
import 'package:gaplingo/features/dictionary/presentation/wiktionary_definition_sheet.dart';
import 'package:gaplingo/features/exercise/presentation/cloze_exercise_view.dart';
import 'package:gaplingo/features/exercise/presentation/paragraph_order_view.dart';
import 'package:gaplingo/features/exercise/presentation/word_order_view.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestHttpAdapter implements HttpClientAdapter {
  _TestHttpAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);
}

class _FakePronunciationPlayer implements PronunciationPlayer {
  final List<List<String>> playCalls = [];
  int stopCalls = 0;
  bool disposed = false;
  int disposeCount = 0;
  bool nextPlayResult = true;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get playingStream => _controller.stream;

  @override
  Future<bool> play(List<String> candidateUrls) async {
    playCalls.add(candidateUrls);
    await Future<void>.delayed(Duration.zero);
    if (disposed || _controller.isClosed) {
      return false;
    }
    if (nextPlayResult) {
      _controller.add(true);
    }
    return nextPlayResult;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    if (!disposed && !_controller.isClosed) {
      _controller.add(false);
    }
  }

  @override
  void dispose() {
    if (disposed) return;
    disposed = true;
    disposeCount++;
    unawaited(_controller.close());
  }
}

Widget _wrap({
  required SharedPreferences prefs,
  required WiktionaryService service,
  PronunciationPlayer? player,
  AppDatabase? db,
  Locale locale = const Locale('en'),
  required Widget child,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      wiktionaryServiceProvider.overrideWithValue(service),
      appDatabaseProvider.overrideWith((ref) {
        if (db != null) return db;
        final mem = AppDatabase(NativeDatabase.memory());
        ref.onDispose(mem.close);
        return mem;
      }),
      pronunciationPlayerProvider.overrideWith(
        (ref) => player ?? _FakePronunciationPlayer(),
      ),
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
      locale: locale,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('InteractiveReaderText invokes onWordTap for normal and highlighted words',
      (tester) async {
    final tapped = <String>[];
    const sampleText = 'The bright morning';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: InteractiveReaderText(
            body: sampleText,
            baseStyle: const TextStyle(fontSize: 18),
            highlightedWords: const {'the'},
            highlightColor: Colors.amber.withValues(alpha: 0.3),
            onWordTap: tapped.add,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final paragraph = tester.renderObject<RenderParagraph>(find.byType(RichText));
    final topLeft = tester.getTopLeft(find.byType(RichText));

    // Tap "The" (offset 0..3)
    final theBox = paragraph
        .getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 3))
        .first;
    await tester.tapAt(topLeft + Offset(theBox.left + 4, theBox.top + 4));
    await tester.pump();
    expect(tapped, ['The']);

    // Tap "bright" (offset 4..10)
    final brightBox = paragraph
        .getBoxesForSelection(const TextSelection(baseOffset: 4, extentOffset: 10))
        .first;
    await tester.tapAt(topLeft + Offset(brightBox.left + 6, brightBox.top + 4));
    await tester.pump();
    expect(tapped, ['The', 'bright']);
  });

  testWidgets('WiktionaryDefinitionSheet renders definitions, examples, and opens link',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();

    final dio = Dio()
      ..httpClientAdapter = _TestHttpAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({
            'en': [
              {
                'partOfSpeech': 'Noun',
                'definitions': [
                  {
                    'definition': 'A fortunate discovery made by chance.',
                    'examples': ['Finding that book was serendipity.'],
                  },
                ],
              },
            ],
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

    Uri? launchedUri;
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: WiktionaryService(dio: dio),
        child: WiktionaryDefinitionSheet(
          word: 'serendipity',
          textLanguageCode: 'en',
          onLaunchUrl: (uri) async {
            launchedUri = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SelectionArea), findsOneWidget);
    expect(find.text('serendipity'), findsOneWidget);
    expect(find.text('Noun'), findsOneWidget);
    expect(
      find.text('1. A fortunate discovery made by chance.'),
      findsOneWidget,
    );
    expect(
      find.text('“Finding that book was serendipity.”'),
      findsOneWidget,
    );

    await tester.tap(find.text('Open on Wiktionary'));
    await tester.pump();
    expect(
      launchedUri,
      Uri.parse('https://en.wiktionary.org/wiki/serendipity'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('WiktionaryDefinitionSheet handles not-found and retry after error',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();

    var shouldFail = true;
    final dio = Dio()
      ..httpClientAdapter = _TestHttpAdapter((options) async {
        if (shouldFail) {
          return ResponseBody.fromString('error', 500);
        }
        return ResponseBody.fromString('{}', 404);
      });

    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: WiktionaryService(dio: dio),
        child: const WiktionaryDefinitionSheet(
          word: 'blorb',
          textLanguageCode: 'en',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load definition from Wiktionary.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(
      find.text('No Wiktionary definition found for "blorb".'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('tapping a linked word loads its definition and supports Back navigation',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();

    final dio = Dio()
      ..httpClientAdapter = _TestHttpAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/sins')) {
          return ResponseBody.fromString(
            jsonEncode({
              'en': [
                {
                  'partOfSpeech': 'Noun',
                  'definitions': [
                    {
                      'definition':
                          '<a href="/wiki/Appendix:Glossary#plural_number">plural</a> of <a href="/wiki/sin#English">sin</a>',
                    },
                  ],
                },
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        if (path.endsWith('/sin')) {
          return ResponseBody.fromString(
            jsonEncode({
              'en': [
                {
                  'partOfSpeech': 'Noun',
                  'definitions': [
                    {'definition': 'A violation of a moral or religious law.'},
                  ],
                },
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });

    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: WiktionaryService(dio: dio),
        child: const WiktionaryDefinitionSheet(
          word: 'sins',
          textLanguageCode: 'en',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('sins'), findsOneWidget);
    expect(find.text('1. plural of sin', findRichText: true), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);

    // Tap "sin" (offset 13..16 in "1. plural of sin").
    final richFinder = find.text('1. plural of sin', findRichText: true);
    final paragraph = tester.renderObject<RenderParagraph>(richFinder);
    final topLeft = tester.getTopLeft(richFinder);
    final sinBox = paragraph
        .getBoxesForSelection(const TextSelection(baseOffset: 13, extentOffset: 16))
        .first;
    await tester.tapAt(topLeft + Offset(sinBox.left + 6, sinBox.top + 4));
    await tester.pumpAndSettle();

    expect(find.text('sin'), findsOneWidget);
    expect(
      find.text('1. A violation of a moral or religious law.', findRichText: true),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('sins'), findsOneWidget);
    expect(find.text('1. plural of sin', findRichText: true), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('ClozeExerciseView invokes onWordTap when tapping non-blank words',
      (tester) async {
    final tapped = <String>[];
    const pack = LanguagePack(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
      textDirection: 'ltr',
      quickChars: [],
      readabilityMetric: 'flesch',
      abbreviations: [],
      wordlists: {},
      sources: [],
    );
    const exercise = ClozeExercise(
      type: ExerciseType.articles,
      inputMode: ClozeInputMode.multipleChoice,
      originalText: 'The bright sun.',
      tokens: [
        TextToken(text: 'The', isWord: true, start: 0, end: 3, paragraphIndex: 0),
        TextToken(text: ' ', isWord: false, start: 3, end: 4, paragraphIndex: 0),
        TextToken(text: 'bright', isWord: true, start: 4, end: 10, paragraphIndex: 0),
        TextToken(text: ' ', isWord: false, start: 10, end: 11, paragraphIndex: 0),
        TextToken(text: 'sun', isWord: true, start: 11, end: 14, paragraphIndex: 0),
        TextToken(text: '.', isWord: false, start: 14, end: 15, paragraphIndex: 0),
      ],
      blanks: [
        ClozeBlank(
          index: 0,
          tokenIndex: 0,
          expected: 'The',
          choices: ['The', 'A'],
          paragraphIndex: 0,
          sentenceContext: '___ bright sun.',
        ),
      ],
      wordBank: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ClozeExerciseView(
            exercise: exercise,
            pack: pack,
            config: const ExerciseConfig(type: ExerciseType.articles),
            fontScale: 1.0,
            onWordTap: tapped.add,
            onProgressChanged: (_) {},
            onComplete: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final richFinder = find.descendant(
      of: find.byType(SingleChildScrollView).first,
      matching: find.byType(RichText),
    );
    final paragraph = tester.renderObject<RenderParagraph>(richFinder.first);
    final topLeft = tester.getTopLeft(richFinder.first);
    // WidgetSpan occupies offset 0..1, space is 1..2, "bright" is 2..8.
    final box = paragraph
        .getBoxesForSelection(const TextSelection(baseOffset: 2, extentOffset: 8))
        .first;
    await tester.tapAt(topLeft + Offset(box.left + 6, box.top + 6));
    await tester.pump();

    expect(tapped, ['bright']);
  });

  testWidgets('ParagraphOrderView invokes onWordTap inside paragraph cards',
      (tester) async {
    final tapped = <String>[];
    const exercise = ParagraphOrderExercise(
      originalParagraphs: ['Serendipity shines.', 'Clouds drift away.'],
      shuffledOrder: [0, 1],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ParagraphOrderView(
            exercise: exercise,
            fontScale: 1.0,
            onWordTap: tapped.add,
            onProgressChanged: (_) {},
            onComplete: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.drag_handle), findsNWidgets(2));

    final richFinder = find.descendant(
      of: find.byType(InteractiveReaderText).first,
      matching: find.byType(RichText),
    );
    final paragraph = tester.renderObject<RenderParagraph>(richFinder);
    final topLeft = tester.getTopLeft(richFinder);
    final box = paragraph
        .getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 11))
        .first;
    await tester.tapAt(topLeft + Offset(box.left + 8, box.top + 6));
    await tester.pump();

    expect(tapped, ['Serendipity']);
  });

  testWidgets(
    'ParagraphOrderView shows single drag handle per card on desktop/web platforms',
    (tester) async {
      const exercise = ParagraphOrderExercise(
        originalParagraphs: ['First paragraph.', 'Second paragraph.'],
        shuffledOrder: [0, 1],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark().copyWith(platform: TargetPlatform.macOS),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: ParagraphOrderView(
              exercise: exercise,
              fontScale: 1.0,
              onWordTap: (_) {},
              onProgressChanged: (_) {},
              onComplete: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.drag_handle), findsNWidgets(2));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('WordOrderView looks up word on long press without placing chip',
      (tester) async {
    final tapped = <String>[];
    const exercise = WordOrderExercise(
      sentences: [
        WordOrderSentence(
          index: 0,
          originalSentence: 'Bright morning',
          expectedWords: ['Bright', 'morning'],
          shuffledWords: ['morning', 'Bright'],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: WordOrderView(
            exercise: exercise,
            fontScale: 1.0,
            onWordTap: tapped.add,
            onProgressChanged: (_) {},
            onComplete: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.widgetWithText(ActionChip, 'Bright'));
    await tester.pump();
    expect(tapped, ['Bright']);
    expect(find.byType(InputChip), findsNothing);

    await tester.tap(find.widgetWithText(ActionChip, 'Bright'));
    await tester.pump();
    expect(find.byType(InputChip), findsOneWidget);
  });

  testWidgets('WiktionaryDefinitionSheet shows pronunciation button only when audio exists and toggles playback',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final fakePlayer = _FakePronunciationPlayer();

    final dio = Dio()
      ..httpClientAdapter = _TestHttpAdapter((options) async {
        final path = options.uri.path;
        final page = options.uri.queryParameters['page'];
        if (path.endsWith('/water')) {
          return ResponseBody.fromString(
            jsonEncode({
              'en': [
                {
                  'partOfSpeech': 'Noun',
                  'definitions': [
                    {'definition': 'A clear liquid.'},
                  ],
                },
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        if (path.endsWith('/w/api.php') && page == 'water') {
          return ResponseBody.fromString(
            jsonEncode({
              'parse': {
                'title': 'water',
                'text': '''
<h2>English</h2>
<audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/b/bd/En-us-water.ogg/En-us-water.ogg.mp3" type="audio/mpeg" /></audio>
''',
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        if (path.endsWith('/quiet')) {
          return ResponseBody.fromString(
            jsonEncode({
              'en': [
                {
                  'partOfSpeech': 'Adjective',
                  'definitions': [
                    {'definition': 'Making little or no noise.'},
                  ],
                },
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });

    final service = WiktionaryService(dio: dio);

    // 1. Word with EN pronunciation audio shows speaker button & toggles play/stop.
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: service,
        player: fakePlayer,
        child: const WiktionaryDefinitionSheet(
          word: 'water',
          textLanguageCode: 'en',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    await tester.pumpAndSettle();

    expect(
      fakePlayer.playCalls.single,
      [
        'https://upload.wikimedia.org/wikipedia/commons/transcoded/b/bd/En-us-water.ogg/En-us-water.ogg.mp3',
      ],
    );
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.stop_rounded));
    await tester.pumpAndSettle();
    expect(fakePlayer.stopCalls, greaterThanOrEqualTo(1));
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);

    // 2. Word with NO audio hides the pronunciation button.
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: service,
        player: fakePlayer,
        child: const WiktionaryDefinitionSheet(
          key: ValueKey('quiet-sheet'),
          word: 'quiet',
          textLanguageCode: 'en',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('1. Making little or no noise.', findRichText: true),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
    expect(find.byIcon(Icons.stop_rounded), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'pronunciation player stays alive across async playback and stops cleanly on dismiss',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();
    late _FakePronunciationPlayer createdPlayer;

    final dio = Dio()
      ..httpClientAdapter = _TestHttpAdapter((options) async {
        final path = options.uri.path;
        final page = options.uri.queryParameters['page'];
        if (path.endsWith('/water')) {
          return ResponseBody.fromString(
            jsonEncode({
              'en': [
                {
                  'partOfSpeech': 'Noun',
                  'definitions': [
                    {'definition': 'A clear liquid.'},
                  ],
                },
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        if (path.endsWith('/w/api.php') && page == 'water') {
          return ResponseBody.fromString(
            jsonEncode({
              'parse': {
                'title': 'water',
                'text': '''
<h2>English</h2>
<audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/b/bd/En-us-water.ogg/En-us-water.ogg.mp3" type="audio/mpeg" /></audio>
''',
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });

    final service = WiktionaryService(dio: dio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          wiktionaryServiceProvider.overrideWithValue(service),
          appDatabaseProvider.overrideWith((ref) {
            final mem = AppDatabase(NativeDatabase.memory());
            ref.onDispose(mem.close);
            return mem;
          }),
          pronunciationPlayerProvider.overrideWith((ref) {
            final player = _FakePronunciationPlayer();
            createdPlayer = player;
            ref.onDispose(player.dispose);
            return player;
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(
            body: WiktionaryDefinitionSheet(
              word: 'water',
              textLanguageCode: 'en',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(createdPlayer.disposed, isFalse);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    await tester.pumpAndSettle();

    expect(createdPlayer.disposed, isFalse);
    expect(createdPlayer.disposeCount, 0);
    expect(find.text('Could not play pronunciation audio.'), findsNothing);
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);

    final stopCallsBeforeDismiss = createdPlayer.stopCalls;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    expect(createdPlayer.stopCalls, greaterThan(stopCallsBeforeDismiss));
  });

  testWidgets('WiktionaryDefinitionSheet saves offline snapshot, toggles removal with Undo, and supports manual add on 404',
      (tester) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final dio = Dio()
      ..httpClientAdapter = _TestHttpAdapter((options) async {
        if (options.path.contains('/page/definition/serendipity')) {
          return ResponseBody.fromString(
            jsonEncode({
              'en': [
                {
                  'partOfSpeech': 'Noun',
                  'definitions': [
                    {
                      'definition': 'A fortunate discovery made by chance.',
                      'examples': ['Finding that book was serendipity.'],
                    },
                  ],
                },
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('{}', 404);
      });

    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: WiktionaryService(dio: dio),
        db: db,
        child: const WiktionaryDefinitionSheet(
          word: 'serendipity',
          textLanguageCode: 'en',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save to Dictionary'), findsOneWidget);
    await tester.tap(find.text('Save to Dictionary'));
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
    final savedWords = await db.getDictionaryWordsForLanguage('en');
    expect(savedWords.length, 1);
    expect(savedWords.single.headword, 'serendipity');
    expect(
      savedWords.single.primaryDefinition,
      'A fortunate discovery made by chance.',
    );

    // Tap Saved to remove, then tap Undo to restore.
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(await db.getDictionaryWordsForLanguage('en'), isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await db.getDictionaryWordsForLanguage('en')).length, 1);
    expect(find.text('Saved'), findsOneWidget);

    // Not-found word shows Add Manually button and saves manual entry.
    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: WiktionaryService(dio: dio),
        db: db,
        child: const WiktionaryDefinitionSheet(
          key: ValueKey('blorb'),
          word: 'blorb',
          textLanguageCode: 'en',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Manually'), findsOneWidget);
    await tester.tap(find.text('Add Manually'));
    await tester.pumpAndSettle();

    final defField = find.widgetWithText(TextFormField, 'Definition');
    await tester.enterText(defField, 'A fictional creature.');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final afterManual = await db.getDictionaryWordByKey(
      languageCode: 'en',
      normalizedWord: 'blorb',
    );
    expect(afterManual, isNotNull);
    expect(afterManual!.primaryDefinition, 'A fictional creature.');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'Czech UI renders cs.wiktionary.org definitions and falls back to EN audio lookup',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'cs'});
    final prefs = await SharedPreferences.getInstance();
    final requestedHosts = <String>[];
    final dio = Dio()
      ..httpClientAdapter = _TestHttpAdapter((options) async {
        requestedHosts.add(options.uri.host);
        if (options.uri.host == 'cs.wiktionary.org') {
          return ResponseBody.fromString(
            jsonEncode({
              'parse': {
                'title': 'liška',
                'text': '''
<h2>čeština</h2>
<h3>podstatné jméno</h3>
<h4>význam</h4>
<ol><li><a href="/wiki/rod">rod</a> psovitých šelem</li></ol>
''',
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        if (options.uri.host == 'en.wiktionary.org' &&
            options.uri.path.endsWith('/w/api.php')) {
          return ResponseBody.fromString(
            jsonEncode({
              'parse': {
                'title': 'liška',
                'text': '''
<h2>Czech</h2>
<audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/1/1a/Cs-liska.ogg/Cs-liska.ogg.mp3" type="audio/mpeg" /></audio>
''',
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString(
          '{}',
          404,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: WiktionaryService(dio: dio),
        locale: const Locale('cs'),
        child: const WiktionaryDefinitionSheet(
          word: 'liška',
          textLanguageCode: 'cs',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('rod psovitých šelem'), findsOneWidget);
    expect(requestedHosts.first, 'cs.wiktionary.org');
    expect(requestedHosts, contains('en.wiktionary.org'));
    expect(find.byTooltip('Přehrát výslovnost'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
      'French UI renders fr.wiktionary.org definitions and falls back to EN audio lookup',
      (tester) async {
    SharedPreferences.setMockInitialValues({'ui_locale_code': 'fr'});
    final prefs = await SharedPreferences.getInstance();
    final requestedHosts = <String>[];
    final dio = Dio()
      ..httpClientAdapter = _TestHttpAdapter((options) async {
        requestedHosts.add(options.uri.host);
        if (options.uri.host == 'fr.wiktionary.org') {
          return ResponseBody.fromString(
            jsonEncode({
              'parse': {
                'title': 'renard',
                'text': '''
<h2><span class="wikt-icon sectionlangue" id="fr">Français</span></h2>
<h3><span class="wikt-icon titredef">Nom commun</span></h3>
<ol><li><a href="/wiki/mammif%C3%A8re">Mammifère</a> carnivore.</li></ol>
''',
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        if (options.uri.host == 'en.wiktionary.org' &&
            options.uri.path.endsWith('/w/api.php')) {
          return ResponseBody.fromString(
            jsonEncode({
              'parse': {
                'title': 'renard',
                'text': '''
<h2>French</h2>
<audio controls=""><source src="//upload.wikimedia.org/wikipedia/commons/transcoded/e/e5/Fr-renard.ogg/Fr-renard.ogg.mp3" type="audio/mpeg" /></audio>
''',
              },
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString(
          '{}',
          404,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

    await tester.pumpWidget(
      _wrap(
        prefs: prefs,
        service: WiktionaryService(dio: dio),
        locale: const Locale('fr'),
        child: const WiktionaryDefinitionSheet(
          word: 'renard',
          textLanguageCode: 'fr',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Mammifère carnivore.'), findsOneWidget);
    expect(requestedHosts.first, 'fr.wiktionary.org');
    expect(requestedHosts, contains('en.wiktionary.org'));
    expect(find.byTooltip('Écouter la prononciation'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  group('WiktionaryDefinitionSheet modal save notifications', () {
    WiktionaryService buildSerendipityService() {
      final dio = Dio()
        ..httpClientAdapter = _TestHttpAdapter((options) async {
          if (options.path.contains('/page/definition/serendipity')) {
            return ResponseBody.fromString(
              jsonEncode({
                'en': [
                  {
                    'partOfSpeech': 'Noun',
                    'definitions': [
                      {
                        'definition': 'A fortunate discovery made by chance.',
                        'examples': ['Finding that book was serendipity.'],
                      },
                    ],
                  },
                ],
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString('{}', 404);
        });
      return WiktionaryService(dio: dio);
    }

    Widget buildModalLauncher() {
      return Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () => showWiktionaryDefinitionSheet(
              context,
              word: 'serendipity',
              textLanguageCode: 'en',
            ),
            child: const Text('Open definition'),
          ),
        ),
      );
    }

    testWidgets(
      'shows saved notification above open modal sheet and auto-dismisses it',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await tester.pumpWidget(
          _wrap(
            prefs: prefs,
            service: buildSerendipityService(),
            db: db,
            child: buildModalLauncher(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open definition'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Save to Dictionary'));
        await tester.pumpAndSettle();

        expect(find.text('Noun'), findsOneWidget);
        expect(find.text('Saved'), findsOneWidget);
        expect(
          find.text('Saved "serendipity" to your dictionary'),
          findsOneWidget,
        );
        expect(find.text('Edit note'), findsOneWidget);

        // Ensure the action button is hit-testable above the modal barrier.
        final hitResult = tester.hitTestOnBinding(
          tester.getCenter(find.text('Edit note')),
        );
        expect(
          hitResult.path.any((entry) => entry.target is RenderParagraph && (entry.target as RenderParagraph).text.toPlainText() == 'Edit note'),
          isTrue,
        );

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(
          find.text('Saved "serendipity" to your dictionary'),
          findsNothing,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'replaces saved notice on removal and auto-dismisses removal notice',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await tester.pumpWidget(
          _wrap(
            prefs: prefs,
            service: buildSerendipityService(),
            db: db,
            child: buildModalLauncher(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open definition'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Save to Dictionary'));
        await tester.pumpAndSettle();
        expect(
          find.text('Saved "serendipity" to your dictionary'),
          findsOneWidget,
        );

        await tester.tap(find.text('Saved'));
        await tester.pumpAndSettle();
        expect(
          find.text('Saved "serendipity" to your dictionary'),
          findsNothing,
        );
        expect(
          find.text('Removed "serendipity" from your dictionary'),
          findsOneWidget,
        );
        expect(find.text('Undo'), findsOneWidget);

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(
          find.text('Removed "serendipity" from your dictionary'),
          findsNothing,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Undo restores removed word while modal sheet is open and dismisses notice',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await tester.pumpWidget(
          _wrap(
            prefs: prefs,
            service: buildSerendipityService(),
            db: db,
            child: buildModalLauncher(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open definition'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Save to Dictionary'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Saved'));
        await tester.pumpAndSettle();
        expect(await db.getDictionaryWordsForLanguage('en'), isEmpty);

        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();

        expect((await db.getDictionaryWordsForLanguage('en')).length, 1);
        expect(find.text('Saved'), findsOneWidget);
        expect(
          find.text('Removed "serendipity" from your dictionary'),
          findsNothing,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Edit note opens EditWordSheet both while definition sheet is open and after closing it',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        SharedPreferences.setMockInitialValues({'ui_locale_code': 'en'});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await tester.pumpWidget(
          _wrap(
            prefs: prefs,
            service: buildSerendipityService(),
            db: db,
            child: buildModalLauncher(),
          ),
        );
        await tester.pumpAndSettle();

        // First: tap Edit note while the definition sheet is still open.
        await tester.tap(find.text('Open definition'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save to Dictionary'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit note'));
        await tester.pumpAndSettle();

        expect(find.text('Edit Word'), findsOneWidget);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        // Second: close, remove the saved word, reopen, save, and close immediately.
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        await db.deleteDictionaryWord(
          (await db.getDictionaryWordsForLanguage('en')).single.id,
        );

        await tester.tap(find.text('Open definition'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save to Dictionary'));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(find.text('Noun'), findsNothing);
        expect(find.text('Edit note'), findsOneWidget);
        await tester.tap(find.text('Edit note'));
        await tester.pumpAndSettle();

        expect(find.text('Edit Word'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });
}
