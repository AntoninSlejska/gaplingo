import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/source_attribution_footer.dart';
import '../../../domain/engines/exercise_generator.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../domain/models/exercise_progress.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/text_chunker.dart';
import '../../../l10n/app_localizations.dart';
import '../../dictionary/presentation/interactive_reader_text.dart';
import '../../dictionary/presentation/wiktionary_definition_sheet.dart';
import '../../library/presentation/exercise_settings_sheet.dart';
import '../../share/presentation/share_exercise_sheet.dart';

enum _StudyHighlightMode {
  off,
  articles,
  prepositions,
  conjunctions,
  auxiliaries,
}

final textByIdProvider =
    StreamProvider.autoDispose.family<TextEntry?, int>((ref, id) {
  return ref.watch(appDatabaseProvider).watchTextById(id);
});

final collectionByIdProvider =
    StreamProvider.autoDispose.family<CollectionEntry?, int>((ref, id) {
  return ref.watch(appDatabaseProvider).watchCollectionById(id);
});

final inProgressSessionForTextProvider =
    StreamProvider.autoDispose.family<TestSession?, int>((ref, id) {
  return ref.watch(appDatabaseProvider).watchLatestInProgressSessionForText(id);
});

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({
    super.key,
    required this.textId,
    this.initialPartIndex = 0,
  });

  final int textId;
  final int initialPartIndex;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  _StudyHighlightMode _highlightMode = _StudyHighlightMode.off;
  late int _currentPartIndex;

  @override
  void initState() {
    super.initState();
    _currentPartIndex = widget.initialPartIndex < 0 ? 0 : widget.initialPartIndex;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(appDatabaseProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};
    final readingTheme = context.readingTheme;
    final textAsync = ref.watch(textByIdProvider(widget.textId));

    return textAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/library');
              }
            },
          ),
        ),
        body: Center(child: Text('$err')),
      ),
      data: (entry) {
        if (entry == null) {
          return Scaffold(
            appBar: AppBar(
              leading: BackButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/library');
                  }
                },
              ),
            ),
            body: const Center(child: Text('Text not found')),
          );
        }

        final pack = packs[entry.languageCode];
        final cefr = CefrLevel.fromCode(entry.cefrLevel);
        final collection = entry.collectionId != null
            ? ref.watch(collectionByIdProvider(entry.collectionId!)).valueOrNull
            : null;
        final effectiveParagraphsPerPart = entry.defaultParagraphsPerPart ??
            collection?.defaultParagraphsPerPart ??
            prefs.paragraphsPerPart;
        final parts = TextChunker.splitIntoParts(
          entry.body,
          paragraphsPerPart: effectiveParagraphsPerPart,
        );
        final safeParts = parts.isEmpty ? [entry.body] : parts;
        final activePartIndex =
            _currentPartIndex.clamp(0, safeParts.length - 1);
        final activeBody = safeParts[activePartIndex];
        final activeTypes = prefs.activeExerciseTypes;
        final activeTypeList = pack != null
            ? pack.filterSupportedExercises(prefs.activeExerciseTypeList)
            : prefs.activeExerciseTypeList;
        final inProgressSession =
            ref.watch(inProgressSessionForTextProvider(entry.id)).valueOrNull;
        final inProgressSnapshot = inProgressSession != null
            ? ExerciseSessionSnapshot.parse(inProgressSession.snapshotJson)
            : null;
        final visibleHighlightModes = const [
          _StudyHighlightMode.articles,
          _StudyHighlightMode.prepositions,
          _StudyHighlightMode.conjunctions,
          _StudyHighlightMode.auxiliaries,
        ].where((mode) {
          final type = _exerciseTypeForHighlight(mode);
          if (type == null || !activeTypes.contains(type)) return false;
          return pack == null || pack.supportsExercise(type);
        }).toList();
        final effectiveHighlightMode =
            _highlightMode == _StudyHighlightMode.off ||
                    visibleHighlightModes.contains(_highlightMode)
                ? _highlightMode
                : _StudyHighlightMode.off;

        return Scaffold(
          backgroundColor: readingTheme.paperBg,
          appBar: AppBar(
            backgroundColor: readingTheme.paperBg,
            leading: BackButton(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/library');
                }
              },
            ),
            actions: [
              IconButton(
                icon: Icon(
                  entry.isFavorite ? Icons.star : Icons.star_border,
                  color: entry.isFavorite ? Colors.amber.shade700 : null,
                ),
                onPressed: () => db.toggleFavorite(entry.id),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: l10n.readerEditText,
                onPressed: () => context.push('/edit-text/${entry.id}'),
              ),
              IconButton(
                icon: const Icon(Icons.text_fields_rounded),
                tooltip: l10n.readerTypography,
                onPressed: () => _showTypographySheet(context, prefs),
              ),
              IconButton(
                icon: Icon(
                  Icons.tune_rounded,
                  color: hasCustomTextExerciseSettings(entry)
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                tooltip: l10n.collectionSettingsTitle,
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ExerciseSettingsSheet.forText(
                    textEntry: entry,
                    parentCollection: collection,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: l10n.shareExerciseTitle,
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ShareExerciseSheet(
                    textEntry: entry,
                    parentCollection: collection,
                  ),
                ),
              ),
              if (entry.sourceType == 'user' || entry.sourceType == 'shared')
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog.adaptive(
                        title: Text(l10n.deleteTextTitle),
                        content: Text(l10n.deleteTextBody),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(l10n.cancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text(l10n.delete),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && context.mounted) {
                      await db.deleteText(entry.id);
                      if (context.mounted) {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/library');
                        }
                      }
                    }
                  },
                ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (inProgressSession != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.readerInProgressBanner(
                                exerciseTypeLabel(
                                  l10n,
                                  ExerciseType.fromName(
                                    inProgressSession.exerciseType,
                                  ),
                                ),
                                inProgressSnapshot?.doneCount ?? 0,
                                inProgressSession.totalItems,
                              ),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      if (effectiveHighlightMode != _StudyHighlightMode.off &&
                          pack != null)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              final type =
                                  _exerciseTypeForHighlight(
                                        effectiveHighlightMode,
                                      ) ??
                                      activeTypeList.first;
                              final matchesSaved = inProgressSession != null &&
                                  inProgressSession.exerciseType == type.name &&
                                  inProgressSnapshot?.partIndex ==
                                      activePartIndex;
                              if (matchesSaved) {
                                context.push(
                                  '/exercise/${entry.id}?sessionId=${inProgressSession.id}',
                                  extra:
                                      ExerciseSessionSnapshot.resolveConfig(
                                    exerciseType:
                                        inProgressSession.exerciseType,
                                    inputMode: inProgressSession.inputMode,
                                    density: inProgressSession.density,
                                    snapshotJson:
                                        inProgressSession.snapshotJson,
                                  ),
                                );
                                return;
                              }
                              context.push(
                                '/exercise/${entry.id}',
                                extra: ExerciseConfig(
                                  type: type,
                                  inputMode: ClozeInputMode.fromName(
                                    entry.defaultInputMode ??
                                        collection?.defaultInputMode,
                                  ),
                                  density: GapDensity.fromName(
                                    entry.defaultDensity ??
                                        collection?.defaultDensity,
                                  ),
                                  instantFeedback:
                                      entry.defaultInstantFeedback ??
                                          collection?.defaultInstantFeedback ??
                                          true,
                                  caseSensitive: entry.defaultCaseSensitive ??
                                      collection?.defaultCaseSensitive ??
                                      false,
                                  partIndex: activePartIndex,
                                ),
                              );
                            },
                            icon: const Icon(Icons.quiz_outlined),
                            label: Text(l10n.readerTestHighlighted),
                          ),
                        ),
                      if (effectiveHighlightMode != _StudyHighlightMode.off &&
                          pack != null)
                        const SizedBox(width: 10),
                      if (inProgressSession != null && pack != null) ...[
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              context.push(
                                '/exercise/${entry.id}?sessionId=${inProgressSession.id}',
                                extra: ExerciseSessionSnapshot.resolveConfig(
                                  exerciseType: inProgressSession.exerciseType,
                                  inputMode: inProgressSession.inputMode,
                                  density: inProgressSession.density,
                                  snapshotJson: inProgressSession.snapshotJson,
                                ),
                              );
                            },
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(l10n.readerContinueExercise),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          tooltip: l10n.readerChooseExercise,
                          onPressed: () => _showExercisePickerSheet(
                            context,
                            entry,
                            pack,
                            partText: activeBody,
                            partIndex: activePartIndex,
                            enabledTypes: activeTypeList,
                            collection: collection,
                            inProgressSession: inProgressSession,
                          ),
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ] else
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: pack == null
                                ? null
                                : () => _showExercisePickerSheet(
                                      context,
                                      entry,
                                      pack,
                                      partText: activeBody,
                                      partIndex: activePartIndex,
                                      enabledTypes: activeTypeList,
                                      collection: collection,
                                      inProgressSession: inProgressSession,
                                    ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(l10n.readerPracticeButton),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              if (entry.collectionId != null)
                FutureBuilder<ChapterNavigationContext?>(
                  key: ValueKey('col-nav-${entry.id}'),
                  future: db.getChapterNavigationForText(entry.id),
                  builder: (context, navSnap) {
                    final nav = navSnap.data;
                    if (nav == null) return const SizedBox.shrink();
                    final scheme = Theme.of(context).colorScheme;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.55,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => context.pushReplacement(
                                    '/collection/${nav.collection.id}',
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.collections_bookmark_outlined,
                                          size: 16,
                                          color: scheme.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            l10n.collectionBreadcrumb(
                                              nav.collection.title,
                                              nav.currentIndex + 1,
                                              nav.totalCount,
                                            ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: scheme.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_left),
                                visualDensity: VisualDensity.compact,
                                tooltip: nav.previous?.chapter.title,
                                onPressed: nav.previous == null
                                    ? null
                                    : () {
                                        final target = nav.previous!;
                                        if (target.isDownloaded) {
                                          context.pushReplacement(
                                            '/reader/${target.textEntry!.id}',
                                          );
                                        } else {
                                          context.pushReplacement(
                                            '/collection/${nav.collection.id}',
                                          );
                                        }
                                      },
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_right),
                                visualDensity: VisualDensity.compact,
                                tooltip: nav.next?.chapter.title,
                                onPressed: nav.next == null
                                    ? null
                                    : () {
                                        final target = nav.next!;
                                        if (target.isDownloaded) {
                                          context.pushReplacement(
                                            '/reader/${target.textEntry!.id}',
                                          );
                                        } else {
                                          context.pushReplacement(
                                            '/collection/${nav.collection.id}',
                                          );
                                        }
                                      },
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: cefr.badgeColor(Theme.of(context).brightness),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      cefr.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.libraryWordCount(entry.wordCount),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: readingTheme.paperMuted,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                entry.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: readingTheme.paperText,
                    ),
              ),
              const SizedBox(height: 14),
              if (pack != null && visibleHighlightModes.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        l10n.readerHighlightLabel,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: readingTheme.paperMuted,
                            ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(l10n.readerHighlightOff),
                        selected:
                            effectiveHighlightMode == _StudyHighlightMode.off,
                        onSelected: (_) => setState(
                          () => _highlightMode = _StudyHighlightMode.off,
                        ),
                      ),
                      for (final mode in visibleHighlightModes) ...[
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: Text(_highlightLabel(l10n, mode)),
                          selected: effectiveHighlightMode == mode,
                          onSelected: (_) =>
                              setState(() => _highlightMode = mode),
                        ),
                      ],
                    ],
                  ),
                ),
              if (safeParts.length > 1) ...[
                const SizedBox(height: 12),
                _PartNavigationBar(
                  currentPartIndex: activePartIndex,
                  totalParts: safeParts.length,
                  label: l10n.partIndicator(
                    activePartIndex + 1,
                    safeParts.length,
                  ),
                  onSelectPart: (idx) => setState(() => _currentPartIndex = idx),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 15,
                    color: readingTheme.paperMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.readerTapWordHint,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: readingTheme.paperMuted,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _HighlightedBodyText(
                body: activeBody,
                pack: pack,
                highlightMode: effectiveHighlightMode,
                fontScale: prefs.fontScale,
                onWordTap: (word) => showWiktionaryDefinitionSheet(
                  context,
                  word: word,
                  textLanguageCode: entry.languageCode,
                  sourceTextId: entry.id,
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 8),
              SourceAttributionFooter(
                sourceName: entry.sourceName,
                license: entry.license,
                sourceUrl: entry.sourceUrl,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTypographySheet(BuildContext context, AppPreferencesState prefs) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return Consumer(
          builder: (ctx, ref, _) {
            final current = ref.watch(appPreferencesProvider);
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.readerTypography,
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.readerTheme, style: Theme.of(ctx).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  SegmentedButton<ReadingThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ReadingThemeMode.system,
                        label: Text(l10n.readerThemeSystem),
                      ),
                      ButtonSegment(
                        value: ReadingThemeMode.light,
                        label: Text(l10n.readerThemeLight),
                      ),
                      ButtonSegment(
                        value: ReadingThemeMode.sepia,
                        label: Text(l10n.readerThemeSepia),
                      ),
                      ButtonSegment(
                        value: ReadingThemeMode.dark,
                        label: Text(l10n.readerThemeDark),
                      ),
                    ],
                    selected: {current.readingThemeMode},
                    onSelectionChanged: (v) => ref
                        .read(appPreferencesProvider.notifier)
                        .setReadingThemeMode(v.first),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        l10n.readerFontSize,
                        style: Theme.of(ctx).textTheme.labelLarge,
                      ),
                      const Spacer(),
                      Text('${(current.fontScale * 100).round()}%'),
                    ],
                  ),
                  Slider(
                    value: current.fontScale,
                    min: 0.85,
                    max: 1.4,
                    divisions: 11,
                    onChanged: (v) => ref
                        .read(appPreferencesProvider.notifier)
                        .setFontScale(v),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  ExerciseType? _exerciseTypeForHighlight(_StudyHighlightMode mode) {
    return switch (mode) {
      _StudyHighlightMode.articles => ExerciseType.articles,
      _StudyHighlightMode.prepositions => ExerciseType.prepositions,
      _StudyHighlightMode.conjunctions => ExerciseType.conjunctions,
      _StudyHighlightMode.auxiliaries => ExerciseType.auxiliaries,
      _StudyHighlightMode.off => null,
    };
  }

  String _highlightLabel(AppLocalizations l10n, _StudyHighlightMode mode) {
    return switch (mode) {
      _StudyHighlightMode.articles => l10n.readerHighlightArticles,
      _StudyHighlightMode.prepositions => l10n.readerHighlightPrepositions,
      _StudyHighlightMode.conjunctions => l10n.readerHighlightConjunctions,
      _StudyHighlightMode.auxiliaries => l10n.readerHighlightAuxiliaries,
      _StudyHighlightMode.off => l10n.readerHighlightOff,
    };
  }

  void _showExercisePickerSheet(
    BuildContext context,
    TextEntry entry,
    LanguagePack pack, {
    required String partText,
    required int partIndex,
    required List<ExerciseType> enabledTypes,
    CollectionEntry? collection,
    TestSession? inProgressSession,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _ExercisePickerSheet(
        entry: entry,
        pack: pack,
        partText: partText,
        partIndex: partIndex,
        enabledTypes: enabledTypes,
        collection: collection,
        inProgressSession: inProgressSession,
      ),
    );
  }
}

class _PartNavigationBar extends StatelessWidget {
  const _PartNavigationBar({
    required this.currentPartIndex,
    required this.totalParts,
    required this.label,
    required this.onSelectPart,
  });

  final int currentPartIndex;
  final int totalParts;
  final String label;
  final ValueChanged<int> onSelectPart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_left),
              onPressed: currentPartIndex > 0
                  ? () => onSelectPart(currentPartIndex - 1)
                  : null,
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_right),
              onPressed: currentPartIndex + 1 < totalParts
                  ? () => onSelectPart(currentPartIndex + 1)
                  : null,
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(totalParts, (idx) {
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text('${idx + 1}'),
                  selected: idx == currentPartIndex,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onSelectPart(idx),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _HighlightedBodyText extends StatelessWidget {
  const _HighlightedBodyText({
    required this.body,
    required this.pack,
    required this.highlightMode,
    required this.fontScale,
    required this.onWordTap,
  });

  final String body;
  final LanguagePack? pack;
  final _StudyHighlightMode highlightMode;
  final double fontScale;
  final ValueChanged<String> onWordTap;

  @override
  Widget build(BuildContext context) {
    final readingTheme = context.readingTheme;
    final baseStyle = TextStyle(
      fontSize: 17 * fontScale,
      height: 1.65,
      color: readingTheme.paperText,
    );

    if (highlightMode == _StudyHighlightMode.off || pack == null) {
      return InteractiveReaderText(
        body: body,
        baseStyle: baseStyle,
        onWordTap: onWordTap,
      );
    }

    final (key, highlightColor) = switch (highlightMode) {
      _StudyHighlightMode.articles => (
          'articles',
          readingTheme.highlightArticleBg,
        ),
      _StudyHighlightMode.prepositions => (
          'prepositions',
          readingTheme.highlightPrepositionBg,
        ),
      _StudyHighlightMode.conjunctions => (
          'conjunctions',
          readingTheme.highlightConjunctionBg,
        ),
      _StudyHighlightMode.auxiliaries => (
          'auxiliaries',
          readingTheme.highlightAuxiliaryBg,
        ),
      _StudyHighlightMode.off => ('', readingTheme.highlightArticleBg),
    };
    final wordlist = pack!.wordlistFor(key);

    return InteractiveReaderText(
      body: body,
      baseStyle: baseStyle,
      highlightedWords: wordlist,
      highlightColor: highlightColor,
      onWordTap: onWordTap,
    );
  }
}

class _ExercisePickerSheet extends ConsumerStatefulWidget {
  const _ExercisePickerSheet({
    required this.entry,
    required this.pack,
    required this.partText,
    required this.partIndex,
    required this.enabledTypes,
    this.collection,
    this.inProgressSession,
  });

  final TextEntry entry;
  final LanguagePack pack;
  final String partText;
  final int partIndex;
  final List<ExerciseType> enabledTypes;
  final CollectionEntry? collection;
  final TestSession? inProgressSession;

  @override
  ConsumerState<_ExercisePickerSheet> createState() =>
      _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends ConsumerState<_ExercisePickerSheet> {
  late ExerciseType _selectedType;
  ClozeInputMode _inputMode = ClozeInputMode.multipleChoice;
  GapDensity _density = GapDensity.standard;
  bool _instantFeedback = true;
  bool _caseSensitive = false;
  ExerciseSessionSnapshot? _inProgressSnapshot;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.enabledTypes.first;
    final t = widget.entry;
    final col = widget.collection;
    _inputMode =
        ClozeInputMode.fromName(t.defaultInputMode ?? col?.defaultInputMode);
    _density = GapDensity.fromName(t.defaultDensity ?? col?.defaultDensity);
    _instantFeedback =
        t.defaultInstantFeedback ?? col?.defaultInstantFeedback ?? true;
    _caseSensitive =
        t.defaultCaseSensitive ?? col?.defaultCaseSensitive ?? false;

    final saved = widget.inProgressSession;
    if (saved != null) {
      final snap = ExerciseSessionSnapshot.parse(saved.snapshotJson);
      _inProgressSnapshot = snap;
      final savedType = ExerciseType.fromName(saved.exerciseType);
      if (widget.enabledTypes.contains(savedType)) {
        final savedCount = ExerciseGenerator.previewItemCount(
          text: widget.partText,
          pack: widget.pack,
          type: savedType,
          density: GapDensity.fromName(saved.density),
        );
        if (savedCount > 0) {
          _selectedType = savedType;
          _inputMode = ClozeInputMode.fromName(saved.inputMode);
          _density = GapDensity.fromName(saved.density);
          _instantFeedback = snap.instantFeedback;
          _caseSensitive = snap.caseSensitive;
          return;
        }
      }
    }

    final preferredTypeStr = t.defaultExerciseType ?? col?.defaultExerciseType;
    var picked = false;
    if (preferredTypeStr != null) {
      final preferred = ExerciseType.fromName(preferredTypeStr);
      if (widget.enabledTypes.contains(preferred)) {
        final preferredCount = ExerciseGenerator.previewItemCount(
          text: widget.partText,
          pack: widget.pack,
          type: preferred,
          density: _density,
        );
        if (preferredCount > 0) {
          _selectedType = preferred;
          picked = true;
        }
      }
    }
    if (!picked) {
      for (final type in widget.enabledTypes) {
        final count = ExerciseGenerator.previewItemCount(
          text: widget.partText,
          pack: widget.pack,
          type: type,
          density: _density,
        );
        if (count > 0) {
          _selectedType = type;
          break;
        }
      }
    }
  }

  bool get _selectionMatchesInProgress {
    final saved = widget.inProgressSession;
    final snap = _inProgressSnapshot;
    if (saved == null || snap == null) return false;
    final selectedConfig = ExerciseConfig(
      type: _selectedType,
      inputMode: _inputMode,
      density: _density,
      instantFeedback: _instantFeedback,
      caseSensitive: _caseSensitive,
      partIndex: widget.partIndex,
    );
    return saved.exerciseType == selectedConfig.type.name &&
        saved.inputMode == selectedConfig.effectiveInputMode.name &&
        saved.density == selectedConfig.density.name &&
        snap.instantFeedback == selectedConfig.instantFeedback &&
        snap.caseSensitive == selectedConfig.caseSensitive &&
        snap.partIndex == selectedConfig.partIndex;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final selectedCount = ExerciseGenerator.previewItemCount(
      text: widget.partText,
      pack: widget.pack,
      type: _selectedType,
      density: _density,
    );

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        minChildSize: 0.5,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.pickerTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (widget.inProgressSession != null) ...[
                const SizedBox(height: 12),
                Card(
                  color: theme.colorScheme.secondaryContainer
                      .withValues(alpha: 0.55),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.readerInProgressBanner(
                                  _titleForType(
                                    l10n,
                                    ExerciseType.fromName(
                                      widget.inProgressSession!.exerciseType,
                                    ),
                                  ),
                                  _inProgressSnapshot?.doneCount ?? 0,
                                  widget.inProgressSession!.totalItems,
                                ),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            FilledButton.tonal(
                              onPressed: () {
                                final saved = widget.inProgressSession!;
                                Navigator.pop(context);
                                context.push(
                                  '/exercise/${widget.entry.id}?sessionId=${saved.id}',
                                  extra: ExerciseSessionSnapshot.resolveConfig(
                                    exerciseType: saved.exerciseType,
                                    inputMode: saved.inputMode,
                                    density: saved.density,
                                    snapshotJson: saved.snapshotJson,
                                  ),
                                );
                              },
                              child: Text(l10n.progressContinueSession),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () async {
                                final saved = widget.inProgressSession!;
                                final router = GoRouter.of(context);
                                final navigator = Navigator.of(context);
                                final restartConfig =
                                    ExerciseSessionSnapshot.resolveConfig(
                                  exerciseType: saved.exerciseType,
                                  inputMode: saved.inputMode,
                                  density: saved.density,
                                  snapshotJson: saved.snapshotJson,
                                );
                                await ref
                                    .read(appDatabaseProvider)
                                    .deleteSession(saved.id);
                                if (!mounted) return;
                                navigator.pop();
                                router.push(
                                  '/exercise/${widget.entry.id}?fresh=1',
                                  extra: restartConfig,
                                );
                              },
                              child: Text(l10n.pickerStartOver),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              RadioGroup<ExerciseType>(
                groupValue: _selectedType,
                onChanged: (v) {
                  if (v != null) setState(() => _selectedType = v);
                },
                child: Column(
                  children: widget.enabledTypes.map((type) {
                    final count = ExerciseGenerator.previewItemCount(
                      text: widget.partText,
                      pack: widget.pack,
                      type: type,
                      density: _density,
                    );
                    final enabled = count > 0;
                    final isSelected = _selectedType == type;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Card(
                        color: isSelected
                            ? theme.colorScheme.primaryContainer
                                .withValues(alpha: 0.45)
                            : null,
                        child: ListTile(
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          enabled: enabled,
                          leading: Icon(_iconForType(type)),
                          title: Text(_titleForType(l10n, type)),
                          subtitle: Text(
                            enabled
                                ? '${_descForType(l10n, type)} · ${l10n.pickerItemsCount(count)}'
                                : switch (type) {
                                    ExerciseType.paragraphOrder =>
                                      l10n.pickerNeedsMoreParagraphs,
                                    ExerciseType.sentenceOrder =>
                                      l10n.pickerNeedsMoreSentences,
                                    _ => l10n.pickerNotEnoughItems,
                                  },
                          ),
                          trailing: Radio<ExerciseType>(
                            value: type,
                            enabled: enabled,
                          ),
                          onTap: enabled
                              ? () => setState(() => _selectedType = type)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (_selectedType.supportsInputModes) ...[
                const SizedBox(height: 12),
                Text(l10n.pickerInputMode, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<ClozeInputMode>(
                  segments: [
                    ButtonSegment(
                      value: ClozeInputMode.multipleChoice,
                      label: Text(l10n.pickerModeMultipleChoice),
                    ),
                    ButtonSegment(
                      value: ClozeInputMode.wordBank,
                      label: Text(l10n.pickerModeWordBank),
                    ),
                    ButtonSegment(
                      value: ClozeInputMode.typeIn,
                      label: Text(l10n.pickerModeTypeIn),
                    ),
                  ],
                  selected: {_inputMode},
                  onSelectionChanged: (v) =>
                      setState(() => _inputMode = v.first),
                ),
              ],
              if (_selectedType.isCloze) ...[
                const SizedBox(height: 14),
                Text(l10n.pickerDensity, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<GapDensity>(
                  segments: [
                    ButtonSegment(
                      value: GapDensity.light,
                      label: Text(l10n.pickerDensityLight),
                    ),
                    ButtonSegment(
                      value: GapDensity.standard,
                      label: Text(l10n.pickerDensityStandard),
                    ),
                    ButtonSegment(
                      value: GapDensity.full,
                      label: Text(l10n.pickerDensityFull),
                    ),
                  ],
                  selected: {_density},
                  onSelectionChanged: (v) => setState(() => _density = v.first),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.pickerInstantFeedback),
                  value: _instantFeedback,
                  onChanged: (v) => setState(() => _instantFeedback = v),
                ),
                if (_selectedType == ExerciseType.cTest ||
                    (_selectedType.supportsInputModes &&
                        _inputMode == ClozeInputMode.typeIn))
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.pickerCaseSensitive),
                    value: _caseSensitive,
                    onChanged: (v) => setState(() => _caseSensitive = v),
                  ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: selectedCount > 0
                    ? () {
                        final resumeMatches = _selectionMatchesInProgress;
                        final saved = widget.inProgressSession;
                        Navigator.pop(context);
                        final route = resumeMatches && saved != null
                            ? '/exercise/${widget.entry.id}?sessionId=${saved.id}'
                            : '/exercise/${widget.entry.id}?fresh=1';
                        context.push(
                          route,
                          extra: ExerciseConfig(
                            type: _selectedType,
                            inputMode: _inputMode,
                            density: _density,
                            instantFeedback: _instantFeedback,
                            caseSensitive: _caseSensitive,
                            partIndex: widget.partIndex,
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    _selectionMatchesInProgress
                        ? l10n.readerContinueExercise
                        : l10n.pickerStartExercise,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  IconData _iconForType(ExerciseType type) {
    return switch (type) {
      ExerciseType.articles => Icons.article_outlined,
      ExerciseType.prepositions => Icons.alt_route_rounded,
      ExerciseType.conjunctions => Icons.link_rounded,
      ExerciseType.auxiliaries => Icons.bolt_outlined,
      ExerciseType.missingWords => Icons.extension_outlined,
      ExerciseType.cTest => Icons.short_text_rounded,
      ExerciseType.paragraphOrder => Icons.reorder_rounded,
      ExerciseType.sentenceOrder => Icons.format_list_numbered_rounded,
      ExerciseType.wordOrder => Icons.sort_by_alpha_rounded,
    };
  }

  String _titleForType(AppLocalizations l10n, ExerciseType type) =>
      exerciseTypeLabel(l10n, type);

  String _descForType(AppLocalizations l10n, ExerciseType type) {
    return switch (type) {
      ExerciseType.articles => l10n.pickerExerciseArticlesDesc,
      ExerciseType.prepositions => l10n.pickerExercisePrepositionsDesc,
      ExerciseType.conjunctions => l10n.pickerExerciseConjunctionsDesc,
      ExerciseType.auxiliaries => l10n.pickerExerciseAuxiliariesDesc,
      ExerciseType.missingWords => l10n.pickerExerciseMissingWordsDesc,
      ExerciseType.cTest => l10n.pickerExerciseCTestDesc,
      ExerciseType.paragraphOrder => l10n.pickerExerciseParagraphOrderDesc,
      ExerciseType.sentenceOrder => l10n.pickerExerciseSentenceOrderDesc,
      ExerciseType.wordOrder => l10n.pickerExerciseWordOrderDesc,
    };
  }
}
