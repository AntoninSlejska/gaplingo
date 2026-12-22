import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/exercise_progress.dart';
import '../../../l10n/app_localizations.dart';
import '../../dictionary/presentation/interactive_reader_text.dart';
import 'exercise_runner_screen.dart';

class SequenceOrderView extends StatefulWidget {
  const SequenceOrderView({
    super.key,
    required this.items,
    required this.shuffledOrder,
    required this.itemKeyPrefix,
    required this.instructionText,
    required this.perfectText,
    required this.wrongCountBuilder,
    required this.fontScale,
    required this.onWordTap,
    required this.onProgressChanged,
    required this.onComplete,
    this.initialProgress,
    this.onProgressSnapshotChanged,
  });

  final List<String> items;
  final List<int> shuffledOrder;
  final String itemKeyPrefix;
  final String instructionText;
  final String perfectText;
  final String Function(int wrong, int total) wrongCountBuilder;
  final double fontScale;
  final ValueChanged<String> onWordTap;
  final ValueChanged<int> onProgressChanged;
  final ValueChanged<ExerciseSubmission> onComplete;
  final SequenceOrderProgressSnapshot? initialProgress;
  final ValueChanged<SequenceOrderProgressSnapshot>? onProgressSnapshotChanged;

  @override
  State<SequenceOrderView> createState() => _SequenceOrderViewState();
}

class _SequenceOrderViewState extends State<SequenceOrderView> {
  late List<int> _currentOrder;
  List<bool>? _checkResults;
  int _checkCount = 0;
  final Map<int, bool> _firstCheckCorrect = {};
  final Map<int, String> _firstWrongAtPos = {};

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProgress;
    if (initial != null && initial.matchesLength(widget.items.length)) {
      _currentOrder = List<int>.from(initial.currentOrder);
      _checkResults = initial.checkResults == null
          ? null
          : List<bool>.from(initial.checkResults!);
      _checkCount = initial.checkCount;
      _firstCheckCorrect.addAll(initial.firstCheckCorrect);
      _firstWrongAtPos.addAll(initial.firstWrongAtPos);
    } else {
      _currentOrder = List<int>.from(widget.shuffledOrder);
    }
  }

  void _emitSnapshot() {
    final callback = widget.onProgressSnapshotChanged;
    if (callback == null) return;
    callback(
      SequenceOrderProgressSnapshot(
        currentOrder: List<int>.from(_currentOrder),
        checkResults:
            _checkResults == null ? null : List<bool>.from(_checkResults!),
        checkCount: _checkCount,
        firstCheckCorrect: Map<int, bool>.from(_firstCheckCorrect),
        firstWrongAtPos: Map<int, String>.from(_firstWrongAtPos),
      ),
    );
  }

  void _reorderItem(int oldIndex, int newIndex) {
    setState(() {
      final item = _currentOrder.removeAt(oldIndex);
      _currentOrder.insert(newIndex, item);
      _checkResults = null;
    });
    _emitSnapshot();
  }

  void _swap(int a, int b) {
    if (a < 0 ||
        b < 0 ||
        a >= _currentOrder.length ||
        b >= _currentOrder.length) {
      return;
    }
    setState(() {
      final tmp = _currentOrder[a];
      _currentOrder[a] = _currentOrder[b];
      _currentOrder[b] = tmp;
      _checkResults = null;
    });
    _emitSnapshot();
  }

  void _checkOrder() {
    _checkCount++;
    final results = <bool>[];
    var correctCount = 0;
    for (var pos = 0; pos < _currentOrder.length; pos++) {
      final ok = _currentOrder[pos] == pos;
      results.add(ok);
      if (ok) {
        correctCount++;
      } else {
        _firstWrongAtPos.putIfAbsent(pos, () => widget.items[_currentOrder[pos]]);
      }
      _firstCheckCorrect.putIfAbsent(pos, () => ok);
    }
    setState(() => _checkResults = results);
    widget.onProgressChanged(correctCount);
    _emitSnapshot();
  }

  void _finish() {
    if (_checkResults == null) {
      _checkOrder();
    }
    final total = _currentOrder.length;
    var firstTry = 0;
    var finalCorrect = 0;
    final attempts = <AttemptItemsCompanion>[];

    for (var pos = 0; pos < total; pos++) {
      final actualIdx = _currentOrder[pos];
      final ok = actualIdx == pos;
      final missedFirstTry = _firstCheckCorrect[pos] == false;
      if (_firstCheckCorrect[pos] == true) firstTry++;
      if (ok) finalCorrect++;
      final recordedAnswer = ok && missedFirstTry
          ? (_firstWrongAtPos[pos] ?? widget.items[actualIdx])
          : widget.items[actualIdx];
      final itemAttempts =
          (!ok || missedFirstTry) ? (_checkCount == 0 ? 1 : _checkCount) : 1;

      attempts.add(
        AttemptItemsCompanion.insert(
          sessionId: 0,
          itemIndex: pos,
          expectedAnswer: widget.items[pos],
          userAnswer: recordedAnswer,
          isCorrect: ok,
          attemptsCount: Value(itemAttempts),
        ),
      );
    }

    widget.onComplete(
      ExerciseSubmission(
        correctFirstTry: firstTry,
        correctFinal: finalCorrect,
        hintsUsed: 0,
        attempts: attempts,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readingTheme = context.readingTheme;
    final results = _checkResults;
    final allCorrect = results != null && results.every((e) => e);
    final wrongCount = results == null ? 0 : results.where((e) => !e).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            widget.instructionText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: readingTheme.paperMuted,
                ),
          ),
        ),
        if (results != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: allCorrect ? readingTheme.correctBg : readingTheme.wrongBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                allCorrect
                    ? widget.perfectText
                    : widget.wrongCountBuilder(wrongCount, results.length),
                style: TextStyle(
                  color:
                      allCorrect ? readingTheme.correctFg : readingTheme.wrongFg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: _currentOrder.length,
            buildDefaultDragHandles: false,
            onReorderItem: _reorderItem,
            itemBuilder: (context, index) {
              final itemIdx = _currentOrder[index];
              final text = widget.items[itemIdx];
              final status = results?[index];

              Color? borderColor;
              if (status == true) borderColor = readingTheme.correctFg;
              if (status == false) borderColor = readingTheme.wrongFg;

              return Card(
                key: ValueKey('${widget.itemKeyPrefix}_$itemIdx'),
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: borderColor ??
                        Theme.of(context).colorScheme.outlineVariant,
                    width: borderColor != null ? 1.8 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          CircleAvatar(
                            radius: 13,
                            backgroundColor: status == null
                                ? null
                                : (status
                                    ? readingTheme.correctBg
                                    : readingTheme.wrongBg),
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: status == null
                                    ? null
                                    : (status
                                        ? readingTheme.correctFg
                                        : readingTheme.wrongFg),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.keyboard_arrow_up, size: 18),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed:
                                index > 0 ? () => _swap(index, index - 1) : null,
                          ),
                          IconButton(
                            icon:
                                const Icon(Icons.keyboard_arrow_down, size: 18),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: index < _currentOrder.length - 1
                                ? () => _swap(index, index + 1)
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InteractiveReaderText(
                          body: text,
                          baseStyle: TextStyle(
                            fontSize: 15.5 * widget.fontScale,
                            height: 1.5,
                            color: readingTheme.paperText,
                          ),
                          onWordTap: widget.onWordTap,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ReorderableDragStartListener(
                        index: index,
                        child: const MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Icon(Icons.drag_handle),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _checkOrder,
                      child: Text(l10n.exerciseCheck),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _finish,
                      child: Text(l10n.exerciseFinish),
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
