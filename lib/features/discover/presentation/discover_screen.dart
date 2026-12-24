import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/supported_languages.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/language_pack.dart';
import '../../../l10n/app_localizations.dart';
import '../data/source_adapter_registry.dart';
import '../domain/text_source_adapter.dart';
import 'article_preview_sheet.dart';

final savedSourceUrlsProvider =
    StreamProvider.family<Map<String, int>, String>((ref, languageCode) {
  return ref.watch(appDatabaseProvider).watchSavedSourceUrls(languageCode);
});

final savedCollectionSourceUrlsProvider =
    StreamProvider.family<Map<String, int>, String>((ref, languageCode) {
  return ref
      .watch(appDatabaseProvider)
      .watchSavedCollectionSourceUrls(languageCode);
});

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _searchController = TextEditingController();

  String? _activeLanguage;
  String? _selectedSourceId;
  String _activeQuery = '';
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _loadGeneration = 0;
  String? _error;
  List<RemoteTextPreview> _articles = const [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  TextSourceAdapter? _resolveActiveAdapter(List<TextSourceAdapter> adapters) {
    if (adapters.isEmpty) return null;
    for (final a in adapters) {
      if (a.id == _selectedSourceId) return a;
    }
    return adapters.first;
  }

  Future<void> _loadArticles({
    required TextSourceAdapter adapter,
    required String languageCode,
  }) async {
    final gen = ++_loadGeneration;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _hasMore = true;
      _currentPage = 1;
      _error = null;
    });

    try {
      final results = _activeQuery.trim().isEmpty
          ? await adapter.fetchLatest(languageCode: languageCode)
          : await adapter.search(
              languageCode: languageCode,
              query: _activeQuery.trim(),
            );
      if (!mounted || gen != _loadGeneration) return;
      setState(() {
        _articles = results;
        _hasMore = results.isNotEmpty;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || gen != _loadGeneration) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<RemoteTextPreview> _filterUniqueNew(
    List<RemoteTextPreview> incoming, {
    required Set<String> seenUrls,
    required Set<String> seenTitles,
  }) {
    final unique = <RemoteTextPreview>[];
    for (final item in incoming) {
      final lowerTitle = item.title.toLowerCase();
      if (!seenUrls.add(item.sourceUrl) || !seenTitles.add(lowerTitle)) {
        continue;
      }
      unique.add(item);
    }
    return unique;
  }

  Future<void> _loadMoreArticles({
    required TextSourceAdapter adapter,
    required String languageCode,
  }) async {
    if (_loading || _loadingMore || !_hasMore) return;
    final gen = _loadGeneration;
    final query = _activeQuery.trim();
    var targetPage = _currentPage + 1;

    setState(() => _loadingMore = true);

    try {
      Future<List<RemoteTextPreview>> fetchPage(int page) {
        return query.isEmpty
            ? adapter.fetchLatest(languageCode: languageCode, page: page)
            : adapter.search(
                languageCode: languageCode,
                query: query,
                page: page,
              );
      }

      final seenUrls = _articles.map((a) => a.sourceUrl).toSet();
      final seenTitles = _articles.map((a) => a.title.toLowerCase()).toSet();

      final rawResults = await fetchPage(targetPage);
      if (!mounted || gen != _loadGeneration) return;

      var uniqueNew = _filterUniqueNew(
        rawResults,
        seenUrls: seenUrls,
        seenTitles: seenTitles,
      );

      // When browsing random/shuffled feeds, try once more if all items matched duplicates.
      if (query.isEmpty && rawResults.isNotEmpty && uniqueNew.isEmpty) {
        targetPage++;
        final retryResults = await fetchPage(targetPage);
        if (!mounted || gen != _loadGeneration) return;
        uniqueNew = _filterUniqueNew(
          retryResults,
          seenUrls: seenUrls,
          seenTitles: seenTitles,
        );
      }

      setState(() {
        _articles = [..._articles, ...uniqueNew];
        _currentPage = targetPage;
        _hasMore = uniqueNew.isNotEmpty;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || gen != _loadGeneration) return;
      setState(() => _loadingMore = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).discoverErrorBody)),
        );
    }
  }

  void _syncLanguageAndLoad(
    String lang,
    List<TextSourceAdapter> adapters,
  ) {
    if (adapters.isEmpty) return;
    final needsInitialLoad = _activeLanguage != lang ||
        (_selectedSourceId == null && _articles.isEmpty && !_loading && _error == null);
    if (!needsInitialLoad) return;

    _activeLanguage = lang;
    _selectedSourceId = adapters.first.id;
    _activeQuery = '';
    _searchController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadArticles(adapter: adapters.first, languageCode: lang);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(appPreferencesProvider);
    final lang = prefs.targetLanguageCode;
    final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};
    final pack = packs[lang];
    final adapters = ref.watch(sourceAdaptersForActiveLanguageProvider);
    final savedUrls =
        ref.watch(savedSourceUrlsProvider(lang)).valueOrNull ?? const {};
    final savedCollectionUrls =
        ref.watch(savedCollectionSourceUrlsProvider(lang)).valueOrNull ??
            const {};

    _syncLanguageAndLoad(lang, adapters);
    final activeAdapter = _resolveActiveAdapter(adapters);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.discoverTitle),
        actions: [
          PopupMenuButton<String>(
            tooltip: l10n.onboardingTargetLanguage,
            onSelected: (code) {
              ref.read(appPreferencesProvider.notifier).setTargetLanguage(code);
            },
            itemBuilder: (context) {
              final entries = packs.values.isNotEmpty
                  ? packs.values
                  : const <LanguagePack>[];
              if (entries.isEmpty) {
                return [
                  for (final langOption in SupportedLanguages.targetLanguages)
                    PopupMenuItem(
                      value: langOption.code,
                      child: Text(langOption.labelWithCode),
                    ),
                ];
              }
              return entries
                  .map(
                    (p) => PopupMenuItem(
                      value: p.code,
                      child: Row(
                        children: [
                          if (p.code == lang)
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
              label: Text(lang.toUpperCase()),
              visualDensity: VisualDensity.compact,
            ),
          ),
          IconButton(
            tooltip: l10n.discoverRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: activeAdapter == null || _loading
                ? null
                : () => _loadArticles(
                      adapter: activeAdapter,
                      languageCode: lang,
                    ),
          ),
          IconButton(
            tooltip: l10n.discoverPasteCta,
            icon: const Icon(Icons.paste_rounded),
            onPressed: () => context.push('/import-text'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (adapters.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                itemCount: adapters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final adapter = adapters[idx];
                  final selected = activeAdapter?.id == adapter.id;
                  return ChoiceChip(
                    label: Text(adapter.displayName),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selectedSourceId = adapter.id;
                      });
                      _loadArticles(adapter: adapter, languageCode: lang);
                    },
                  );
                },
              ),
            ),
          if (activeAdapter != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.discoverSearchHint(activeAdapter.displayName),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _activeQuery = '');
                            _loadArticles(
                              adapter: activeAdapter,
                              languageCode: lang,
                            );
                          },
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (query) {
                  setState(() => _activeQuery = query);
                  _loadArticles(adapter: activeAdapter, languageCode: lang);
                },
              ),
            ),
          Expanded(
            child: _buildBody(
              context,
              l10n: l10n,
              lang: lang,
              pack: pack,
              activeAdapter: activeAdapter,
              savedUrls: savedUrls,
              savedCollectionUrls: savedCollectionUrls,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AppLocalizations l10n,
    required String lang,
    required LanguagePack? pack,
    required TextSourceAdapter? activeAdapter,
    required Map<String, int> savedUrls,
    required Map<String, int> savedCollectionUrls,
  }) {
    if (activeAdapter == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 54,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.discoverErrorBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () =>
                    _loadArticles(adapter: activeAdapter, languageCode: lang),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.discoverRetry),
              ),
            ],
          ),
        ),
      );
    }

    if (_articles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 54,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.discoverEmptyTitle,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.discoverEmptyBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          _loadArticles(adapter: activeAdapter, languageCode: lang),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: _articles.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, idx) {
          if (idx == _articles.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: _hasMore
                    ? FilledButton.tonalIcon(
                        onPressed: _loadingMore
                            ? null
                            : () => _loadMoreArticles(
                                  adapter: activeAdapter,
                                  languageCode: lang,
                                ),
                        icon: _loadingMore
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.expand_more_rounded),
                        label: Text(
                          _loadingMore
                              ? l10n.discoverLoadingMore
                              : l10n.discoverLoadMore,
                        ),
                      )
                    : Text(
                        l10n.discoverNoMoreTexts,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
              ),
            );
          }

          final item = _articles[idx];
          final savedId = savedUrls[item.sourceUrl];
          final savedCollectionId = savedCollectionUrls[item.sourceUrl];
          return _DiscoverArticleCard(
            preview: item,
            savedTextId: savedId ?? savedCollectionId,
            isCollection: item.isCollection || savedCollectionId != null,
            onTap: () {
              if (savedCollectionId != null) {
                context.push('/collection/$savedCollectionId');
                return;
              }
              if (savedId != null) {
                context.push('/reader/$savedId');
                return;
              }
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => ArticlePreviewSheet(
                  preview: item,
                  adapter: activeAdapter,
                  pack: pack,
                  existingSavedTextId: savedId,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DiscoverArticleCard extends StatelessWidget {
  const _DiscoverArticleCard({
    required this.preview,
    required this.savedTextId,
    required this.isCollection,
    required this.onTap,
  });

  final RemoteTextPreview preview;
  final int? savedTextId;
  final bool isCollection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final isSaved = savedTextId != null;

    return Card(
      shape: isCollection
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: theme.colorScheme.secondary.withValues(alpha: 0.45),
              ),
            )
          : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!isCollection) ...[
                    Icon(
                      Icons.article_outlined,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                  ],
                  Expanded(
                    child: Text(
                      '${preview.sourceName} · ${preview.license}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isSaved)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: readingTheme.correctBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 14,
                            color: readingTheme.correctFg,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.discoverSavedBadge,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: readingTheme.correctFg,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (isCollection)
                    Icon(
                      Icons.collections_bookmark_outlined,
                      size: 20,
                      color: theme.colorScheme.secondary,
                    )
                  else
                    Icon(
                      Icons.download_for_offline_outlined,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                ],
              ),
              if (isCollection) ...[
                const SizedBox(height: 8),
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
                        preview.estimatedChapterCount != null
                            ? l10n.discoverCollectionChaptersBadge(
                                preview.estimatedChapterCount!,
                              )
                            : l10n.discoverCollectionBadge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                preview.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                preview.excerpt.replaceAll('\n', ' '),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
