import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/engines/vocab_practice_engine.dart';
import '../../../domain/engines/vocab_scheduler.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pronunciation_player.dart';
import 'local_word_detail_sheet.dart';

class VocabPracticeScreen extends ConsumerStatefulWidget {
  const VocabPracticeScreen({
    super.key,
    required this.config,
  });

  final VocabPracticeConfig config;

  @override
  ConsumerState<VocabPracticeScreen> createState() =>
      _VocabPracticeScreenState();
}

class _VocabPracticeScreenState extends ConsumerState<VocabPracticeScreen> {
  late final PronunciationPlayer _player;
  StreamSubscription<bool>? _playingSub;
  final TextEditingController _typeController = TextEditingController();
  final FocusNode _typeFocusNode = FocusNode();

  bool _loading = true;
  bool _finished = false;
  bool _audioPlaying = false;
  bool _audioLoading = false;

  List<VocabPracticeQuestion> _queue = const [];
  final Set<int> _requeuedWordIds = {};
  final Set<int> _missedWordIds = {};
  final Map<int, VocabPracticeCard> _cardsById = {};
  int _currentIndex = 0;
  int _reviewedCount = 0;
  int _correctCount = 0;

  // Per-question state
  bool _flashcardRevealed = false;
  bool _submittingRating = false;
  String? _selectedChoice;
  bool _typeAnswered = false;
  bool _typeWasCorrect = false;
  int _hintChars = 0;

  @override
  void initState() {
    super.initState();
    _player = ref.read(pronunciationPlayerProvider);
    _playingSub = _player.playingStream.listen((playing) {
      if (mounted) {
        setState(() => _audioPlaying = playing);
      }
    });
    Future.microtask(_loadSession);
  }

  @override
  void dispose() {
    _playingSub?.cancel();
    unawaited(_player.stop());
    _typeController.dispose();
    _typeFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSession({List<int>? overrideFixedWordIds}) async {
    setState(() {
      _loading = true;
      _finished = false;
      _queue = const [];
      _requeuedWordIds.clear();
      _missedWordIds.clear();
      _cardsById.clear();
      _currentIndex = 0;
      _reviewedCount = 0;
      _correctCount = 0;
      _resetQuestionState();
    });

    final db = ref.read(appDatabaseProvider);
    final rawWords =
        await db.getDictionaryWordsForLanguage(widget.config.languageCode);
    final allCards = rawWords.map((w) => w.toPracticeCard()).toList();
    final selected = VocabPracticeEngine.filterAndPrioritize(
      allCards,
      scope: widget.config.scope,
      maxItems: widget.config.maxItems,
      fixedWordIds: overrideFixedWordIds ?? widget.config.fixedWordIds,
    );
    final questions = VocabPracticeEngine.buildQuestions(
      selected: selected,
      distractorPool: allCards,
      config: widget.config,
    );

    if (!mounted) return;
    setState(() {
      _queue = questions;
      for (final card in allCards) {
        _cardsById[card.wordId] = card;
      }
      _loading = false;
      _finished = questions.isEmpty;
    });
  }

  void _resetQuestionState() {
    _flashcardRevealed = false;
    _submittingRating = false;
    _selectedChoice = null;
    _typeAnswered = false;
    _typeWasCorrect = false;
    _hintChars = 0;
    _typeController.clear();
  }

  Future<void> _toggleAudio(List<String> audioUrls) async {
    if (audioUrls.isEmpty || _audioLoading) return;
    if (_audioPlaying) {
      await _player.stop();
      return;
    }
    setState(() => _audioLoading = true);
    final ok = await _player.play(audioUrls);
    if (!mounted) return;
    setState(() => _audioLoading = false);
    if (!ok) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.dictionaryAudioError)));
    }
  }

  Future<void> _persistRating(VocabPracticeCard card, ReviewRating rating) async {
    final result = VocabScheduler.schedule(card.reviewState, rating);
    await ref.read(appDatabaseProvider).recordDictionaryWordReview(
          wordId: card.wordId,
          repetitions: result.repetitions,
          intervalDays: result.intervalDays,
          easeFactor: result.easeFactor,
          nextReviewAt: result.nextReviewAt,
          reviewedAt: result.reviewedAt,
          wasCorrect: result.wasCorrect,
        );
    _cardsById[card.wordId] = VocabPracticeCard(
      wordId: card.wordId,
      headword: card.headword,
      normalizedWord: card.normalizedWord,
      languageCode: card.languageCode,
      partOfSpeech: card.partOfSpeech,
      ipa: card.ipa,
      primaryDefinition: card.primaryDefinition,
      personalNote: card.personalNote,
      exampleSentence: card.exampleSentence,
      audioUrls: card.audioUrls,
      isFavorite: card.isFavorite,
      createdAt: card.createdAt,
      reviewState: VocabReviewState(
        repetitions: result.repetitions,
        intervalDays: result.intervalDays,
        easeFactor: result.easeFactor,
        correctCount: card.reviewState.correctCount + (result.wasCorrect ? 1 : 0),
        incorrectCount:
            card.reviewState.incorrectCount + (result.wasCorrect ? 0 : 1),
        nextReviewAt: result.nextReviewAt,
        lastReviewedAt: result.reviewedAt,
      ),
    );
  }

  Future<void> _rateFlashcard(ReviewRating rating) async {
    if (_submittingRating || _finished || _currentIndex >= _queue.length) return;
    setState(() => _submittingRating = true);
    try {
      final current = _queue[_currentIndex];
      final wasCorrect = rating != ReviewRating.again;
      await _persistRating(current.card, rating);

      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final updatedQueue = List<VocabPracticeQuestion>.from(_queue);
      var requeued = false;
      if (rating == ReviewRating.again &&
          _requeuedWordIds.add(current.card.wordId)) {
        updatedQueue.add(
          VocabPracticeQuestion(
            card: _cardsById[current.card.wordId] ?? current.card,
            prompt: current.prompt,
            expectedAnswer: current.expectedAnswer,
            choices: current.choices,
            maskedExample: current.maskedExample,
          ),
        );
        requeued = true;
      }

      if (requeued) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.vocabPracticeRequeuedNotice)),
          );
      }

      setState(() {
        _queue = updatedQueue;
        _reviewedCount++;
        if (wasCorrect) {
          _correctCount++;
        } else {
          _missedWordIds.add(current.card.wordId);
        }
        _advanceOrFinish();
      });
    } finally {
      if (mounted && _submittingRating) {
        setState(() => _submittingRating = false);
      }
    }
  }

  Future<void> _selectMultipleChoice(String choice) async {
    if (_selectedChoice != null) return;
    final current = _queue[_currentIndex];
    final isCorrect =
        choice.trim().toLowerCase() == current.expectedAnswer.trim().toLowerCase();
    setState(() {
      _selectedChoice = choice;
      _reviewedCount++;
      if (isCorrect) {
        _correctCount++;
      } else {
        _missedWordIds.add(current.card.wordId);
      }
    });
    await _persistRating(
      current.card,
      isCorrect ? ReviewRating.good : ReviewRating.again,
    );
  }

  Future<void> _checkTypeIn() async {
    if (_typeAnswered) return;
    final current = _queue[_currentIndex];
    final isCorrect = VocabPracticeEngine.checkTypedAnswer(
      _typeController.text,
      current.expectedAnswer,
      caseSensitive: widget.config.caseSensitive,
    );
    setState(() {
      _typeAnswered = true;
      _typeWasCorrect = isCorrect;
      _reviewedCount++;
      if (isCorrect) {
        _correctCount++;
      } else {
        _missedWordIds.add(current.card.wordId);
      }
    });
    final rating = isCorrect
        ? (_hintChars > 0 ? ReviewRating.hard : ReviewRating.good)
        : ReviewRating.again;
    await _persistRating(current.card, rating);
  }

  Future<void> _revealTypeIn() async {
    if (_typeAnswered) return;
    final current = _queue[_currentIndex];
    setState(() {
      _typeAnswered = true;
      _typeWasCorrect = false;
      _reviewedCount++;
      _missedWordIds.add(current.card.wordId);
    });
    await _persistRating(current.card, ReviewRating.again);
  }

  void _advanceOrFinish() {
    unawaited(_player.stop());
    if (_currentIndex + 1 >= _queue.length) {
      _finished = true;
    } else {
      _currentIndex++;
      _resetQuestionState();
    }
  }

  Future<bool> _confirmExit() async {
    if (_finished || _reviewedCount == 0 || _queue.isEmpty) {
      return true;
    }
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(l10n.vocabPracticeExitTitle),
        content: Text(l10n.vocabPracticeExitBody),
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
    return leave ?? false;
  }

  void _exitPractice() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dictionary');
    }
  }

  String _intervalLabel(
    AppLocalizations l10n,
    VocabReviewState state,
    ReviewRating rating,
  ) {
    final days = VocabScheduler.previewIntervalDays(state, rating);
    if (days <= 0) return l10n.vocabPracticeIntervalNow;
    return l10n.vocabPracticeIntervalDays(days);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(pronunciationPlayerProvider);
    final l10n = AppLocalizations.of(context);
    final readingTheme = context.readingTheme;

    if (_loading) {
      return Scaffold(
        backgroundColor: readingTheme.paperBg,
        appBar: AppBar(
          backgroundColor: readingTheme.paperBg,
          title: Text(l10n.vocabPracticeTitle),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_queue.isEmpty) {
      return Scaffold(
        backgroundColor: readingTheme.paperBg,
        appBar: AppBar(
          backgroundColor: readingTheme.paperBg,
          title: Text(l10n.vocabPracticeTitle),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 48,
                  color: readingTheme.paperMuted,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.vocabPracticeNoWordsForFilter,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _exitPractice,
                  child: Text(l10n.vocabPracticeBackToDictionary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_finished) {
      return _buildSummary(context, l10n);
    }

    final current = _queue[_currentIndex];
    final progress = (_currentIndex + 1) / _queue.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmExit();
        if (leave && mounted) {
          _exitPractice();
        }
      },
      child: Scaffold(
        backgroundColor: readingTheme.paperBg,
        appBar: AppBar(
          backgroundColor: readingTheme.paperBg,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              final leave = await _confirmExit();
              if (leave && mounted) {
                _exitPractice();
              }
            },
          ),
          title: Text(
            l10n.exerciseProgress(_currentIndex + 1, _queue.length),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: progress),
          ),
        ),
        body: SafeArea(
          child: switch (widget.config.mode) {
            VocabPracticeMode.flashcards => _buildFlashcardView(context, l10n, current),
            VocabPracticeMode.multipleChoice =>
              _buildMultipleChoiceView(context, l10n, current),
            VocabPracticeMode.typeIn => _buildTypeInView(context, l10n, current),
          },
        ),
      ),
    );
  }

  Widget _buildAudioButton(AppLocalizations l10n, VocabPracticeCard card) {
    if (!card.hasAudio) return const SizedBox.shrink();
    return IconButton.filledTonal(
      tooltip: l10n.dictionaryPlayPronunciation,
      onPressed: () => _toggleAudio(card.audioUrls),
      icon: _audioLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(_audioPlaying ? Icons.stop_rounded : Icons.volume_up_rounded),
    );
  }

  Widget _buildFlashcardView(
    BuildContext context,
    AppLocalizations l10n,
    VocabPracticeQuestion question,
  ) {
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final card = question.card;
    final isWordPrompt =
        widget.config.direction == VocabPracticeDirection.wordToDefinition;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (!_flashcardRevealed) {
                  setState(() => _flashcardRevealed = true);
                }
              },
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (card.partOfSpeech != null &&
                          card.partOfSpeech!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            card.partOfSpeech!,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        question.prompt,
                        textAlign: TextAlign.center,
                        style: isWordPrompt
                            ? theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: readingTheme.paperText,
                              )
                            : theme.textTheme.titleLarge?.copyWith(
                                height: 1.4,
                                color: readingTheme.paperText,
                              ),
                      ),
                      if (isWordPrompt &&
                          card.ipa != null &&
                          card.ipa!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          card.ipa!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: readingTheme.paperMuted,
                          ),
                        ),
                      ],
                      if (isWordPrompt || _flashcardRevealed) ...[
                        const SizedBox(height: 8),
                        _buildAudioButton(l10n, card),
                      ],
                      if (!_flashcardRevealed) ...[
                        const SizedBox(height: 28),
                        Text(
                          l10n.vocabPracticeTapToReveal,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: readingTheme.paperMuted,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 16),
                        Text(
                          question.expectedAnswer,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                            height: 1.4,
                          ),
                        ),
                        if (card.personalNote != null &&
                            card.personalNote!.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            '${l10n.dictionaryPersonalNoteLabel}: ${card.personalNote!}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: readingTheme.paperText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        if (card.exampleSentence != null &&
                            card.exampleSentence!.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            '“${card.exampleSentence!}”',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: readingTheme.paperMuted,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!_flashcardRevealed)
            FilledButton(
              onPressed: () => setState(() => _flashcardRevealed = true),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(l10n.vocabPracticeShowAnswer),
              ),
            )
          else
            Row(
              children: [
                for (final (rating, label, color) in [
                  (
                    ReviewRating.again,
                    l10n.vocabPracticeRatingAgain,
                    readingTheme.wrongFg,
                  ),
                  (
                    ReviewRating.hard,
                    l10n.vocabPracticeRatingHard,
                    readingTheme.hintFg,
                  ),
                  (
                    ReviewRating.good,
                    l10n.vocabPracticeRatingGood,
                    readingTheme.correctFg,
                  ),
                  (
                    ReviewRating.easy,
                    l10n.vocabPracticeRatingEasy,
                    theme.colorScheme.primary,
                  ),
                ]) ...[
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: OutlinedButton(
                        onPressed:
                            _submittingRating ? null : () => _rateFlashcard(rating),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          foregroundColor: color,
                          side: BorderSide(color: color.withValues(alpha: 0.6)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              _intervalLabel(l10n, card.reviewState, rating),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildMultipleChoiceView(
    BuildContext context,
    AppLocalizations l10n,
    VocabPracticeQuestion question,
  ) {
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final card = question.card;
    final answered = _selectedChoice != null;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  if (card.partOfSpeech != null &&
                      card.partOfSpeech!.isNotEmpty) ...[
                    Chip(
                      label: Text(card.partOfSpeech!),
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    question.prompt,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: readingTheme.paperText,
                    ),
                  ),
                  if (widget.config.direction ==
                          VocabPracticeDirection.wordToDefinition &&
                      card.hasAudio) ...[
                    const SizedBox(height: 8),
                    _buildAudioButton(l10n, card),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                for (final choice in question.choices) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildChoiceTile(
                      context,
                      choice: choice,
                      expected: question.expectedAnswer,
                      selected: _selectedChoice,
                    ),
                  ),
                ],
                if (answered &&
                    card.personalNote != null &&
                    card.personalNote!.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.dictionaryPersonalNoteLabel}: ${card.personalNote!}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: readingTheme.paperMuted,
                    ),
                  ),
                ],
                if (answered &&
                    card.exampleSentence != null &&
                    card.exampleSentence!.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '“${card.exampleSentence!}”',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: readingTheme.paperMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (answered)
            FilledButton(
              onPressed: () => setState(_advanceOrFinish),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  _currentIndex + 1 >= _queue.length
                      ? l10n.exerciseFinish
                      : l10n.exerciseNext,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChoiceTile(
    BuildContext context, {
    required String choice,
    required String expected,
    required String? selected,
  }) {
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final answered = selected != null;
    final isExpected =
        choice.trim().toLowerCase() == expected.trim().toLowerCase();
    final isSelected = selected == choice;

    Color? bgColor;
    Color? fgColor;
    Color? borderColor;
    if (answered) {
      if (isExpected) {
        bgColor = readingTheme.correctBg;
        fgColor = readingTheme.correctFg;
        borderColor = readingTheme.correctFg;
      } else if (isSelected) {
        bgColor = readingTheme.wrongBg;
        fgColor = readingTheme.wrongFg;
        borderColor = readingTheme.wrongFg;
      }
    }

    return OutlinedButton(
      onPressed: answered ? null : () => _selectMultipleChoice(choice),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        backgroundColor: bgColor,
        foregroundColor: fgColor ?? readingTheme.paperText,
        disabledBackgroundColor: bgColor,
        disabledForegroundColor: fgColor ?? readingTheme.paperMuted,
        side: BorderSide(
          color: borderColor ?? theme.colorScheme.outlineVariant,
          width: (answered && (isExpected || isSelected)) ? 1.5 : 1,
        ),
      ),
      child: Text(
        choice,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: fgColor ?? readingTheme.paperText,
          fontWeight: (answered && isExpected) ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildTypeInView(
    BuildContext context,
    AppLocalizations l10n,
    VocabPracticeQuestion question,
  ) {
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final card = question.card;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          if (card.partOfSpeech != null &&
                              card.partOfSpeech!.isNotEmpty) ...[
                            Chip(
                              label: Text(card.partOfSpeech!),
                              visualDensity: VisualDensity.compact,
                            ),
                            const SizedBox(height: 8),
                          ],
                          Text(
                            question.prompt,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: readingTheme.paperText,
                            ),
                          ),
                          if (card.personalNote != null &&
                              card.personalNote!.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              '${l10n.dictionaryPersonalNoteLabel}: ${card.personalNote!}',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: readingTheme.paperMuted,
                              ),
                            ),
                          ],
                          if (question.maskedExample != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              '“${question.maskedExample!}”',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: readingTheme.paperMuted,
                              ),
                            ),
                          ],
                          if (card.hasAudio) ...[
                            const SizedBox(height: 8),
                            _buildAudioButton(l10n, card),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_hintChars > 0 && !_typeAnswered) ...[
                    Text(
                      VocabPracticeEngine.buildHintText(
                        question.expectedAnswer,
                        _hintChars,
                      ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        letterSpacing: 2,
                        color: readingTheme.hintFg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _typeController,
                    focusNode: _typeFocusNode,
                    enabled: !_typeAnswered,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _checkTypeIn(),
                    decoration: InputDecoration(
                      hintText: l10n.vocabPracticeTypeAnswerHint,
                    ),
                  ),
                  if (_typeAnswered) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _typeWasCorrect
                            ? readingTheme.correctBg
                            : readingTheme.wrongBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _typeWasCorrect
                                ? l10n.vocabPracticeCorrectFeedback
                                : l10n.vocabPracticeWrongFeedback(
                                    question.expectedAnswer,
                                  ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: _typeWasCorrect
                                  ? readingTheme.correctFg
                                  : readingTheme.wrongFg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (card.exampleSentence != null &&
                              card.exampleSentence!.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              '“${card.exampleSentence!}”',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: _typeWasCorrect
                                    ? readingTheme.correctFg
                                    : readingTheme.wrongFg,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (!_typeAnswered)
            Row(
              children: [
                OutlinedButton(
                  onPressed: () {
                    final maxLen = question.expectedAnswer.length;
                    if (_hintChars < maxLen) {
                      setState(() => _hintChars++);
                    }
                  },
                  child: Text(l10n.exerciseHint),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _revealTypeIn,
                  child: Text(l10n.vocabPracticeRevealAnswer),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: _checkTypeIn,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(l10n.exerciseCheck),
                    ),
                  ),
                ),
              ],
            )
          else
            FilledButton(
              onPressed: () => setState(_advanceOrFinish),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  _currentIndex + 1 >= _queue.length
                      ? l10n.exerciseFinish
                      : l10n.exerciseNext,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final accuracy = _reviewedCount > 0
        ? ((_correctCount / _reviewedCount) * 100).round()
        : 0;
    final missedCards = _missedWordIds
        .map((id) => _cardsById[id])
        .whereType<VocabPracticeCard>()
        .toList();

    return Scaffold(
      backgroundColor: readingTheme.paperBg,
      appBar: AppBar(
        backgroundColor: readingTheme.paperBg,
        title: Text(l10n.vocabPracticeSummaryTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            '$accuracy%',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.vocabPracticeSummaryAccuracy,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            '$_reviewedCount',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.vocabPracticeSummaryReviewed,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.vocabPracticeMissedWords,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (missedCards.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.vocabPracticeAllCorrect),
                ),
              )
            else
              for (final card in missedCards)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      card.headword,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      card.personalNote != null && card.personalNote!.isNotEmpty
                          ? '${card.primaryDefinition} · ${card.personalNote}'
                          : card.primaryDefinition,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            const SizedBox(height: 20),
            if (missedCards.isNotEmpty) ...[
              FilledButton.icon(
                onPressed: () => _loadSession(
                  overrideFixedWordIds: missedCards.map((c) => c.wordId).toList(),
                ),
                icon: const Icon(Icons.replay_rounded),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(l10n.vocabPracticePracticeMissed),
                ),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton(
              onPressed: _loadSession,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.vocabPracticePracticeAgain),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _exitPractice,
              child: Text(l10n.vocabPracticeBackToDictionary),
            ),
          ],
        ),
      ),
    );
  }
}
