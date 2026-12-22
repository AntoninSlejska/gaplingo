import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/source_attribution_footer.dart';
import '../../../domain/engines/exercise_generator.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../domain/models/exercise_model.dart';
import '../../../domain/models/exercise_progress.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/text_chunker.dart';
import '../../../l10n/app_localizations.dart';
import '../../dictionary/presentation/interactive_reader_text.dart';
import '../../dictionary/presentation/wiktionary_definition_sheet.dart';
import 'cloze_exercise_view.dart';
import 'paragraph_order_view.dart';
import 'sentence_order_view.dart';
import 'word_order_view.dart';

class ExerciseSubmission {
  const ExerciseSubmission({
    required this.correctFirstTry,
    required this.correctFinal,
    required this.hintsUsed,
    required this.attempts,
  });

  final int correctFirstTry;
  final int correctFinal;
  final int hintsUsed;
  final List<AttemptItemsCompanion> attempts;
}

class ExerciseRunnerScreen extends ConsumerStatefulWidget {
  const ExerciseRunnerScreen({
    super.key,
    required this.textId,
    required this.config,
    this.resumeSessionId,
    this.forceNew = false,
  });

  final int textId;
  final ExerciseConfig config;
  final int? resumeSessionId;
  final bool forceNew;

  @override
  ConsumerState<ExerciseRunnerScreen> createState() =>
      _ExerciseRunnerScreenState();
}

class _ExerciseRunnerScreenState extends ConsumerState<ExerciseRunnerScreen>
    with WidgetsBindingObserver {
  TextEntry? _textEntry;
  LanguagePack? _pack;
  ExercisePayload? _payload;
  late ExerciseConfig _activeConfig;
  ExerciseProgressSnapshot? _initialProgress;
  ExerciseProgressSnapshot? _latestProgress;
  int? _sessionId;
  String _partBody = '';
  int _partIndex = 0;
  int _partCount = 1;
  String? _error;
  bool _loading = true;
  bool _showOriginal = false;
  bool _originalViewed = false;
  bool _saving = false;
  bool _hasInteracted = false;
  int _progressDone = 0;
  int _baseElapsedSeconds = 0;
  Future<void> _pendingSave = Future<void>.value();

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _activeConfig = widget.config;
    WidgetsBinding.instance.addObserver(this);
    _loadExercise();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_hasInteracted || _sessionId != null) {
        unawaited(_enqueueSaveInProgress());
      }
    }
  }

  int _currentHintsUsed() {
    final progress = _latestProgress;
    final fromProgress = switch (progress) {
      final ClozeProgressSnapshot cloze =>
        cloze.usedHints.where((h) => h).length,
      final WordOrderProgressSnapshot wordOrder => wordOrder.hintsUsed,
      _ => 0,
    };
    return fromProgress + (_originalViewed ? 1 : 0);
  }

  Future<void> _enqueueSaveInProgress() {
    if (_saving || _payload == null || _textEntry == null) {
      return _pendingSave;
    }
    final db = ref.read(appDatabaseProvider);
    _pendingSave = _pendingSave.then((_) async {
      if (_saving || _payload == null || _textEntry == null) return;
      try {
        final snapshotJson = ExerciseSessionSnapshot.encode(
          payload: _payload!,
          partIndex: _partIndex,
          partCount: _partCount,
          config: _activeConfig,
          originalViewed: _originalViewed,
          doneCount: _progressDone,
          progress: _latestProgress,
        );
        final savedId = await db.saveInProgressSession(
          sessionId: _sessionId,
          textId: _textEntry!.id,
          languageCode: _textEntry!.languageCode,
          exerciseType: _activeConfig.type.name,
          inputMode: _activeConfig.effectiveInputMode.name,
          density: _activeConfig.density.name,
          cefrLevel: _textEntry!.cefrLevel,
          totalItems: _payload!.itemCount,
          correctFirstTry: 0,
          correctFinal: 0,
          hintsUsed: _currentHintsUsed(),
          durationSeconds: _baseElapsedSeconds + _stopwatch.elapsed.inSeconds,
          snapshotJson: snapshotJson,
        );
        _sessionId = savedId;
      } catch (_) {
        // Keep the save queue usable and allow exit/completion to proceed.
      }
    });
    return _pendingSave;
  }

  void _onProgressSnapshotChanged(ExerciseProgressSnapshot snapshot) {
    _hasInteracted = true;
    _latestProgress = snapshot;
    final done = snapshot.doneCount;
    if (mounted && done != _progressDone) {
      setState(() => _progressDone = done);
    } else {
      _progressDone = done;
    }
    unawaited(_enqueueSaveInProgress());
  }

  Future<void> _loadExercise() async {
    try {
      final db = ref.read(appDatabaseProvider);
      final entry = await db.getTextById(widget.textId);
      final packs = await ref.read(languagePacksProvider.future);
      if (entry == null) {
        setState(() {
          _error = 'Text not found';
          _loading = false;
        });
        return;
      }
      final pack = packs[entry.languageCode];
      if (pack == null) {
        setState(() {
          _error = 'Language pack missing: ${entry.languageCode}';
          _loading = false;
        });
        return;
      }

      final collection = entry.collectionId != null
          ? await db.getCollectionById(entry.collectionId!)
          : null;
      final paragraphsPerPart = entry.defaultParagraphsPerPart ??
          collection?.defaultParagraphsPerPart ??
          ref.read(appPreferencesProvider).paragraphsPerPart;
      final parts = TextChunker.splitIntoParts(
        entry.body,
        paragraphsPerPart: paragraphsPerPart,
      );
      final safeParts = parts.isEmpty ? [entry.body] : parts;
      final requestedPartIdx =
          widget.config.partIndex.clamp(0, safeParts.length - 1);

      TestSession? resumable;
      if (widget.resumeSessionId != null) {
        final byId = await db.getSessionById(widget.resumeSessionId!);
        if (byId != null &&
            byId.textId == widget.textId &&
            byId.status == AppDatabase.sessionStatusInProgress) {
          resumable = byId;
        }
      } else if (!widget.forceNew) {
        resumable = await db.getLatestInProgressSessionForText(
          widget.textId,
          partIndex: requestedPartIdx,
          exerciseType: widget.config.type.name,
          inputMode: widget.config.effectiveInputMode.name,
          density: widget.config.density.name,
        );
      }

      ExercisePayload? payload;
      ExerciseConfig activeConfig = widget.config;
      ExerciseProgressSnapshot? initialProgress;
      int partIdx = requestedPartIdx;
      int? sessionId;
      bool originalViewed = false;
      int baseElapsed = 0;
      int doneCount = 0;

      if (resumable != null) {
        final parsed = ExerciseSessionSnapshot.parse(resumable.snapshotJson);
        final parsedPayload = parsed.payload;
        if (parsedPayload != null && parsedPayload.itemCount > 0) {
          sessionId = resumable.id;
          payload = parsedPayload;
          activeConfig = parsed.toExerciseConfig(
            exerciseType: resumable.exerciseType,
            inputMode: resumable.inputMode,
            density: resumable.density,
          );
          partIdx = parsed.partIndex.clamp(0, safeParts.length - 1);
          originalViewed = parsed.originalViewed;
          baseElapsed = resumable.durationSeconds;
          doneCount = parsed.doneCount;
          initialProgress = parsed.progress;
        }
      }

      final partBody = safeParts[partIdx];
      payload ??= ExerciseGenerator.generate(
        text: partBody,
        pack: pack,
        config: activeConfig,
      );

      _stopwatch.start();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(
            () => _elapsedSeconds =
                _baseElapsedSeconds + _stopwatch.elapsed.inSeconds,
          );
        }
      });

      if (!mounted) return;
      setState(() {
        _textEntry = entry;
        _pack = pack;
        _payload = payload;
        _activeConfig = activeConfig;
        _initialProgress = initialProgress;
        _latestProgress = initialProgress;
        _sessionId = sessionId;
        _originalViewed = originalViewed;
        _baseElapsedSeconds = baseElapsed;
        _elapsedSeconds = baseElapsed;
        _progressDone = doneCount;
        _hasInteracted = sessionId != null;
        _partBody = partBody;
        _partIndex = partIdx;
        _partCount = safeParts.length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _handleComplete(ExerciseSubmission submission) async {
    if (_saving || _textEntry == null || _payload == null) return;
    setState(() => _saving = true);
    _stopwatch.stop();
    _ticker?.cancel();
    await _pendingSave;

    final snapshotJson = ExerciseSessionSnapshot.encode(
      payload: _payload!,
      partIndex: _partIndex,
      partCount: _partCount,
      config: _activeConfig,
      originalViewed: _originalViewed,
      doneCount: _payload!.itemCount,
    );

    final db = ref.read(appDatabaseProvider);
    final totalHints = submission.hintsUsed + (_originalViewed ? 1 : 0);
    final sessionId = await db.saveCompletedSession(
      existingSessionId: _sessionId,
      textId: _textEntry!.id,
      languageCode: _textEntry!.languageCode,
      exerciseType: _activeConfig.type.name,
      inputMode: _activeConfig.effectiveInputMode.name,
      density: _activeConfig.density.name,
      cefrLevel: _textEntry!.cefrLevel,
      totalItems: _payload!.itemCount,
      correctFirstTry: submission.correctFirstTry,
      correctFinal: submission.correctFinal,
      hintsUsed: totalHints,
      durationSeconds: _baseElapsedSeconds + _stopwatch.elapsed.inSeconds,
      snapshotJson: snapshotJson,
      attempts: submission.attempts,
    );

    if (!mounted) return;
    context.pushReplacement('/results/$sessionId');
  }

  Future<bool> _confirmExit() async {
    final l10n = AppLocalizations.of(context);
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(l10n.exerciseExitTitle),
        content: Text(l10n.exerciseExitBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.exerciseExitStay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.exerciseExitLeave),
          ),
        ],
      ),
    );
    if (shouldLeave == true) {
      _stopwatch.stop();
      _ticker?.cancel();
      await _enqueueSaveInProgress();
      return true;
    }
    return false;
  }

  void _exitExercise() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/library');
    }
  }

  String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _lookupWord(String word) {
    final entry = _textEntry;
    if (entry == null) return;
    showWiktionaryDefinitionSheet(
      context,
      word: word,
      textLanguageCode: entry.languageCode,
      sourceTextId: entry.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readingTheme = context.readingTheme;
    final fontScale = ref.watch(
      appPreferencesProvider.select((s) => s.fontScale),
    );

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null ||
        _payload == null ||
        _textEntry == null ||
        _pack == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_error ?? 'Unable to load exercise'),
          ),
        ),
      );
    }

    final total = _payload!.itemCount;
    final progressValue =
        total > 0 ? (_progressDone / total).clamp(0.0, 1.0) : 0.0;
    final partSuffix = _partCount > 1
        ? ' · ${l10n.partIndicator(_partIndex + 1, _partCount)}'
        : '';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmExit() && context.mounted) {
          _exitExercise();
        }
      },
      child: Scaffold(
        backgroundColor: readingTheme.paperBg,
        appBar: AppBar(
          backgroundColor: readingTheme.paperBg,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              if (await _confirmExit() && context.mounted) {
                _exitExercise();
              }
            },
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _textEntry!.title,
                style: Theme.of(context).textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${l10n.exerciseProgress(_progressDone, total)} · ${_formatDuration(_elapsedSeconds)}$partSuffix',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: readingTheme.paperMuted,
                    ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _showOriginal = !_showOriginal;
                  if (_showOriginal) _originalViewed = true;
                });
                if (_showOriginal) {
                  _hasInteracted = true;
                  unawaited(_enqueueSaveInProgress());
                }
              },
              icon: Icon(
                _showOriginal
                    ? Icons.edit_note_rounded
                    : Icons.visibility_outlined,
                size: 18,
              ),
              label: Text(
                _showOriginal ? l10n.exerciseShowTest : l10n.exerciseShowOriginal,
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: progressValue, minHeight: 4),
          ),
        ),
        body: _showOriginal
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  InteractiveReaderText(
                    body: _partBody,
                    baseStyle: TextStyle(
                      fontSize: 17 * fontScale,
                      height: 1.65,
                      color: readingTheme.paperText,
                    ),
                    onWordTap: _lookupWord,
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 8),
                  SourceAttributionFooter(
                    sourceName: _textEntry!.sourceName,
                    license: _textEntry!.license,
                    sourceUrl: _textEntry!.sourceUrl,
                  ),
                ],
              )
            : Column(
                children: [
                  Expanded(
                    child: switch (_payload!) {
                      final ClozeExercise cloze => ClozeExerciseView(
                          exercise: cloze,
                          pack: _pack!,
                          config: _activeConfig,
                          fontScale: fontScale,
                          initialProgress: _initialProgress is ClozeProgressSnapshot
                              ? _initialProgress! as ClozeProgressSnapshot
                              : null,
                          onProgressSnapshotChanged: _onProgressSnapshotChanged,
                          onWordTap: _lookupWord,
                          onProgressChanged: (done) {
                            if (done != _progressDone) {
                              setState(() => _progressDone = done);
                            }
                          },
                          onComplete: _handleComplete,
                        ),
                      final ParagraphOrderExercise para => ParagraphOrderView(
                          exercise: para,
                          fontScale: fontScale,
                          initialProgress:
                              _initialProgress is SequenceOrderProgressSnapshot
                                  ? _initialProgress!
                                      as SequenceOrderProgressSnapshot
                                  : null,
                          onProgressSnapshotChanged: _onProgressSnapshotChanged,
                          onWordTap: _lookupWord,
                          onProgressChanged: (done) {
                            if (done != _progressDone) {
                              setState(() => _progressDone = done);
                            }
                          },
                          onComplete: _handleComplete,
                        ),
                      final SentenceOrderExercise sent => SentenceOrderView(
                          exercise: sent,
                          fontScale: fontScale,
                          initialProgress:
                              _initialProgress is SequenceOrderProgressSnapshot
                                  ? _initialProgress!
                                      as SequenceOrderProgressSnapshot
                                  : null,
                          onProgressSnapshotChanged: _onProgressSnapshotChanged,
                          onWordTap: _lookupWord,
                          onProgressChanged: (done) {
                            if (done != _progressDone) {
                              setState(() => _progressDone = done);
                            }
                          },
                          onComplete: _handleComplete,
                        ),
                      final WordOrderExercise words => WordOrderView(
                          exercise: words,
                          fontScale: fontScale,
                          initialProgress:
                              _initialProgress is WordOrderProgressSnapshot
                                  ? _initialProgress! as WordOrderProgressSnapshot
                                  : null,
                          onProgressSnapshotChanged: _onProgressSnapshotChanged,
                          onWordTap: _lookupWord,
                          onProgressChanged: (done) {
                            if (done != _progressDone) {
                              setState(() => _progressDone = done);
                            }
                          },
                          onComplete: _handleComplete,
                        ),
                    },
                  ),
                  if ((_textEntry!.sourceUrl?.trim().isNotEmpty ?? false) ||
                      _textEntry!.sourceName.trim().isNotEmpty)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: readingTheme.paperBg,
                        border: Border(
                          top: BorderSide(
                            color: Theme.of(context)
                                .colorScheme
                                .outlineVariant
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                      child: SafeArea(
                        top: false,
                        child: SourceAttributionFooter(
                          compact: true,
                          sourceTitle: _textEntry!.title,
                          sourceName: _textEntry!.sourceName,
                          license: _textEntry!.license,
                          sourceUrl: _textEntry!.sourceUrl,
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
