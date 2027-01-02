import 'dart:math';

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
import '../../../domain/models/exercise_progress.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/readability_estimator.dart';
import '../../../domain/nlp/text_chunker.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';
import '../../../l10n/app_localizations.dart';
import '../../discover/data/url_import_service.dart';
import '../../share/presentation/share_collection_sheet.dart';
import 'exercise_settings_sheet.dart';
import 'library_screen.dart';

final collectionDetailProvider =
    StreamProvider.autoDispose.family<CollectionDetail?, int>((ref, id) {
  return ref.watch(appDatabaseProvider).watchCollectionDetail(id);
});

class CollectionDetailScreen extends ConsumerStatefulWidget {
  const CollectionDetailScreen({
    super.key,
    required this.collectionId,
    this.random,
  });

  final int collectionId;
  final Random? random;

  @override
  ConsumerState<CollectionDetailScreen> createState() =>
      _CollectionDetailScreenState();
}

class _CollectionDetailScreenState
    extends ConsumerState<CollectionDetailScreen> {
  final Set<int> _downloadingChapterIds = {};
  bool _batchDownloading = false;
  bool _cancelBatch = false;
  int _batchDone = 0;
  int _batchTotal = 0;

  Future<int?> _downloadChapter(
    CollectionEntry collection,
    CollectionChapter chapter,
  ) async {
    final sourceUrl = chapter.sourceUrl;
    if (sourceUrl == null || sourceUrl.isEmpty) return null;

    setState(() => _downloadingChapterIds.add(chapter.id));
    final db = ref.read(appDatabaseProvider);
    final urlService = ref.read(urlImportServiceProvider);
    final packs = ref.read(languagePacksProvider).valueOrNull;
    final pack = packs?[collection.languageCode];

    try {
      final full = await urlService.fetchArticleFromUrl(
        rawUrl: sourceUrl,
        fallbackLanguageCode: collection.languageCode,
      );
      final body = full.body.trim();
      final level = ReadabilityEstimator.estimateCefr(
        body,
        metric: pack?.readabilityMetric ?? 'lix',
        abbreviations: pack?.abbreviations ?? const [],
      );
      final textId = await db.saveDownloadedChapterText(
        collectionId: collection.id,
        chapterId: chapter.id,
        chapterOrder: chapter.chapterOrder,
        languageCode: collection.languageCode,
        title: chapter.title.isNotEmpty ? chapter.title : full.title,
        body: body,
        cefrLevel: level.name,
        wordCount: UnicodeTokenizer.countWords(body),
        sourceId: full.sourceId,
        sourceName: full.sourceName,
        sourceUrl: full.sourceUrl,
        license: full.license,
        author: full.author ?? collection.author,
      );
      return textId;
    } catch (_) {
      if (mounted && !_batchDownloading) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).collectionDownloadError),
            ),
          );
      }
      return null;
    } finally {
      if (mounted) {
        setState(() => _downloadingChapterIds.remove(chapter.id));
      }
    }
  }

  Future<void> _downloadAllRemaining(
    CollectionEntry collection,
    List<CollectionChapterWithText> chapters,
  ) async {
    final pending = chapters
        .where(
          (c) =>
              !c.isDownloaded &&
              c.chapter.sourceUrl != null &&
              c.chapter.sourceUrl!.isNotEmpty,
        )
        .toList();
    if (pending.isEmpty || _batchDownloading) return;

    setState(() {
      _batchDownloading = true;
      _cancelBatch = false;
      _batchDone = 0;
      _batchTotal = pending.length;
    });

    for (var i = 0; i < pending.length && !_cancelBatch; i += 2) {
      final batch = pending.skip(i).take(2).toList();
      await Future.wait(
        batch.map((c) async {
          await _downloadChapter(collection, c.chapter);
          if (mounted) {
            setState(() => _batchDone++);
          }
        }),
      );
    }

    if (mounted) {
      setState(() => _batchDownloading = false);
    }
  }

  Future<void> _showEditDialog(CollectionEntry collection) async {
    final l10n = AppLocalizations.of(context);
    final titleController = TextEditingController(text: collection.title);
    final descController =
        TextEditingController(text: collection.description ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(l10n.collectionEditTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: l10n.collectionNameField),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: InputDecoration(
                labelText: l10n.collectionDescriptionField,
              ),
              minLines: 2,
              maxLines: 4,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    final nextTitle = titleController.text.trim();
    final nextDesc = descController.text.trim();
    titleController.dispose();
    descController.dispose();

    if (saved == true && nextTitle.isNotEmpty) {
      await ref.read(appDatabaseProvider).updateCollection(
            collectionId: collection.id,
            title: nextTitle,
            description: nextDesc,
          );
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.collectionUpdated)));
      }
    }
  }

  Future<void> _confirmDelete(CollectionEntry collection) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(l10n.collectionDeleteTitle),
        content: Text(l10n.collectionDeleteBody),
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
    if (confirmed == true && mounted) {
      await ref.read(appDatabaseProvider).deleteCollection(collection.id);
      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/library');
        }
      }
    }
  }

  Future<void> _showAddTextSheet(CollectionEntry collection) async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(appDatabaseProvider);
    final standalone =
        await db.getStandaloneTextsForLanguage(collection.languageCode);
    if (!mounted) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.collectionAddText,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.pop(ctx);
                  context.push('/import-text?collectionId=${collection.id}');
                },
                icon: const Icon(Icons.note_add_outlined),
                label: Text(l10n.libraryAddText),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.collectionAddExistingText,
                style: Theme.of(ctx).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (standalone.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    l10n.collectionNoStandaloneTexts,
                    style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                        ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(ctx).height * 0.4,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: standalone.length,
                    itemBuilder: (context, index) {
                      final t = standalone[index];
                      final level = CefrLevel.fromCode(t.cefrLevel);
                      return ListTile(
                        leading: CircleAvatar(
                          radius: 14,
                          backgroundColor: level.badgeColor(
                            Theme.of(ctx).brightness,
                          ),
                          child: Text(
                            level.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          t.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(l10n.libraryWordCount(t.wordCount)),
                        trailing: const Icon(Icons.add_circle_outline),
                        onTap: () async {
                          await db.addExistingTextToCollection(
                            collectionId: collection.id,
                            textId: t.id,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsSheet(CollectionEntry collection) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ExerciseSettingsSheet.forCollection(collection: collection),
    );
  }

  String _settingsSummary(AppLocalizations l10n, CollectionEntry c) {
    return formatExerciseSettingsSummary(
      l10n,
      defaultExerciseType: c.defaultExerciseType,
      defaultInputMode: c.defaultInputMode,
      defaultDensity: c.defaultDensity,
      defaultParagraphsPerPart: c.defaultParagraphsPerPart,
      defaultInstantFeedback: c.defaultInstantFeedback,
      defaultCaseSensitive: c.defaultCaseSensitive,
      emptyFallback: l10n.collectionSettingsSummaryDefault,
    );
  }

  Future<void> _startExerciseForText({
    required CollectionEntry collection,
    required TextEntry entry,
  }) async {
    final existing = await ref
        .read(appDatabaseProvider)
        .getLatestInProgressSessionForText(entry.id);
    if (!mounted) return;
    if (existing != null) {
      context.push(
        '/exercise/${entry.id}?sessionId=${existing.id}',
        extra: ExerciseSessionSnapshot.resolveConfig(
          exerciseType: existing.exerciseType,
          inputMode: existing.inputMode,
          density: existing.density,
          snapshotJson: existing.snapshotJson,
        ),
      );
      return;
    }

    final pack =
        ref.read(languagePacksProvider).valueOrNull?[entry.languageCode];
    if (pack == null) {
      context.push('/reader/${entry.id}');
      return;
    }

    final appParagraphs = ref.read(appPreferencesProvider).paragraphsPerPart;
    final paragraphsPerPart = entry.defaultParagraphsPerPart ??
        collection.defaultParagraphsPerPart ??
        appParagraphs;
    final parts = TextChunker.splitIntoParts(
      entry.body,
      paragraphsPerPart: paragraphsPerPart,
    );
    final partText = parts.isEmpty ? entry.body : parts.first;

    final inputMode = ClozeInputMode.fromName(
      entry.defaultInputMode ?? collection.defaultInputMode,
    );
    final density = GapDensity.fromName(
      entry.defaultDensity ?? collection.defaultDensity,
    );
    final instantFeedback = entry.defaultInstantFeedback ??
        collection.defaultInstantFeedback ??
        true;
    final caseSensitive = entry.defaultCaseSensitive ??
        collection.defaultCaseSensitive ??
        false;
    final preferredTypeStr =
        entry.defaultExerciseType ?? collection.defaultExerciseType;

    final activeTypeList = pack.filterSupportedExercises(
      ref.read(appPreferencesProvider).activeExerciseTypeList,
    );
    ExerciseType? selectedType;
    if (preferredTypeStr != null) {
      final preferred = ExerciseType.fromName(preferredTypeStr);
      if (activeTypeList.contains(preferred)) {
        final count = ExerciseGenerator.previewItemCount(
          text: partText,
          pack: pack,
          type: preferred,
          density: density,
        );
        if (count > 0) {
          selectedType = preferred;
        }
      }
    }
    selectedType ??= ExerciseGenerator.pickRandomEligibleType(
      text: partText,
      pack: pack,
      enabledTypes: activeTypeList,
      density: density,
      random: widget.random,
    );

    if (selectedType == null) {
      context.push('/reader/${entry.id}');
      return;
    }

    context.push(
      '/exercise/${entry.id}',
      extra: ExerciseConfig(
        type: selectedType,
        inputMode: inputMode,
        density: density,
        instantFeedback: instantFeedback,
        caseSensitive: caseSensitive,
        partIndex: 0,
      ),
    );
  }

  Future<void> _startCollectionExercise(
    CollectionEntry collection,
    List<CollectionChapterWithText> chapters,
  ) async {
    final existing = await ref
        .read(appDatabaseProvider)
        .getLatestInProgressSessionForCollection(collection.id);
    if (!mounted) return;
    if (existing != null) {
      context.push(
        '/exercise/${existing.textId}?sessionId=${existing.id}',
        extra: ExerciseSessionSnapshot.resolveConfig(
          exerciseType: existing.exerciseType,
          inputMode: existing.inputMode,
          density: existing.density,
          snapshotJson: existing.snapshotJson,
        ),
      );
      return;
    }

    TextEntry? target = chapters
        .where((c) => c.textEntry != null && c.textEntry!.lastPracticedAt == null)
        .firstOrNull
        ?.textEntry;
    target ??= chapters.where((c) => c.textEntry != null).firstOrNull?.textEntry;

    if (target == null) {
      final firstRemote = chapters
          .where(
            (c) =>
                !c.isDownloaded &&
                c.chapter.sourceUrl != null &&
                c.chapter.sourceUrl!.isNotEmpty,
          )
          .firstOrNull;
      if (firstRemote == null) return;
      final downloadedId = await _downloadChapter(
        collection,
        firstRemote.chapter,
      );
      if (!mounted || downloadedId == null) return;
      target = await ref.read(appDatabaseProvider).getTextById(downloadedId);
      if (!mounted || target == null) return;
    }

    await _startExerciseForText(collection: collection, entry: target);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(appDatabaseProvider);
    final scores = ref.watch(bestScoresByTextProvider).valueOrNull ?? const {};
    final detailAsync = ref.watch(collectionDetailProvider(widget.collectionId));
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;

    return detailAsync.when(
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
      data: (detail) {
        if (detail == null) {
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
            body: const Center(child: Text('Collection not found')),
          );
        }

        final collection = detail.collection;
        final chapters = detail.chapters;
        final downloadedCount = chapters.where((c) => c.isDownloaded).length;
        final practicedCount =
            chapters.where((c) => c.textEntry?.lastPracticedAt != null).length;
        final hasPendingRemote = chapters.any(
          (c) =>
              !c.isDownloaded &&
              c.chapter.sourceUrl != null &&
              c.chapter.sourceUrl!.isNotEmpty,
        );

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
            actions: [
              IconButton(
                icon: Icon(
                  collection.isFavorite ? Icons.star : Icons.star_border,
                  color: collection.isFavorite ? Colors.amber.shade700 : null,
                ),
                tooltip: collection.isFavorite
                    ? l10n.favoriteRemoveTooltip
                    : l10n.favoriteAddTooltip,
                onPressed: () => db.toggleCollectionFavorite(collection.id),
              ),
              IconButton(
                icon: const Icon(Icons.tune_rounded),
                tooltip: l10n.collectionSettingsTitle,
                onPressed: () => _showSettingsSheet(collection),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: l10n.shareCollectionTitle,
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ShareCollectionSheet(
                    collectionId: collection.id,
                    title: collection.title,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: l10n.collectionEditTitle,
                onPressed: () => _showEditDialog(collection),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.collectionDeleteAction,
                onPressed: () => _confirmDelete(collection),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                collection.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (collection.author != null &&
                  collection.author!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  collection.author!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: readingTheme.paperMuted,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                l10n.collectionProgressSummary(
                  downloadedCount,
                  chapters.length,
                  practicedCount,
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (collection.description != null &&
                  collection.description!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  collection.description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (chapters.isNotEmpty)
                    FilledButton.icon(
                      onPressed: _batchDownloading
                          ? null
                          : () => _startCollectionExercise(
                                collection,
                                chapters,
                              ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l10n.collectionStartExercise),
                    ),
                  if (hasPendingRemote && !_batchDownloading)
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          _downloadAllRemaining(collection, chapters),
                      icon: const Icon(Icons.download_for_offline_outlined),
                      label: Text(l10n.collectionDownloadAll),
                    ),
                  OutlinedButton.icon(
                    onPressed: _batchDownloading
                        ? null
                        : () => _showAddTextSheet(collection),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.collectionAddText),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: Text(l10n.collectionSettingsTitle),
                  subtitle: Text(
                    _settingsSummary(l10n, collection),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showSettingsSheet(collection),
                ),
              ),
              if (_batchDownloading) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.collectionDownloadingProgress(
                                  _batchDone,
                                  _batchTotal,
                                ),
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  setState(() => _cancelBatch = true),
                              child: Text(l10n.cancel),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: _batchTotal > 0 ? _batchDone / _batchTotal : 0,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (chapters.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    l10n.collectionEmptyChapters,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (var i = 0; i < chapters.length; i++)
                  _ChapterTile(
                    displayOrder: i + 1,
                    item: chapters[i],
                    bestScorePercent: chapters[i].textEntry != null
                        ? scores[chapters[i].textEntry!.id]
                        : null,
                    downloading:
                        _downloadingChapterIds.contains(chapters[i].chapter.id),
                    onTap: () async {
                      final entry = chapters[i].textEntry;
                      if (entry != null) {
                        context.push('/reader/${entry.id}');
                        return;
                      }
                      final downloadedId = await _downloadChapter(
                        collection,
                        chapters[i].chapter,
                      );
                      if (downloadedId != null && context.mounted) {
                        context.push('/reader/$downloadedId');
                      }
                    },
                    onRemove: () => db.removeChapterFromCollection(
                      chapterId: chapters[i].chapter.id,
                      deleteText: false,
                    ),
                    onConfigureSettings: chapters[i].textEntry == null
                        ? null
                        : () => showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => ExerciseSettingsSheet.forText(
                                textEntry: chapters[i].textEntry!,
                                parentCollection: collection,
                              ),
                            ),
                    onStartExercise: chapters[i].textEntry == null
                        ? null
                        : () => _startExerciseForText(
                              collection: collection,
                              entry: chapters[i].textEntry!,
                            ),
                  ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              SourceAttributionFooter(
                sourceName: collection.sourceName,
                license: collection.license,
                sourceUrl: collection.sourceUrl,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.displayOrder,
    required this.item,
    required this.bestScorePercent,
    required this.downloading,
    required this.onTap,
    required this.onRemove,
    this.onConfigureSettings,
    this.onStartExercise,
  });

  final int displayOrder;
  final CollectionChapterWithText item;
  final int? bestScorePercent;
  final bool downloading;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final VoidCallback? onConfigureSettings;
  final VoidCallback? onStartExercise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final textEntry = item.textEntry;
    final level =
        textEntry != null ? CefrLevel.fromCode(textEntry.cefrLevel) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          radius: 15,
          backgroundColor: textEntry != null
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          child: Text(
            '$displayOrder',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: textEntry != null
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        title: Text(
          textEntry?.title ?? item.chapter.title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: textEntry != null
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: level!.badgeColor(theme.brightness),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        level.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      l10n.libraryWordCount(textEntry.wordCount),
                      style: theme.textTheme.labelSmall,
                    ),
                    if (bestScorePercent != null)
                      Text(
                        '· ${l10n.libraryBestScore(bestScorePercent!)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (hasCustomTextExerciseSettings(textEntry))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          l10n.textSettingsCustomBadge,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              )
            : Text(
                l10n.collectionDownloadChapter,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
        trailing: downloading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (textEntry != null && onConfigureSettings != null)
                    IconButton(
                      icon: Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: hasCustomTextExerciseSettings(textEntry)
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline,
                      ),
                      tooltip: l10n.collectionSettingsTitle,
                      visualDensity: VisualDensity.compact,
                      onPressed: onConfigureSettings,
                    ),
                  if (textEntry == null)
                    Icon(
                      Icons.download_outlined,
                      size: 20,
                      color: theme.colorScheme.primary,
                    )
                  else if (onStartExercise != null)
                    IconButton(
                      icon: Icon(
                        Icons.play_arrow_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      tooltip: l10n.collectionStartExercise,
                      visualDensity: VisualDensity.compact,
                      onPressed: onStartExercise,
                    )
                  else
                    const Icon(Icons.chevron_right),
                  PopupMenuButton<String>(
                    iconSize: 18,
                    onSelected: (value) {
                      if (value == 'remove') onRemove();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'remove',
                        child: Text(l10n.collectionRemoveChapter),
                      ),
                    ],
                  ),
                ],
              ),
        onTap: downloading ? null : onTap,
      ),
    );
  }
}
