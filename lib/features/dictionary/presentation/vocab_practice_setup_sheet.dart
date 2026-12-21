import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../domain/engines/vocab_practice_engine.dart';
import '../../../domain/engines/vocab_scheduler.dart';
import '../../../l10n/app_localizations.dart';
import 'local_word_detail_sheet.dart';

Future<void> showVocabPracticeSetupSheet(
  BuildContext context, {
  required String languageCode,
  required List<DictionaryWord> words,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => VocabPracticeSetupSheet(
      languageCode: languageCode,
      words: words,
    ),
  );
}

class VocabPracticeSetupSheet extends StatefulWidget {
  const VocabPracticeSetupSheet({
    super.key,
    required this.languageCode,
    required this.words,
  });

  final String languageCode;
  final List<DictionaryWord> words;

  @override
  State<VocabPracticeSetupSheet> createState() =>
      _VocabPracticeSetupSheetState();
}

class _VocabPracticeSetupSheetState extends State<VocabPracticeSetupSheet> {
  VocabPracticeMode _mode = VocabPracticeMode.flashcards;
  VocabPracticeDirection _direction = VocabPracticeDirection.wordToDefinition;
  late VocabPracticeScope _scope;
  int? _maxItems = 10;
  bool _caseSensitive = false;

  late final int _dueCount;
  late final int _favoritesCount;
  late final int _learningCount;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    var due = 0;
    var favs = 0;
    var learning = 0;
    for (final word in widget.words) {
      final state = word.toReviewState();
      if (state.isDue(now)) due++;
      if (word.isFavorite) favs++;
      if (state.mastery != VocabMastery.mastered) learning++;
    }
    _dueCount = due;
    _favoritesCount = favs;
    _learningCount = learning;
    _scope = due > 0 ? VocabPracticeScope.dueOnly : VocabPracticeScope.allWords;
  }

  int _countForScope(VocabPracticeScope scope) {
    return switch (scope) {
      VocabPracticeScope.dueOnly => _dueCount,
      VocabPracticeScope.allWords => widget.words.length,
      VocabPracticeScope.favoritesOnly => _favoritesCount,
      VocabPracticeScope.learningOnly => _learningCount,
    };
  }

  void _startPractice() {
    final config = VocabPracticeConfig(
      languageCode: widget.languageCode,
      mode: _mode,
      direction: _mode == VocabPracticeMode.typeIn
          ? VocabPracticeDirection.definitionToWord
          : _direction,
      scope: _scope,
      maxItems: _maxItems,
      caseSensitive: _caseSensitive,
    );
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push('/dictionary/practice', extra: config);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canMultipleChoice = widget.words.length >= 2;
    final selectedCount = _countForScope(_scope);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.vocabPracticeSetupTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.vocabPracticeModeLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    avatar: const Icon(Icons.style_outlined, size: 16),
                    label: Text(l10n.vocabPracticeModeFlashcards),
                    selected: _mode == VocabPracticeMode.flashcards,
                    onSelected: (_) =>
                        setState(() => _mode = VocabPracticeMode.flashcards),
                  ),
                  ChoiceChip(
                    avatar: const Icon(Icons.quiz_outlined, size: 16),
                    label: Text(l10n.vocabPracticeModeMultipleChoice),
                    selected: _mode == VocabPracticeMode.multipleChoice,
                    onSelected: canMultipleChoice
                        ? (_) => setState(
                              () => _mode = VocabPracticeMode.multipleChoice,
                            )
                        : null,
                  ),
                  ChoiceChip(
                    avatar: const Icon(Icons.keyboard_outlined, size: 16),
                    label: Text(l10n.vocabPracticeModeTypeIn),
                    selected: _mode == VocabPracticeMode.typeIn,
                    onSelected: (_) =>
                        setState(() => _mode = VocabPracticeMode.typeIn),
                  ),
                ],
              ),
              if (!canMultipleChoice) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.vocabPracticeNeedMoreWords,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.vocabPracticeScopeLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.vocabPracticeScopeDue(_dueCount)),
                    selected: _scope == VocabPracticeScope.dueOnly,
                    onSelected: (_) =>
                        setState(() => _scope = VocabPracticeScope.dueOnly),
                  ),
                  ChoiceChip(
                    label: Text(l10n.vocabPracticeScopeAll(widget.words.length)),
                    selected: _scope == VocabPracticeScope.allWords,
                    onSelected: (_) =>
                        setState(() => _scope = VocabPracticeScope.allWords),
                  ),
                  ChoiceChip(
                    label: Text(
                      l10n.vocabPracticeScopeFavorites(_favoritesCount),
                    ),
                    selected: _scope == VocabPracticeScope.favoritesOnly,
                    onSelected: (_) => setState(
                      () => _scope = VocabPracticeScope.favoritesOnly,
                    ),
                  ),
                  ChoiceChip(
                    label: Text(
                      l10n.vocabPracticeScopeLearning(_learningCount),
                    ),
                    selected: _scope == VocabPracticeScope.learningOnly,
                    onSelected: (_) => setState(
                      () => _scope = VocabPracticeScope.learningOnly,
                    ),
                  ),
                ],
              ),
              if (_mode != VocabPracticeMode.typeIn) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.vocabPracticeDirectionLabel,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                SegmentedButton<VocabPracticeDirection>(
                  segments: [
                    ButtonSegment(
                      value: VocabPracticeDirection.wordToDefinition,
                      label: Text(l10n.vocabPracticeDirWordToDef),
                    ),
                    ButtonSegment(
                      value: VocabPracticeDirection.definitionToWord,
                      label: Text(l10n.vocabPracticeDirDefToWord),
                    ),
                  ],
                  selected: {_direction},
                  onSelectionChanged: (sel) =>
                      setState(() => _direction = sel.first),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.vocabPracticeSessionSizeLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('10'),
                    selected: _maxItems == 10,
                    onSelected: (_) => setState(() => _maxItems = 10),
                  ),
                  ChoiceChip(
                    label: const Text('20'),
                    selected: _maxItems == 20,
                    onSelected: (_) => setState(() => _maxItems = 20),
                  ),
                  ChoiceChip(
                    label: Text(l10n.vocabPracticeSessionAll),
                    selected: _maxItems == null,
                    onSelected: (_) => setState(() => _maxItems = null),
                  ),
                ],
              ),
              if (_mode == VocabPracticeMode.typeIn) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.pickerCaseSensitive),
                  value: _caseSensitive,
                  onChanged: (v) => setState(() => _caseSensitive = v),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: selectedCount > 0 ? _startPractice : null,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(l10n.vocabPracticeStart),
                ),
              ),
              if (selectedCount == 0) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.vocabPracticeNoWordsForFilter,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
