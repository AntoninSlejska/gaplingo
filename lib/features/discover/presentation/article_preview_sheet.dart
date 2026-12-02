import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/source_attribution_footer.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/readability_estimator.dart';
import '../../../domain/nlp/text_chunker.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';
import '../../../l10n/app_localizations.dart';
import '../../dictionary/presentation/interactive_reader_text.dart';
import '../../dictionary/presentation/wiktionary_definition_sheet.dart';
import '../domain/text_source_adapter.dart';

class ArticlePreviewSheet extends ConsumerStatefulWidget {
  const ArticlePreviewSheet({
    super.key,
    required this.preview,
    required this.adapter,
    this.pack,
    this.existingSavedTextId,
  });

  final RemoteTextPreview preview;
  final TextSourceAdapter adapter;
  final LanguagePack? pack;
  final int? existingSavedTextId;

  @override
  ConsumerState<ArticlePreviewSheet> createState() =>
      _ArticlePreviewSheetState();
}

class _ArticlePreviewSheetState extends ConsumerState<ArticlePreviewSheet> {
  RemoteTextFull? _full;
  String? _error;
  bool _loading = true;
  bool _saving = false;
  CefrLevel _selectedLevel = CefrLevel.b1;

  @override
  void initState() {
    super.initState();
    _loadFull();
  }

  Future<void> _loadFull() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final full = await widget.adapter.fetchFull(widget.preview);
      if (!mounted) return;
      final estimated = _estimateLevel(full.body);
      setState(() {
        _full = full;
        _selectedLevel = estimated;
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

  CefrLevel _estimateLevel(String body) {
    return ReadabilityEstimator.estimateCefr(
      body,
      metric: widget.pack?.readabilityMetric ?? 'lix',
      abbreviations: widget.pack?.abbreviations ?? const [],
    );
  }

  Future<void> _save({required bool openReader}) async {
    final full = _full;
    if (full == null || _saving) return;

    setState(() => _saving = true);
    final bodyToSave = full.body.trim();
    final wordCount = UnicodeTokenizer.countWords(bodyToSave);

    final db = ref.read(appDatabaseProvider);
    final savedId = await db.saveRemoteText(
      languageCode: full.languageCode,
      title: full.title,
      body: bodyToSave,
      cefrLevel: _selectedLevel.name,
      wordCount: wordCount,
      sourceId: full.sourceId,
      sourceName: full.sourceName,
      sourceUrl: full.sourceUrl,
      license: full.license,
      author: full.author,
    );

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();

    if (openReader) {
      router.push('/reader/$savedId');
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.discoverSavedSnackbar)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final paragraphsPerPart = ref.watch(
      appPreferencesProvider.select((s) => s.paragraphsPerPart),
    );

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, scrollController) {
          if (_loading) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.discoverLoadingArticle),
                ],
              ),
            );
          }

          if (_error != null || _full == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 48,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.discoverErrorBody,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _loadFull,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.discoverRetry),
                    ),
                  ],
                ),
              ),
            );
          }

          final full = _full!;
          final fullWords = UnicodeTokenizer.countWords(full.body);
          final paragraphCount = UnicodeTokenizer.splitParagraphs(full.body).length;
          final parts = TextChunker.splitIntoParts(
            full.body,
            paragraphsPerPart: paragraphsPerPart,
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedLevel.badgeColor(theme.brightness),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _selectedLevel.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${full.sourceName} · ${l10n.libraryWordCount(fullWords)}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: readingTheme.paperMuted,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      full.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (parts.length > 1) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Chip(
                          avatar: const Icon(Icons.view_agenda_outlined, size: 16),
                          label: Text(
                            l10n.discoverPartsSummary(paragraphCount, parts.length),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      l10n.importEstimatedLevel,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: CefrLevel.values.map((lvl) {
                        return ChoiceChip(
                          label: Text(lvl.label),
                          selected: _selectedLevel == lvl,
                          onSelected: (_) {
                            setState(() {
                              _selectedLevel = lvl;
                            });
                          },
                        );
                      }).toList(),
                    ),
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
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: readingTheme.paperMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InteractiveReaderText(
                      body: full.body,
                      baseStyle: TextStyle(
                        fontSize: 16.5,
                        height: 1.6,
                        color: readingTheme.paperText,
                      ),
                      onWordTap: (word) => showWiktionaryDefinitionSheet(
                        context,
                        word: word,
                        textLanguageCode: full.languageCode,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 6),
                    SourceAttributionFooter(
                      sourceName: full.sourceName,
                      license: full.license,
                      sourceUrl: full.sourceUrl,
                    ),
                  ],
                ),
              ),
              Material(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  child: widget.existingSavedTextId != null
                      ? SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              final router = GoRouter.of(context);
                              Navigator.of(context).pop();
                              router.push('/reader/${widget.existingSavedTextId}');
                            },
                            icon: const Icon(Icons.menu_book_outlined),
                            label: Text(l10n.discoverOpenInReader),
                          ),
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _saving
                                    ? null
                                    : () => _save(openReader: false),
                                icon: const Icon(Icons.download_done_outlined),
                                label: Text(l10n.discoverSaveOffline),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _saving
                                    ? null
                                    : () => _save(openReader: true),
                                icon: const Icon(Icons.menu_book_rounded),
                                label: Text(l10n.discoverSaveAndRead),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
