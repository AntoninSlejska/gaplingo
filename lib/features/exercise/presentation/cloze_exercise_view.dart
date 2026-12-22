import 'package:drift/drift.dart' show Value;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/engines/exercise_generator.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../domain/models/exercise_model.dart';
import '../../../domain/models/exercise_progress.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/models/mistake_review.dart';
import '../../../l10n/app_localizations.dart';
import 'exercise_runner_screen.dart';

enum _BlankState { empty, pending, correct, wrong }

class ClozeExerciseView extends StatefulWidget {
  const ClozeExerciseView({
    super.key,
    required this.exercise,
    required this.pack,
    required this.config,
    required this.fontScale,
    required this.onWordTap,
    required this.onProgressChanged,
    required this.onComplete,
    this.initialProgress,
    this.onProgressSnapshotChanged,
  });

  final ClozeExercise exercise;
  final LanguagePack pack;
  final ExerciseConfig config;
  final double fontScale;
  final ValueChanged<String> onWordTap;
  final ValueChanged<int> onProgressChanged;
  final ValueChanged<ExerciseSubmission> onComplete;
  final ClozeProgressSnapshot? initialProgress;
  final ValueChanged<ClozeProgressSnapshot>? onProgressSnapshotChanged;

  @override
  State<ClozeExerciseView> createState() => _ClozeExerciseViewState();
}

class _ClozeExerciseViewState extends State<ClozeExerciseView> {
  late final Map<int, int> _tokenToBlankIndex;
  late final List<String> _answers;
  late final List<_BlankState> _states;
  late final List<int> _attempts;
  late final List<bool> _usedHints;
  late final List<bool?> _firstTryCorrect;
  late final List<String?> _firstWrongAnswers;

  // Tracks which wordBank index (if any) is placed into each blank
  late final List<int?> _placedBankIndex;

  int _activeBlankIndex = 0;
  bool _checkedAll = false;

  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  final Map<int, TapGestureRecognizer> _wordRecognizers = {};

  @override
  void initState() {
    super.initState();
    final count = widget.exercise.blanks.length;
    _tokenToBlankIndex = {
      for (final b in widget.exercise.blanks) b.tokenIndex: b.index,
    };
    final initial = widget.initialProgress;
    if (initial != null && count > 0 && initial.matchesLength(count)) {
      final bankLen = widget.exercise.wordBank.length;
      _answers = List<String>.from(initial.answers);
      _states = initial.states
          .map(
            (name) => _BlankState.values.firstWhere(
              (s) => s.name == name,
              orElse: () => _BlankState.empty,
            ),
          )
          .toList();
      _attempts = List<int>.from(initial.attempts);
      _usedHints = List<bool>.from(initial.usedHints);
      _firstTryCorrect = List<bool?>.from(initial.firstTryCorrect);
      _firstWrongAnswers = List<String?>.from(initial.firstWrongAnswers);
      _placedBankIndex = initial.placedBankIndex
          .map((idx) => (idx != null && idx >= 0 && idx < bankLen) ? idx : null)
          .toList();
      _activeBlankIndex = initial.activeBlankIndex.clamp(0, count - 1);
      _checkedAll = initial.checkedAll;
    } else {
      _answers = List<String>.filled(count, '');
      _states = List<_BlankState>.filled(count, _BlankState.empty);
      _attempts = List<int>.filled(count, 0);
      _usedHints = List<bool>.filled(count, false);
      _firstTryCorrect = List<bool?>.filled(count, null);
      _firstWrongAnswers = List<String?>.filled(count, null);
      _placedBankIndex = List<int?>.filled(count, null);
    }
    _rebuildWordRecognizers();
    _syncControllerToActiveBlank();
  }

  @override
  void didUpdateWidget(covariant ClozeExerciseView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise != widget.exercise) {
      _disposeWordRecognizers();
      _rebuildWordRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeWordRecognizers();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _disposeWordRecognizers() {
    for (final recognizer in _wordRecognizers.values) {
      recognizer.dispose();
    }
    _wordRecognizers.clear();
  }

  void _rebuildWordRecognizers() {
    final tokens = widget.exercise.tokens;
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (_tokenToBlankIndex.containsKey(i) || !token.isWord) continue;
      final word = token.text;
      _wordRecognizers[i] = TapGestureRecognizer()
        ..onTap = () => widget.onWordTap(word);
    }
  }

  void _syncControllerToActiveBlank() {
    if (_answers.isEmpty) return;
    _textController.text = _answers[_activeBlankIndex];
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: _textController.text.length),
    );
  }

  void _selectBlank(int index) {
    setState(() {
      _activeBlankIndex = index;
      _syncControllerToActiveBlank();
    });
    _emitSnapshot();
    if (widget.exercise.inputMode == ClozeInputMode.typeIn) {
      _focusNode.requestFocus();
    }
  }

  void _submitAnswerForBlank(
    int blankIndex,
    String rawValue, {
    int? bankChipIndex,
  }) {
    if (blankIndex < 0 || blankIndex >= widget.exercise.blanks.length) return;
    final blank = widget.exercise.blanks[blankIndex];
    final trimmed = rawValue.trim();

    if (trimmed.isEmpty) {
      setState(() {
        _answers[blankIndex] = '';
        _placedBankIndex[blankIndex] = null;
        _states[blankIndex] = _BlankState.empty;
      });
      _notifyProgress();
      return;
    }

    final isMatch = ExerciseGenerator.checkBlankAnswer(
      trimmed,
      blank,
      caseSensitive: widget.config.caseSensitive,
    );

    final normalizedAnswer = blank.visiblePrefix.isNotEmpty &&
            !ExerciseGenerator.checkAnswer(
              trimmed,
              blank.expected,
              caseSensitive: widget.config.caseSensitive,
            ) &&
            ExerciseGenerator.checkAnswer(
              trimmed,
              '${blank.visiblePrefix}${blank.expected}',
              caseSensitive: widget.config.caseSensitive,
            ) &&
            trimmed.length >= blank.visiblePrefix.length
        ? trimmed.substring(blank.visiblePrefix.length)
        : trimmed;

    setState(() {
      // If replacing a previously placed word-bank chip, release it first.
      if (bankChipIndex != null) {
        for (var i = 0; i < _placedBankIndex.length; i++) {
          if (_placedBankIndex[i] == bankChipIndex) {
            _placedBankIndex[i] = null;
            _answers[i] = '';
            _states[i] = _BlankState.empty;
          }
        }
      }

      _answers[blankIndex] = normalizedAnswer;
      _placedBankIndex[blankIndex] = bankChipIndex;
      _attempts[blankIndex]++;

      if (widget.config.instantFeedback) {
        _firstTryCorrect[blankIndex] ??= isMatch && !_usedHints[blankIndex];
        if (!isMatch) {
          _firstWrongAnswers[blankIndex] ??= normalizedAnswer;
        }
        _states[blankIndex] = isMatch ? _BlankState.correct : _BlankState.wrong;
        if (isMatch) {
          _advanceToNextUnsolved(blankIndex);
        }
      } else {
        _states[blankIndex] = _BlankState.pending;
        _checkedAll = false;
        _advanceToNextEmpty(blankIndex);
      }
      _syncControllerToActiveBlank();
    });

    _notifyProgress();
  }

  void _advanceToNextUnsolved(int fromIndex) {
    final total = widget.exercise.blanks.length;
    for (var offset = 1; offset <= total; offset++) {
      final candidate = (fromIndex + offset) % total;
      if (_states[candidate] != _BlankState.correct) {
        _activeBlankIndex = candidate;
        return;
      }
    }
  }

  void _advanceToNextEmpty(int fromIndex) {
    final total = widget.exercise.blanks.length;
    for (var offset = 1; offset <= total; offset++) {
      final candidate = (fromIndex + offset) % total;
      if (_answers[candidate].isEmpty) {
        _activeBlankIndex = candidate;
        return;
      }
    }
  }

  void _notifyProgress() {
    final doneCount = widget.config.instantFeedback
        ? _states.where((s) => s == _BlankState.correct).length
        : _answers.where((a) => a.trim().isNotEmpty).length;
    widget.onProgressChanged(doneCount);
    _emitSnapshot(doneCount: doneCount);
  }

  void _emitSnapshot({int? doneCount}) {
    final callback = widget.onProgressSnapshotChanged;
    if (callback == null) return;
    final resolvedDone = doneCount ??
        (widget.config.instantFeedback
            ? _states.where((s) => s == _BlankState.correct).length
            : _answers.where((a) => a.trim().isNotEmpty).length);
    callback(
      ClozeProgressSnapshot(
        answers: List<String>.from(_answers),
        states: _states.map((s) => s.name).toList(),
        attempts: List<int>.from(_attempts),
        usedHints: List<bool>.from(_usedHints),
        firstTryCorrect: List<bool?>.from(_firstTryCorrect),
        firstWrongAnswers: List<String?>.from(_firstWrongAnswers),
        placedBankIndex: List<int?>.from(_placedBankIndex),
        activeBlankIndex: _activeBlankIndex,
        checkedAll: _checkedAll,
        doneCount: resolvedDone,
      ),
    );
  }

  void _useHint() {
    final blank = widget.exercise.blanks[_activeBlankIndex];
    setState(() {
      _usedHints[_activeBlankIndex] = true;
      _firstTryCorrect[_activeBlankIndex] ??= false;
      if (_attempts[_activeBlankIndex] > 0) {
        _attempts[_activeBlankIndex]++;
      }
      _answers[_activeBlankIndex] = blank.expected;
      _states[_activeBlankIndex] = _BlankState.correct;
      if (widget.exercise.inputMode == ClozeInputMode.wordBank) {
        final chipIdx = _findAvailableBankIndex(blank.expected);
        _placedBankIndex[_activeBlankIndex] = chipIdx;
      }
      _advanceToNextUnsolved(_activeBlankIndex);
      _syncControllerToActiveBlank();
    });
    _notifyProgress();
  }

  int? _findAvailableBankIndex(String word) {
    for (var i = 0; i < widget.exercise.wordBank.length; i++) {
      if (widget.exercise.wordBank[i] == word &&
          !_placedBankIndex.contains(i)) {
        return i;
      }
    }
    return null;
  }

  void _checkAllAndMaybeFinish() {
    final blanks = widget.exercise.blanks;
    if (!widget.config.instantFeedback && !_checkedAll) {
      setState(() {
        _checkedAll = true;
        for (var i = 0; i < blanks.length; i++) {
          final ok = ExerciseGenerator.checkBlankAnswer(
            _answers[i],
            blanks[i],
            caseSensitive: widget.config.caseSensitive,
          );
          _firstTryCorrect[i] ??= ok && !_usedHints[i];
          if (!ok) {
            _firstWrongAnswers[i] ??= _answers[i].trim();
          }
          if (_attempts[i] == 0) _attempts[i] = 1;
          _states[i] = ok ? _BlankState.correct : _BlankState.wrong;
        }
      });
      _notifyProgress();
      return;
    }

    _finishExercise();
  }

  void _finishExercise() {
    final blanks = widget.exercise.blanks;
    var firstTryCount = 0;
    var finalCount = 0;
    var hintsCount = 0;
    final items = <AttemptItemsCompanion>[];

    for (var i = 0; i < blanks.length; i++) {
      final blank = blanks[i];
      final answer = _answers[i].trim();
      final isCorrect = ExerciseGenerator.checkBlankAnswer(
        answer,
        blank,
        caseSensitive: widget.config.caseSensitive,
      );
      final firstOk = _firstTryCorrect[i] ?? (isCorrect && !_usedHints[i]);
      if (firstOk) firstTryCount++;
      if (isCorrect) finalCount++;
      if (_usedHints[i]) hintsCount++;

      final expectedReport = blank.visiblePrefix.isNotEmpty
          ? '${blank.visiblePrefix}${blank.expected}'
          : blank.expected;
      final reportedRaw = isCorrect ? (_firstWrongAnswers[i] ?? answer) : answer;
      final userReport = MistakeReviewResolver.formatClozeAnswerReport(
        rawAnswer: reportedRaw,
        blank: blank,
        caseSensitive: widget.config.caseSensitive,
      );

      items.add(
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: i,
          expectedAnswer: expectedReport,
          userAnswer: userReport,
          isCorrect: isCorrect,
          usedHint: Value(_usedHints[i]),
          attemptsCount: Value(_attempts[i] == 0 ? 1 : _attempts[i]),
        ),
      );
    }

    widget.onComplete(
      ExerciseSubmission(
        correctFirstTry: firstTryCount,
        correctFinal: finalCount,
        hintsUsed: hintsCount,
        attempts: items,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readingTheme = context.readingTheme;
    final allCorrect = _states.every((s) => s == _BlankState.correct);
    final allFilled = _answers.every((a) => a.trim().isNotEmpty);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 17 * widget.fontScale,
                  height: 1.85,
                  color: readingTheme.paperText,
                ),
                children: _buildInlineSpans(context),
              ),
            ),
          ),
        ),
        _buildBottomControls(context, l10n, allCorrect, allFilled),
      ],
    );
  }

  List<InlineSpan> _buildInlineSpans(BuildContext context) {
    final tokens = widget.exercise.tokens;
    final spans = <InlineSpan>[];

    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      final blankIndex = _tokenToBlankIndex[i];
      if (blankIndex == null) {
        if (token.isWord) {
          spans.add(
            TextSpan(
              text: token.text,
              recognizer: _wordRecognizers[i],
              mouseCursor: SystemMouseCursors.click,
            ),
          );
        } else {
          spans.add(TextSpan(text: token.text));
        }
      } else {
        final blank = widget.exercise.blanks[blankIndex];
        final pill = _BlankPillWidget(
          index: blankIndex,
          answer: _answers[blankIndex],
          state: _states[blankIndex],
          isActive: blankIndex == _activeBlankIndex,
          acceptDrop: widget.exercise.inputMode == ClozeInputMode.wordBank,
          minWidth: blank.visiblePrefix.isEmpty ? 54 : 38,
          fontScale: widget.fontScale,
          onTap: () => _selectBlank(blankIndex),
          onAcceptWordBankDrop: (chipIndex) {
            final word = widget.exercise.wordBank[chipIndex];
            _submitAnswerForBlank(
              blankIndex,
              word,
              bankChipIndex: chipIndex,
            );
          },
        );

        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: blank.visiblePrefix.isNotEmpty
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        GestureDetector(
                          onTap: () => _selectBlank(blankIndex),
                          child: Text(
                            blank.visiblePrefix,
                            style: TextStyle(
                              fontSize: 17 * widget.fontScale,
                              height: 1.85,
                              color: context.readingTheme.paperText,
                            ),
                          ),
                        ),
                        pill,
                      ],
                    )
                  : pill,
            ),
          ),
        );
      }
    }
    return spans;
  }

  Widget _buildBottomControls(
    BuildContext context,
    AppLocalizations l10n,
    bool allCorrect,
    bool allFilled,
  ) {
    final theme = Theme.of(context);
    final activeBlank = widget.exercise.blanks[_activeBlankIndex];
    final showFinishAction =
        allCorrect || (widget.config.instantFeedback && allFilled) || _checkedAll;

    return Material(
      elevation: 4,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.exercise.inputMode == ClozeInputMode.multipleChoice)
                _buildMultipleChoiceTray(context, activeBlank),
              if (widget.exercise.inputMode == ClozeInputMode.wordBank)
                _buildWordBankTray(context, l10n),
              if (widget.exercise.inputMode == ClozeInputMode.typeIn)
                _buildTypeInDock(context, l10n),
              const SizedBox(height: 10),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _states[_activeBlankIndex] == _BlankState.correct
                        ? null
                        : _useHint,
                    icon: const Icon(Icons.lightbulb_outline, size: 18),
                    label: Text(l10n.exerciseHint),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: l10n.exercisePrev,
                    onPressed: () {
                      final prev = (_activeBlankIndex -
                              1 +
                              widget.exercise.blanks.length) %
                          widget.exercise.blanks.length;
                      _selectBlank(prev);
                    },
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: l10n.exerciseNext,
                    onPressed: () {
                      final next = (_activeBlankIndex + 1) %
                          widget.exercise.blanks.length;
                      _selectBlank(next);
                    },
                    icon: const Icon(Icons.chevron_right),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed:
                        showFinishAction ? _finishExercise : _checkAllAndMaybeFinish,
                    child: Text(
                      showFinishAction ? l10n.exerciseFinish : l10n.exerciseCheck,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMultipleChoiceTray(BuildContext context, ClozeBlank activeBlank) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: activeBlank.choices.map((choice) {
        final isSelected = _answers[_activeBlankIndex] == choice;
        return ActionChip(
          label: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text(
              choice,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          backgroundColor: isSelected
              ? Theme.of(context).colorScheme.primaryContainer
              : null,
          onPressed: _states[_activeBlankIndex] == _BlankState.correct
              ? null
              : () => _submitAnswerForBlank(_activeBlankIndex, choice),
        );
      }).toList(),
    );
  }

  Widget _buildWordBankTray(BuildContext context, AppLocalizations l10n) {
    final bank = widget.exercise.wordBank;
    final availableIndices = <int>[];
    for (var i = 0; i < bank.length; i++) {
      if (!_placedBankIndex.contains(i)) {
        availableIndices.add(i);
      }
    }

    if (availableIndices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          l10n.exerciseWordBankEmpty,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 112),
      child: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: availableIndices.map((chipIdx) {
              final word = bank[chipIdx];
              final chip = ActionChip(
                label: Text(word),
                onPressed: () => _submitAnswerForBlank(
                  _activeBlankIndex,
                  word,
                  bankChipIndex: chipIdx,
                ),
              );
              return Draggable<int>(
                data: chipIdx,
                feedback: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(20),
                  child: Chip(label: Text(word)),
                ),
                childWhenDragging: Opacity(opacity: 0.35, child: chip),
                child: chip,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeInDock(BuildContext context, AppLocalizations l10n) {
    final quickChars = widget.pack.quickChars;
    final activeBlank = widget.exercise.blanks[_activeBlankIndex];
    final hasPrefix = activeBlank.visiblePrefix.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (quickChars.isNotEmpty)
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: quickChars.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, idx) {
                final ch = quickChars[idx];
                return OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(38, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () {
                    final text = _textController.text;
                    final sel = _textController.selection;
                    final start = sel.start >= 0 ? sel.start : text.length;
                    final end = sel.end >= 0 ? sel.end : text.length;
                    final next = text.replaceRange(start, end, ch);
                    _textController.value = TextEditingValue(
                      text: next,
                      selection: TextSelection.collapsed(
                        offset: start + ch.length,
                      ),
                    );
                    _onTypeChanged(next);
                  },
                  child: Text(ch, style: const TextStyle(fontSize: 15)),
                );
              },
            ),
          ),
        if (quickChars.isNotEmpty) const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  prefixText: hasPrefix ? activeBlank.visiblePrefix : null,
                  prefixStyle: hasPrefix
                      ? TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        )
                      : null,
                  hintText: hasPrefix
                      ? l10n.exerciseTypeEndingHint
                      : l10n.exerciseTypeAnswerHint,
                  isDense: true,
                ),
                onChanged: _onTypeChanged,
                onSubmitted: (val) =>
                    _submitAnswerForBlank(_activeBlankIndex, val),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () =>
                  _submitAnswerForBlank(_activeBlankIndex, _textController.text),
              icon: const Icon(Icons.check),
            ),
          ],
        ),
      ],
    );
  }

  void _onTypeChanged(String val) {
    final blank = widget.exercise.blanks[_activeBlankIndex];
    if (widget.config.instantFeedback &&
        ExerciseGenerator.checkBlankAnswer(
          val,
          blank,
          caseSensitive: widget.config.caseSensitive,
        )) {
      _submitAnswerForBlank(_activeBlankIndex, val);
    } else if (!widget.config.instantFeedback) {
      setState(() {
        if (_states[_activeBlankIndex] == _BlankState.wrong) {
          _attempts[_activeBlankIndex]++;
        }
        _answers[_activeBlankIndex] = val;
        _states[_activeBlankIndex] =
            val.trim().isEmpty ? _BlankState.empty : _BlankState.pending;
        _checkedAll = false;
      });
      _notifyProgress();
    }
  }
}

class _BlankPillWidget extends StatelessWidget {
  const _BlankPillWidget({
    required this.index,
    required this.answer,
    required this.state,
    required this.isActive,
    required this.acceptDrop,
    this.minWidth = 54,
    required this.fontScale,
    required this.onTap,
    required this.onAcceptWordBankDrop,
  });

  final int index;
  final String answer;
  final _BlankState state;
  final bool isActive;
  final bool acceptDrop;
  final double minWidth;
  final double fontScale;
  final VoidCallback onTap;
  final ValueChanged<int> onAcceptWordBankDrop;

  @override
  Widget build(BuildContext context) {
    final readingTheme = context.readingTheme;
    final scheme = Theme.of(context).colorScheme;

    Color bg;
    Color fg;
    Color borderColor;

    switch (state) {
      case _BlankState.correct:
        bg = readingTheme.correctBg;
        fg = readingTheme.correctFg;
        borderColor = readingTheme.correctFg.withValues(alpha: 0.5);
      case _BlankState.wrong:
        bg = readingTheme.wrongBg;
        fg = readingTheme.wrongFg;
        borderColor = readingTheme.wrongFg;
      case _BlankState.pending:
        bg = scheme.secondaryContainer;
        fg = scheme.onSecondaryContainer;
        borderColor = isActive ? readingTheme.activeBlankBorder : scheme.outline;
      case _BlankState.empty:
        bg = isActive
            ? readingTheme.activeBlankBg
            : scheme.surfaceContainerHighest.withValues(alpha: 0.7);
        fg = isActive ? readingTheme.activeBlankBorder : readingTheme.paperMuted;
        borderColor =
            isActive ? readingTheme.activeBlankBorder : scheme.outlineVariant;
    }

    final pill = InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: BoxConstraints(minWidth: minWidth),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: borderColor,
            width: isActive ? 2 : 1,
          ),
        ),
        child: Text(
          answer.isEmpty ? '${index + 1}' : answer,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15 * fontScale,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );

    if (!acceptDrop) return pill;

    return DragTarget<int>(
      onAcceptWithDetails: (details) => onAcceptWordBankDrop(details.data),
      builder: (context, candidateData, _) {
        if (candidateData.isEmpty) return pill;
        return Transform.scale(scale: 1.07, child: pill);
      },
    );
  }
}
