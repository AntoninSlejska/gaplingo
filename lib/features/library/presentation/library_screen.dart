import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/supported_languages.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/language_pack.dart';
import '../../../l10n/app_localizations.dart';
import '../../share/presentation/import_share_dialog.dart';

final _cefrFilterProvider = StateProvider<String?>((ref) {
  final preferred = ref.watch(
    appPreferencesProvider.select((s) => s.preferredCefrLevel),
  );
  return preferred.isEmpty ? null : preferred;
});
final _favoritesOnlyProvider = StateProvider<bool>((ref) => false);
final _searchQueryProvider = StateProvider<String>((ref) => '');

final libraryTextsProvider = StreamProvider<List<TextEntry>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  final level = ref.watch(_cefrFilterProvider);
  final favOnly = ref.watch(_favoritesOnlyProvider);
  final query = ref.watch(_searchQueryProvider);

  return db.watchTexts(
    languageCode: lang,
    cefrLevel: level,
    favoritesOnly: favOnly,
    searchQuery: query,
    excludeCollectionItems: query.trim().isEmpty,
  );
});

final libraryCollectionsProvider = StreamProvider<List<CollectionSummary>>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  final favOnly = ref.watch(_favoritesOnlyProvider);
  final query = ref.watch(_searchQueryProvider);

  return db.watchCollections(
    languageCode: lang,
    favoritesOnly: favOnly,
    searchQuery: query,
  );
});

final bestScoresByTextProvider = StreamProvider<Map<int, int>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  return db.watchBestScorePercentByText(lang);
});

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  bool _searching = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(appPreferencesProvider);
    final selectedLevel = ref.watch(_cefrFilterProvider);
    final favOnly = ref.watch(_favoritesOnlyProvider);
    final textsAsync = ref.watch(libraryTextsProvider);
    final scores = ref.watch(bestScoresByTextProvider).valueOrNull ?? const {};
    final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.librarySearchHint,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: (v) =>
                    ref.read(_searchQueryProvider.notifier).state = v,
              )
            : Text(l10n.appTitle),
        actions: [
          if (!_searching)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: PopupMenuButton<String>(
                tooltip: l10n.onboardingTargetLanguage,
                onSelected: (code) {
                  ref
                      .read(appPreferencesProvider.notifier)
                      .setTargetLanguage(code);
                },
                itemBuilder: (context) {
                  final entries = packs.values.isNotEmpty
                      ? packs.values
                      : const <LanguagePack>[];
                  if (entries.isEmpty) {
                    return [
                      for (final lang in SupportedLanguages.targetLanguages)
                        PopupMenuItem(
                          value: lang.code,
                          child: Text(lang.labelWithCode),
                        ),
                    ];
                  }
                  return entries
                      .map(
                        (p) => PopupMenuItem(
                          value: p.code,
                          child: Row(
                            children: [
                              if (p.code == prefs.targetLanguageCode)
                                const Icon(Icons.check, size: 18)
                              else
                                const SizedBox(width: 18),
                              const SizedBox(width: 8),
                              Text('${p.nativeName} (${p.code.toUpperCase()})'),
                            ],
                          ),
                        ),
                      )
                      .toList();
                },
                child: Chip(
                  avatar: const Icon(Icons.translate, size: 16),
                  label: Text(prefs.targetLanguageCode.toUpperCase()),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.link_rounded),
            tooltip: l10n.shareImportTitle,
            onPressed: () => showImportShareDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined),
            tooltip: AppLocalizations.of(context).collectionNewButton,
            onPressed: () => _showCreateCollectionDialog(context, ref),
          ),
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _searchController.clear();
                  ref.read(_searchQueryProvider.notifier).state = '';
                }
              });
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/import-text'),
        icon: const Icon(Icons.add),
        label: Text(l10n.libraryAddText),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                FilterChip(
                  label: Text(l10n.libraryFavoritesOnly),
                  avatar: Icon(
                    favOnly ? Icons.star : Icons.star_outline,
                    size: 16,
                  ),
                  selected: favOnly,
                  onSelected: (v) =>
                      ref.read(_favoritesOnlyProvider.notifier).state = v,
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l10n.cefrAll),
                  selected: selectedLevel == null,
                  onSelected: (_) =>
                      ref.read(_cefrFilterProvider.notifier).state = null,
                ),
                const SizedBox(width: 6),
                ...CefrLevel.values.map((level) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(level.label),
                      selected: selectedLevel == level.name,
                      onSelected: (_) => ref
                          .read(_cefrFilterProvider.notifier)
                          .state = selectedLevel == level.name ? null : level.name,
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: textsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('$err')),
              data: (items) {
                return Consumer(
                  builder: (context, ref, _) {
                    final collectionsAsync =
                        ref.watch(libraryCollectionsProvider);
                    final collections = collectionsAsync.value ??
                        const <CollectionSummary>[];

                    if (collections.isEmpty && items.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.library_books_outlined,
                                size: 56,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.libraryEmptyTitle,
                                style: Theme.of(context).textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.libraryEmptyBody,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                      children: [
                        if (collections.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              l10n.collectionsSectionTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          ...collections.map(
                            (summary) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _CollectionLibraryCard(
                                summary: summary,
                                onTap: () => context.push(
                                  '/collection/${summary.collection.id}',
                                ),
                                onToggleFavorite: () => ref
                                    .read(appDatabaseProvider)
                                    .toggleCollectionFavorite(
                                      summary.collection.id,
                                    ),
                              ),
                            ),
                          ),
                          if (items.isNotEmpty) const SizedBox(height: 8),
                        ],
                        ...items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _TextLibraryCard(
                              entry: item,
                              bestScorePercent: scores[item.id],
                              onTap: () => context.push('/reader/${item.id}'),
                              onToggleFavorite: () => ref
                                  .read(appDatabaseProvider)
                                  .toggleFavorite(item.id),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TextLibraryCard extends StatelessWidget {
  const _TextLibraryCard({
    required this.entry,
    required this.bestScorePercent,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final TextEntry entry;
  final int? bestScorePercent;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final level = CefrLevel.fromCode(entry.cefrLevel);
    final readMinutes = (entry.wordCount / 160).ceil().clamp(1, 30);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: level.badgeColor(theme.brightness),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      level.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.sourceName,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      entry.isFavorite ? Icons.star : Icons.star_border,
                      color: entry.isFavorite
                          ? Colors.amber.shade700
                          : theme.colorScheme.outline,
                    ),
                    tooltip: entry.isFavorite
                        ? l10n.favoriteRemoveTooltip
                        : l10n.favoriteAddTooltip,
                    onPressed: onToggleFavorite,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entry.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                entry.body.replaceAll('\n', ' '),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaPill(
                    icon: Icons.notes_rounded,
                    label: l10n.libraryWordCount(entry.wordCount),
                  ),
                  _MetaPill(
                    icon: Icons.schedule_rounded,
                    label: l10n.libraryReadMinutes(readMinutes),
                  ),
                  if (bestScorePercent != null)
                    _MetaPill(
                      icon: Icons.verified_outlined,
                      label: l10n.libraryBestScore(bestScorePercent!),
                      highlighted: true,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: highlighted ? scheme.onPrimaryContainer : scheme.outline,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: highlighted
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                  fontWeight: highlighted ? FontWeight.w600 : null,
                ),
          ),
        ],
      ),
    );
  }
}

Future<void> _showCreateCollectionDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  try {
    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.collectionCreateTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.collectionNameField),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.collectionDescriptionField,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (created != true || nameCtrl.text.trim().isEmpty) return;
    final lang = ref.read(appPreferencesProvider).targetLanguageCode;
    final id = await ref.read(appDatabaseProvider).createUserCollection(
          languageCode: lang,
          title: nameCtrl.text.trim(),
          description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
        );
    if (context.mounted) {
      context.push('/collection/$id');
    }
  } finally {
    nameCtrl.dispose();
    descCtrl.dispose();
  }
}

class _CollectionLibraryCard extends StatelessWidget {
  const _CollectionLibraryCard({
    required this.summary,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final CollectionSummary summary;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final col = summary.collection;
    final subtitle = (col.description != null && col.description!.trim().isNotEmpty)
        ? col.description!.trim()
        : (col.author != null && col.author!.trim().isNotEmpty)
            ? col.author!.trim()
            : col.sourceName;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.secondary.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.collections_bookmark_outlined,
                          size: 13,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.collectionChapterCount(summary.totalChapters),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      col.sourceName,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      col.isFavorite ? Icons.star : Icons.star_border,
                      color: col.isFavorite ? Colors.amber.shade700 : null,
                      size: 20,
                    ),
                    tooltip: col.isFavorite
                        ? l10n.favoriteRemoveTooltip
                        : l10n.favoriteAddTooltip,
                    onPressed: onToggleFavorite,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                col.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != col.sourceName) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 10),
              _MetaPill(
                icon: Icons.download_done_rounded,
                label: l10n.collectionProgressSummary(
                  summary.downloadedCount,
                  summary.totalChapters,
                  summary.practicedCount,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
