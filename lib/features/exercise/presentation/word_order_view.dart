import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/exercise_model.dart';
import '../../../domain/models/exercise_progress.dart';
import '../../../domain/models/word_order_template.dart';
import '../../../l10n/app_localizations.dart';
import '../../dictionary/presentation/interactive_reader_text.dart';
import 'exercise_runner_screen.dart';

sealed class _WordOrderDragData {
  const _WordOrderDragData();
}

final class _PoolChipDragData extends _WordOrderDragData {
  const _PoolChipDragData(this.chipIdx);

  final int chipIdx;
}

final class _PlacedSlotDragData extends _WordOrderDragData {
  const _PlacedSlotDragData({
    required this.fromSlot,
    required this.chipIdx,
  });

  final int fromSlot;
  final int chipIdx;
}

class WordOrderView extends StatefulWidget {
  const WordOrderView({
    super.key,
    required this.exercise,
    required this.fontScale,
    required this.onWordTap,
    required this.onProgressChanged,
    required this.onComplete,
    this.initialProgress,
    this.onProgressSnapshotChanged,
  });

  final WordOrderExercise exercise;
  final double fontScale;
  final ValueChanged<String> onWordTap;
  final ValueChanged<int> onProgressChanged;
  final ValueChanged<ExerciseSubmission> onComplete;
  final WordOrderProgressSnapshot? initialProgress;
  final ValueChanged<WordOrderProgressSnapshot>? onProgressSnapshotChanged;

  @override
  State<WordOrderView> createState() => _WordOrderViewState();
}

class _WordOrderViewState extends State<WordOrderView> {
  int _currentSentenceIdx = 0;
  late List<int?> _slotChipIndices;
  int? _activeSlotIndex;
  bool? _currentSentenceCorrect;
  int _hintsUsed = 0;
  bool _currentUsedHint = false;
  int _currentAttempts = 0;
  String? _currentFirstWrongAnswer;

  final List<AttemptItemsCompanion> _recordedAttempts = [];
  final List<SavedWordOrderAttempt> _savedAttempts = [];
  int _firstTryCount = 0;
  int _finalCount = 0;

  WordOrderSentence get _sentence =>
      widget.exercise.sentences[_currentSentenceIdx];

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProgress;
    final total = widget.exercise.sentences.length;
    if (total == 0) {
      _slotChipIndices = <int?>[];
      return;
    }

    if (initial != null) {
      _currentSentenceIdx = initial.currentSentenceIdx.clamp(0, total - 1);
    }

    final sentence = widget.exercise.sentences[_currentSentenceIdx];
    final slotCount = sentence.expectedWords.length;
    final maxChip = sentence.shuffledWords.length;
    _slotChipIndices = List<int?>.filled(slotCount, null);

    if (initial != null) {
      final seen = <int>{};
      final savedSlots = initial.placedSlotIndices;
      if (savedSlots != null && savedSlots.length == slotCount) {
        for (var slot = 0; slot < slotCount; slot++) {
          final idx = savedSlots[slot];
          if (idx != null && idx >= 0 && idx < maxChip && seen.add(idx)) {
            _slotChipIndices[slot] = idx;
          }
        }
      } else {
        var slot = 0;
        for (final idx in initial.placedChipIndices) {
          if (slot >= slotCount) break;
          if (idx >= 0 && idx < maxChip && seen.add(idx)) {
            _slotChipIndices[slot] = idx;
            slot++;
          }
        }
      }
      _currentSentenceCorrect = initial.currentSentenceCorrect;
      _hintsUsed = initial.hintsUsed;
      _currentUsedHint = initial.currentUsedHint;
      _currentAttempts = initial.currentAttempts;
      _currentFirstWrongAnswer = initial.currentFirstWrongAnswer;
      _firstTryCount = initial.firstTryCount;
      _finalCount = initial.finalCount;
      for (final saved in initial.recordedAttempts) {
        _savedAttempts.add(saved);
        _recordedAttempts.add(
          AttemptItemsCompanion.insert(
            sessionId: 0,
            itemIndex: saved.itemIndex,
            expectedAnswer: saved.expectedAnswer,
            userAnswer: saved.userAnswer,
            isCorrect: saved.isCorrect,
            usedHint: Value(saved.usedHint),
            attemptsCount: Value(saved.attemptsCount),
          ),
        );
      }
    }

    _activeSlotIndex = _firstEmptySlot();
  }

  int? _firstEmptySlot({int startFrom = 0}) {
    final len = _slotChipIndices.length;
    if (len == 0) return null;
    final start = startFrom.clamp(0, len);
    for (var i = start; i < len; i++) {
      if (_slotChipIndices[i] == null) return i;
    }
    for (var i = 0; i < start; i++) {
      if (_slotChipIndices[i] == null) return i;
    }
    return null;
  }

  void _emitSnapshot() {
    final callback = widget.onProgressSnapshotChanged;
    if (callback == null) return;
    callback(
      WordOrderProgressSnapshot(
        currentSentenceIdx: _currentSentenceIdx,
        placedChipIndices: _slotChipIndices.whereType<int>().toList(),
        placedSlotIndices: List<int?>.from(_slotChipIndices),
        currentSentenceCorrect: _currentSentenceCorrect,
        hintsUsed: _hintsUsed,
        currentUsedHint: _currentUsedHint,
        currentAttempts: _currentAttempts,
        currentFirstWrongAnswer: _currentFirstWrongAnswer,
        firstTryCount: _firstTryCount,
        finalCount: _finalCount,
        recordedAttempts: List<SavedWordOrderAttempt>.from(_savedAttempts),
      ),
    );
  }

  void _selectSlot(int slotIdx) {
    if (slotIdx < 0 || slotIdx >= _slotChipIndices.length) return;
    if (_slotChipIndices[slotIdx] != null) return;
    setState(() {
      _activeSlotIndex = slotIdx;
    });
  }

  void _tapPoolChip(int chipIdx) {
    if (_slotChipIndices.contains(chipIdx)) return;
    final active = _activeSlotIndex;
    final targetSlot = (active != null &&
            active >= 0 &&
            active < _slotChipIndices.length &&
            _slotChipIndices[active] == null)
        ? active
        : _firstEmptySlot();
    if (targetSlot == null) return;
    setState(() {
      _slotChipIndices[targetSlot] = chipIdx;
      _activeSlotIndex = _firstEmptySlot(startFrom: targetSlot + 1);
      _currentSentenceCorrect = null;
    });
    _emitSnapshot();
  }

  void _placePoolChipAtSlot(int chipIdx, int targetSlot) {
    if (_slotChipIndices.contains(chipIdx)) return;
    if (targetSlot < 0 || targetSlot >= _slotChipIndices.length) return;
    setState(() {
      _slotChipIndices[targetSlot] = chipIdx;
      _activeSlotIndex = _firstEmptySlot(startFrom: targetSlot + 1);
      _currentSentenceCorrect = null;
    });
    _emitSnapshot();
  }

  void _removePlacedAt(int slotIdx) {
    if (slotIdx < 0 || slotIdx >= _slotChipIndices.length) return;
    setState(() {
      _slotChipIndices[slotIdx] = null;
      _activeSlotIndex = _firstEmptySlot();
      _currentSentenceCorrect = null;
    });
    _emitSnapshot();
  }

  void _movePlacedWord(int fromSlot, int toSlot) {
    setState(() {
      _slotChipIndices = WordOrderTemplate.moveWordInSlots(
        _slotChipIndices,
        fromSlot: fromSlot,
        toSlot: toSlot,
      );
      _activeSlotIndex = _firstEmptySlot();
      _currentSentenceCorrect = null;
    });
    _emitSnapshot();
  }

  bool get _isSentenceCorrect {
    if (_slotChipIndices.length != _sentence.expectedWords.length) {
      return false;
    }
    for (var i = 0; i < _slotChipIndices.length; i++) {
      final chipIdx = _slotChipIndices[i];
      if (chipIdx == null) return false;
      final word = _sentence.shuffledWords[chipIdx];
      if (word.toLowerCase() != _sentence.expectedWords[i].toLowerCase()) {
        return false;
      }
    }
    return true;
  }

  void _hintNextWord() {
    var validPrefixLen = 0;
    while (validPrefixLen < _slotChipIndices.length &&
        validPrefixLen < _sentence.expectedWords.length) {
      final chipIdx = _slotChipIndices[validPrefixLen];
      if (chipIdx == null) break;
      final placedWord = _sentence.shuffledWords[chipIdx];
      if (placedWord.toLowerCase() !=
          _sentence.expectedWords[validPrefixLen].toLowerCase()) {
        break;
      }
      validPrefixLen++;
    }

    if (validPrefixLen >= _sentence.expectedWords.length) return;
    final neededWord = _sentence.expectedWords[validPrefixLen];
    final validPrefixIndices = _slotChipIndices
        .sublist(0, validPrefixLen)
        .whereType<int>()
        .toList();

    int? matchIndex;
    for (var i = 0; i < _sentence.shuffledWords.length; i++) {
      if (!validPrefixIndices.contains(i) &&
          _sentence.shuffledWords[i] == neededWord) {
        matchIndex = i;
        break;
      }
    }
    if (matchIndex == null) {
      final neededLower = neededWord.toLowerCase();
      for (var i = 0; i < _sentence.shuffledWords.length; i++) {
        if (!validPrefixIndices.contains(i) &&
            _sentence.shuffledWords[i].toLowerCase() == neededLower) {
          matchIndex = i;
          break;
        }
      }
    }

    if (matchIndex == null) return;
    setState(() {
      _currentUsedHint = true;
      _hintsUsed++;
      for (var i = validPrefixLen; i < _slotChipIndices.length; i++) {
        _slotChipIndices[i] = null;
      }
      _slotChipIndices[validPrefixLen] = matchIndex;
      _activeSlotIndex = _firstEmptySlot();
      _currentSentenceCorrect = null;
    });
    _emitSnapshot();
  }

  void _checkOrAdvance() {
    final builtWords = _slotChipIndices
        .whereType<int>()
        .map((i) => _sentence.shuffledWords[i])
        .toList();
    final isMatch = _listsEqual(builtWords, _sentence.expectedWords);

    if (_currentSentenceCorrect != true && !isMatch) {
      setState(() {
        _currentAttempts++;
        _currentFirstWrongAnswer ??= builtWords.join(' ');
        _currentSentenceCorrect = false;
      });
      _emitSnapshot();
      return;
    }

    _currentAttempts++;
    final firstOk = _currentAttempts == 1 && !_currentUsedHint && isMatch;
    if (firstOk) _firstTryCount++;
    if (isMatch) _finalCount++;
    final recordedUserAnswer = isMatch
        ? (_currentFirstWrongAnswer ?? builtWords.join(' '))
        : builtWords.join(' ');

    final expectedSentence = _sentence.expectedWords.join(' ');
    _savedAttempts.add(
      SavedWordOrderAttempt(
        itemIndex: _currentSentenceIdx,
        expectedAnswer: expectedSentence,
        userAnswer: recordedUserAnswer,
        isCorrect: isMatch,
        usedHint: _currentUsedHint,
        attemptsCount: _currentAttempts,
      ),
    );
    _recordedAttempts.add(
      AttemptItemsCompanion.insert(
        sessionId: 0,
        itemIndex: _currentSentenceIdx,
        expectedAnswer: expectedSentence,
        userAnswer: recordedUserAnswer,
        isCorrect: isMatch,
        usedHint: Value(_currentUsedHint),
        attemptsCount: Value(_currentAttempts),
      ),
    );

    widget.onProgressChanged(_currentSentenceIdx + 1);

    if (_currentSentenceIdx + 1 >= widget.exercise.sentences.length) {
      widget.onComplete(
        ExerciseSubmission(
          correctFirstTry: _firstTryCount,
          correctFinal: _finalCount,
          hintsUsed: _hintsUsed,
          attempts: _recordedAttempts,
        ),
      );
    } else {
      setState(() {
        _currentSentenceIdx++;
        _slotChipIndices =
            List<int?>.filled(_sentence.expectedWords.length, null);
        _activeSlotIndex = _firstEmptySlot();
        _currentSentenceCorrect = null;
        _currentUsedHint = false;
        _currentAttempts = 0;
        _currentFirstWrongAnswer = null;
      });
      _emitSnapshot();
    }
  }

  bool _listsEqual(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].toLowerCase() != b[i].toLowerCase()) return false;
    }
    return true;
  }

  Widget _buildSlotWidget(BuildContext context, int slotIdx) {
    final readingTheme = context.readingTheme;
    final scheme = Theme.of(context).colorScheme;
    final chipIdx = _slotChipIndices[slotIdx];
    final isActive = chipIdx == null && slotIdx == _activeSlotIndex;

    return DragTarget<_WordOrderDragData>(
      key: ValueKey('word_order_slot_$slotIdx'),
      onWillAcceptWithDetails: (details) {
        return switch (details.data) {
          final _PlacedSlotDragData placed => placed.fromSlot != slotIdx,
          final _PoolChipDragData pool =>
            !_slotChipIndices.contains(pool.chipIdx),
        };
      },
      onAcceptWithDetails: (details) {
        switch (details.data) {
          case final _PlacedSlotDragData placed:
            _movePlacedWord(placed.fromSlot, slotIdx);
          case final _PoolChipDragData pool:
            _placePoolChipAtSlot(pool.chipIdx, slotIdx);
        }
      },
      builder: (context, candidateData, _) {
        final isHovered = candidateData.isNotEmpty;

        if (chipIdx == null) {
          final bg = isActive || isHovered
              ? readingTheme.activeBlankBg
              : scheme.surfaceContainerHighest.withValues(alpha: 0.7);
          final borderColor = isActive || isHovered
              ? readingTheme.activeBlankBorder
              : scheme.outlineVariant;
          final fg = isActive || isHovered
              ? readingTheme.activeBlankBorder
              : readingTheme.paperMuted;

          final slot = InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _selectSlot(slotIdx),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              constraints: BoxConstraints(minWidth: 40 * widget.fontScale),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: borderColor,
                  width: isActive || isHovered ? 2 : 1,
                ),
              ),
              child: Text(
                '___',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15 * widget.fontScale,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          );

          return isHovered ? Transform.scale(scale: 1.06, child: slot) : slot;
        }

        final word = _sentence.shuffledWords[chipIdx];
        final chip = InputChip(
          key: ValueKey('word_order_placed_$slotIdx'),
          label: Text(
            word,
            style: TextStyle(fontSize: 16 * widget.fontScale),
          ),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          side: isHovered
              ? BorderSide(color: readingTheme.activeBlankBorder, width: 2)
              : null,
          backgroundColor: isHovered ? readingTheme.activeBlankBg : null,
          onPressed: () => _removePlacedAt(slotIdx),
          onDeleted: () => _removePlacedAt(slotIdx),
        );

        final interactiveChip = Draggable<_WordOrderDragData>(
          data: _PlacedSlotDragData(fromSlot: slotIdx, chipIdx: chipIdx),
          feedback: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(20),
            child: Chip(
              label: Text(
                word,
                style: TextStyle(fontSize: 16 * widget.fontScale),
              ),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.35, child: chip),
          child: GestureDetector(
            onLongPress: () => widget.onWordTap(word),
            onSecondaryTap: () => widget.onWordTap(word),
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: chip,
            ),
          ),
        );

        return isHovered
            ? Transform.scale(scale: 1.06, child: interactiveChip)
            : interactiveChip;
      },
    );
  }

  List<InlineSpan> _buildSentenceSpans(
    BuildContext context,
    WordOrderTemplate template,
  ) {
    final spans = <InlineSpan>[];
    for (final segment in template.segments) {
      if (segment.isWordSlot) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
              child: _buildSlotWidget(context, segment.wordIndex!),
            ),
          ),
        );
      } else {
        spans.add(TextSpan(text: segment.text));
      }
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readingTheme = context.readingTheme;
    final total = widget.exercise.sentences.length;
    final allWordsPlaced = _slotChipIndices.every((idx) => idx != null);
    final template = WordOrderTemplate.fromSentence(_sentence);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              if (_currentSentenceIdx > 0) ...[
                InteractiveReaderText(
                  body: widget.exercise.sentences
                      .take(_currentSentenceIdx)
                      .map((s) => s.originalSentence)
                      .join(' '),
                  baseStyle: TextStyle(
                    fontSize: 15 * widget.fontScale,
                    height: 1.55,
                    color: readingTheme.paperMuted,
                  ),
                  onWordTap: widget.onWordTap,
                ),
                const Divider(height: 24),
              ],
              Text(
                l10n.exerciseSentenceProgress(_currentSentenceIdx + 1, total),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.exerciseSentenceInstruction,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: readingTheme.paperMuted,
                    ),
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(minHeight: 110),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _currentSentenceCorrect == false
                      ? readingTheme.wrongBg.withValues(alpha: 0.45)
                      : Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _currentSentenceCorrect == false
                        ? readingTheme.wrongFg
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 17 * widget.fontScale,
                      height: 1.9,
                      color: readingTheme.paperText,
                    ),
                    children: _buildSentenceSpans(context, template),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              DragTarget<_WordOrderDragData>(
                onWillAcceptWithDetails: (details) =>
                    details.data is _PlacedSlotDragData,
                onAcceptWithDetails: (details) {
                  if (details.data case final _PlacedSlotDragData placed) {
                    _removePlacedAt(placed.fromSlot);
                  }
                },
                builder: (context, _, _) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        List.generate(_sentence.shuffledWords.length, (idx) {
                      final used = _slotChipIndices.contains(idx);
                      final word = _sentence.shuffledWords[idx];
                      final actionChip = GestureDetector(
                        onLongPress:
                            used ? null : () => widget.onWordTap(word),
                        onSecondaryTap:
                            used ? null : () => widget.onWordTap(word),
                        child: ActionChip(
                          label: Text(
                            word,
                            style: TextStyle(
                              fontSize: 15.5 * widget.fontScale,
                              color: used ? Colors.transparent : null,
                            ),
                          ),
                          onPressed: used ? null : () => _tapPoolChip(idx),
                        ),
                      );

                      if (used) return actionChip;

                      return Draggable<_WordOrderDragData>(
                        data: _PoolChipDragData(idx),
                        feedback: Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(20),
                          child: Chip(
                            label: Text(
                              word,
                              style:
                                  TextStyle(fontSize: 15.5 * widget.fontScale),
                            ),
                          ),
                        ),
                        childWhenDragging:
                            Opacity(opacity: 0.35, child: actionChip),
                        child: actionChip,
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
        Material(
          elevation: 4,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _isSentenceCorrect ? null : _hintNextWord,
                    icon: const Icon(Icons.lightbulb_outline, size: 18),
                    label: Text(l10n.exerciseHint),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: allWordsPlaced ? _checkOrAdvance : null,
                    child: Text(
                      _currentSentenceIdx + 1 >= total
                          ? l10n.exerciseFinish
                          : l10n.exerciseNext,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
