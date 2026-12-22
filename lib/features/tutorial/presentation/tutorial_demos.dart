import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/tutorial_content.dart';

class TutorialWorkflowDemo extends StatefulWidget {
  const TutorialWorkflowDemo({super.key});

  @override
  State<TutorialWorkflowDemo> createState() => _TutorialWorkflowDemoState();
}

class _TutorialWorkflowDemoState extends State<TutorialWorkflowDemo> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final stages = [
      (
        icon: Icons.menu_book_outlined,
        label: l10n.navLibrary,
        description: l10n.tutorialWorkflowLibraryDesc,
      ),
      (
        icon: Icons.explore_outlined,
        label: l10n.navDiscover,
        description: l10n.tutorialWorkflowDiscoverDesc,
      ),
      (
        icon: Icons.book_outlined,
        label: l10n.navDictionary,
        description: l10n.tutorialWorkflowDictionaryDesc,
      ),
      (
        icon: Icons.insights_outlined,
        label: l10n.navProgress,
        description: l10n.tutorialWorkflowProgressDesc,
      ),
      (
        icon: Icons.settings_outlined,
        label: l10n.navSettings,
        description: l10n.tutorialWorkflowSettingsDesc,
      ),
    ];

    final active = stages[_selectedIndex];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tutorialTryItLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < stages.length; i++)
                  ChoiceChip(
                    showCheckmark: false,
                    avatar: Icon(stages[i].icon, size: 18),
                    label: Text(stages[i].label),
                    selected: _selectedIndex == i,
                    onSelected: (_) => setState(() => _selectedIndex = i),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(active.icon, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          active.label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          active.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TutorialLibraryFilterDemo extends StatefulWidget {
  const TutorialLibraryFilterDemo({super.key});

  @override
  State<TutorialLibraryFilterDemo> createState() =>
      _TutorialLibraryFilterDemoState();
}

class _TutorialLibraryFilterDemoState extends State<TutorialLibraryFilterDemo> {
  String? _selectedLevel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final sampleItems = [
      (
        title: l10n.tutorialSampleStarterTitle,
        meta: l10n.tutorialSampleStarterMeta,
        level: 'A1',
        icon: Icons.article_outlined,
      ),
      (
        title: l10n.tutorialSampleCollectionTitle,
        meta: l10n.tutorialSampleCollectionMeta,
        level: 'B1',
        icon: Icons.collections_bookmark_outlined,
      ),
      (
        title: l10n.tutorialSamplePastedTitle,
        meta: l10n.tutorialSamplePastedMeta,
        level: 'C1',
        icon: Icons.content_paste_rounded,
      ),
    ];

    final filtered = _selectedLevel == null
        ? sampleItems
        : sampleItems.where((item) => item.level == _selectedLevel).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tutorialTryItLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.cefrAll),
                  selected: _selectedLevel == null,
                  onSelected: (_) => setState(() => _selectedLevel = null),
                ),
                for (final level in const ['A1', 'B1', 'C1'])
                  ChoiceChip(
                    label: Text(level),
                    selected: _selectedLevel == level,
                    onSelected: (_) => setState(() => _selectedLevel = level),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < filtered.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(filtered[i].icon, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            filtered[i].title,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            filtered[i].meta,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        filtered[i].level,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TutorialExerciseDemo extends StatefulWidget {
  const TutorialExerciseDemo({
    super.key,
    required this.pack,
    required this.fontScale,
  });

  final TutorialDemoPack pack;
  final double fontScale;

  @override
  State<TutorialExerciseDemo> createState() => _TutorialExerciseDemoState();
}

class _TutorialExerciseDemoState extends State<TutorialExerciseDemo> {
  int _activeBlankIndex = 0;
  late List<String?> _selectedAnswers;
  late List<bool> _usedHint;
  bool _showWrongFeedback = false;
  bool _showOriginal = false;

  @override
  void initState() {
    super.initState();
    _resetState();
  }

  @override
  void didUpdateWidget(covariant TutorialExerciseDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pack.languageCode != widget.pack.languageCode) {
      _resetState();
    }
  }

  void _resetState() {
    _activeBlankIndex = 0;
    _selectedAnswers = List<String?>.filled(widget.pack.clozeBlanks.length, null);
    _usedHint = List<bool>.filled(widget.pack.clozeBlanks.length, false);
    _showWrongFeedback = false;
    _showOriginal = false;
  }

  bool get _allSolved {
    for (var i = 0; i < widget.pack.clozeBlanks.length; i++) {
      if (_selectedAnswers[i] != widget.pack.clozeBlanks[i].expected) {
        return false;
      }
    }
    return true;
  }

  void _chooseOption(String option) {
    final blank = widget.pack.clozeBlanks[_activeBlankIndex];
    final isCorrect = option == blank.expected;
    setState(() {
      _selectedAnswers[_activeBlankIndex] = option;
      _showWrongFeedback = !isCorrect;
      if (isCorrect) {
        for (var i = 0; i < widget.pack.clozeBlanks.length; i++) {
          if (_selectedAnswers[i] != widget.pack.clozeBlanks[i].expected) {
            _activeBlankIndex = i;
            break;
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final activeBlank = widget.pack.clozeBlanks[_activeBlankIndex];
    final solved = _allSolved;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tutorialTryItLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: readingTheme.paperBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final segment in widget.pack.clozeSegments)
                    if (segment.text != null)
                      Text(
                        segment.text!,
                        style: TextStyle(
                          fontSize: 17 * widget.fontScale,
                          color: readingTheme.paperText,
                          height: 1.4,
                        ),
                      )
                    else
                      _buildBlankChip(
                        index: segment.blankIndex!,
                        readingTheme: readingTheme,
                      ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (!solved) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in activeBlank.options)
                    OutlinedButton(
                      onPressed: () => _chooseOption(option),
                      child: Text(option),
                    ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            if (_showWrongFeedback && !solved)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: readingTheme.wrongBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.tutorialExerciseTryAgain,
                  style: TextStyle(color: readingTheme.wrongFg),
                ),
              ),
            if (_usedHint[_activeBlankIndex] && !solved)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: readingTheme.hintBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${l10n.exerciseHint}: ${activeBlank.hint}',
                  style: TextStyle(color: readingTheme.hintFg),
                ),
              ),
            if (solved)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: readingTheme.correctBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: readingTheme.correctFg,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.tutorialExerciseSolved,
                        style: TextStyle(
                          color: readingTheme.correctFg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_showOriginal)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.pack.clozeOriginalSentence,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!solved)
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _usedHint[_activeBlankIndex] = true),
                    icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                    label: Text(l10n.exerciseHint),
                  ),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _showOriginal = !_showOriginal),
                  icon: Icon(
                    _showOriginal
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                  label: Text(l10n.tutorialExerciseOriginal),
                ),
                TextButton.icon(
                  onPressed: () => setState(_resetState),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l10n.tutorialResetDemo),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlankChip({
    required int index,
    required ReadingThemeExtension readingTheme,
  }) {
    final blank = widget.pack.clozeBlanks[index];
    final answer = _selectedAnswers[index];
    final isActive = index == _activeBlankIndex && !_allSolved;
    final isCorrect = answer == blank.expected;
    final isWrong = answer != null && answer != blank.expected;

    final Color bg;
    final Color fg;
    final Color borderColor;
    if (isCorrect) {
      bg = readingTheme.correctBg;
      fg = readingTheme.correctFg;
      borderColor = readingTheme.correctFg;
    } else if (isWrong) {
      bg = readingTheme.wrongBg;
      fg = readingTheme.wrongFg;
      borderColor = readingTheme.wrongFg;
    } else if (isActive) {
      bg = readingTheme.activeBlankBg;
      fg = readingTheme.paperText;
      borderColor = readingTheme.activeBlankBorder;
    } else {
      bg = readingTheme.paperBg;
      fg = readingTheme.paperMuted;
      borderColor = readingTheme.paperMuted;
    }

    final displayText = answer ?? (_usedHint[index] ? blank.hint : '_____');

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => setState(() {
        _activeBlankIndex = index;
        _showWrongFeedback = false;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: borderColor,
            width: isActive ? 1.8 : 1.0,
          ),
        ),
        child: Text(
          displayText,
          style: TextStyle(
            fontSize: 16 * widget.fontScale,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class TutorialVocabDemo extends StatefulWidget {
  const TutorialVocabDemo({
    super.key,
    required this.wordEntry,
    required this.uiLocaleCode,
  });

  final TutorialWordEntry wordEntry;
  final String uiLocaleCode;

  @override
  State<TutorialVocabDemo> createState() => _TutorialVocabDemoState();
}

class _TutorialVocabDemoState extends State<TutorialVocabDemo> {
  bool _revealed = false;
  String? _selectedInterval;

  @override
  void didUpdateWidget(covariant TutorialVocabDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wordEntry.word != widget.wordEntry.word) {
      _revealed = false;
      _selectedInterval = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tutorialTryItLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Material(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _revealed = !_revealed),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        widget.wordEntry.word,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.wordEntry.ipa,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (!_revealed)
                        Text(
                          l10n.vocabPracticeTapToReveal,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                          textAlign: TextAlign.center,
                        )
                      else ...[
                        const Divider(),
                        const SizedBox(height: 8),
                        Text(
                          widget.wordEntry
                              .partOfSpeechForLocale(widget.uiLocaleCode),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.wordEntry
                              .definitionForLocale(widget.uiLocaleCode),
                          style: theme.textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.wordEntry.example,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (_revealed) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => setState(
                      () => _selectedInterval = l10n.vocabPracticeIntervalNow,
                    ),
                    child: Text(l10n.vocabPracticeRatingAgain),
                  ),
                  FilledButton.tonal(
                    onPressed: () => setState(
                      () => _selectedInterval = l10n.vocabPracticeIntervalDays(1),
                    ),
                    child: Text(l10n.vocabPracticeRatingGood),
                  ),
                  FilledButton(
                    onPressed: () => setState(
                      () => _selectedInterval = l10n.vocabPracticeIntervalDays(4),
                    ),
                    child: Text(l10n.vocabPracticeRatingEasy),
                  ),
                ],
              ),
            ],
            if (_selectedInterval != null) ...[
              const SizedBox(height: 10),
              Text(
                l10n.tutorialVocabScheduledFeedback(_selectedInterval!),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
