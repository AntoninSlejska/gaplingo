import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = _activeQuery.trim().isEmpty
          ? await adapter.fetchLatest(languageCode: languageCode)
          : await adapter.search(
              languageCode: languageCode,
              query: _activeQuery.trim(),
            );
      if (!mounted) return;
      setState(() {
        _articles = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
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
                return const [
                  PopupMenuItem(value: 'de', child: Text('Deutsch (DE)')),
                  PopupMenuItem(value: 'en', child: Text('English (EN)')),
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
        itemCount: _articles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, idx) {
          final item = _articles[idx];
          final savedId = savedUrls[item.sourceUrl];
          return _DiscoverArticleCard(
            preview: item,
            savedTextId: savedId,
            onTap: () {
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
    required this.onTap,
  });

  final RemoteTextPreview preview;
  final int? savedTextId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final isSaved = savedTextId != null;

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
                children: [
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
                  else
                    Icon(
                      Icons.download_for_offline_outlined,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                ],
              ),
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
