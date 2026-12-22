import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/exercise_model.dart';
import '../../../domain/models/exercise_progress.dart';
import '../../../l10n/app_localizations.dart';
import '../../dictionary/presentation/interactive_reader_text.dart';
import 'exercise_runner_screen.dart';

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
  final List<int> _placedChipIndices = [];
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
    if (initial != null && total > 0) {
      _currentSentenceIdx = initial.currentSentenceIdx.clamp(0, total - 1);
      final maxChip = widget.exercise.sentences[_currentSentenceIdx]
          .shuffledWords.length;
      final seen = <int>{};
      for (final idx in initial.placedChipIndices) {
        if (idx >= 0 && idx < maxChip && seen.add(idx)) {
          _placedChipIndices.add(idx);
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
  }

  void _emitSnapshot() {
    final callback = widget.onProgressSnapshotChanged;
    if (callback == null) return;
    callback(
      WordOrderProgressSnapshot(
        currentSentenceIdx: _currentSentenceIdx,
        placedChipIndices: List<int>.from(_placedChipIndices),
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

  void _tapPoolChip(int chipIdx) {
    if (_placedChipIndices.contains(chipIdx)) return;
    setState(() {
      _placedChipIndices.add(chipIdx);
      _currentSentenceCorrect = null;
    });
    _emitSnapshot();
  }

  void _removePlacedAt(int pos) {
    setState(() {
      _placedChipIndices.removeAt(pos);
      _currentSentenceCorrect = null;
    });
    _emitSnapshot();
  }

  bool get _isSentenceCorrect {
    if (_placedChipIndices.length != _sentence.expectedWords.length) {
      return false;
    }
    for (var i = 0; i < _placedChipIndices.length; i++) {
      final word = _sentence.shuffledWords[_placedChipIndices[i]];
      if (word.toLowerCase() != _sentence.expectedWords[i].toLowerCase()) {
        return false;
      }
    }
    return true;
  }

  void _hintNextWord() {
    var validPrefixLen = 0;
    while (validPrefixLen < _placedChipIndices.length &&
        validPrefixLen < _sentence.expectedWords.length) {
      final placedWord =
          _sentence.shuffledWords[_placedChipIndices[validPrefixLen]];
      if (placedWord.toLowerCase() !=
          _sentence.expectedWords[validPrefixLen].toLowerCase()) {
        break;
      }
      validPrefixLen++;
    }

    if (validPrefixLen >= _sentence.expectedWords.length) return;
    final neededWord = _sentence.expectedWords[validPrefixLen];
    final validPrefixIndices = _placedChipIndices.sublist(0, validPrefixLen);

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
      _placedChipIndices
        ..removeRange(validPrefixLen, _placedChipIndices.length)
        ..add(matchIndex!);
      _currentSentenceCorrect = null;
    });
    _emitSnapshot();
  }

  void _checkOrAdvance() {
    final builtWords =
        _placedChipIndices.map((i) => _sentence.shuffledWords[i]).toList();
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
        _placedChipIndices.clear();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readingTheme = context.readingTheme;
    final total = widget.exercise.sentences.length;
    final allWordsPlaced =
        _placedChipIndices.length == _sentence.expectedWords.length;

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
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_placedChipIndices.length, (pos) {
                    final chipIdx = _placedChipIndices[pos];
                    final word = _sentence.shuffledWords[chipIdx];
                    return GestureDetector(
                      onLongPress: () => widget.onWordTap(word),
                      onSecondaryTap: () => widget.onWordTap(word),
                      child: InputChip(
                        label: Text(
                          word,
                          style: TextStyle(fontSize: 16 * widget.fontScale),
                        ),
                        onPressed: () => _removePlacedAt(pos),
                        onDeleted: () => _removePlacedAt(pos),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_sentence.shuffledWords.length, (idx) {
                  final used = _placedChipIndices.contains(idx);
                  final word = _sentence.shuffledWords[idx];
                  return GestureDetector(
                    onLongPress: used ? null : () => widget.onWordTap(word),
                    onSecondaryTap: used ? null : () => widget.onWordTap(word),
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
                }),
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
