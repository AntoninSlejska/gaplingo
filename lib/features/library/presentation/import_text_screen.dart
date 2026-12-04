import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/readability_estimator.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';
import '../../../l10n/app_localizations.dart';
import '../../discover/data/url_import_service.dart';
import '../../discover/domain/text_source_adapter.dart';

class ImportTextScreen extends ConsumerStatefulWidget {
  const ImportTextScreen({super.key, this.initialCollectionId});

  final int? initialCollectionId;

  @override
  ConsumerState<ImportTextScreen> createState() => _ImportTextScreenState();
}

class _ImportTextScreenState extends ConsumerState<ImportTextScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fetchUrlController = TextEditingController();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _sourceController = TextEditingController();
  final _urlController = TextEditingController();

  CefrLevel _selectedLevel = CefrLevel.b1;
  bool _manualOverride = false;
  bool _fetchingUrl = false;
  bool _saving = false;
  String? _urlFetchError;
  RemoteTextFull? _fetchedCollection;

  @override
  void dispose() {
    _fetchUrlController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    _sourceController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _updateEstimatedLevel() {
    if (_manualOverride) return;
    final text = _bodyController.text;
    if (text.trim().length < 20) return;

    final lang = ref.read(appPreferencesProvider).targetLanguageCode;
    final pack = ref.read(languagePacksProvider).valueOrNull?[lang];
    final estimated = ReadabilityEstimator.estimateCefr(
      text,
      metric: pack?.readabilityMetric ?? 'lix',
      abbreviations: pack?.abbreviations ?? const [],
    );
    if (estimated != _selectedLevel) {
      setState(() => _selectedLevel = estimated);
    }
  }

  Future<void> _fetchFromUrl() async {
    final l10n = AppLocalizations.of(context);
    final raw = _fetchUrlController.text.trim();
    final parsed = Uri.tryParse(raw);
    if (parsed == null ||
        (parsed.scheme != 'http' && parsed.scheme != 'https') ||
        parsed.host.trim().isEmpty) {
      setState(() => _urlFetchError = l10n.importInvalidUrl);
      return;
    }

    setState(() {
      _fetchingUrl = true;
      _urlFetchError = null;
      _fetchedCollection = null;
    });

    final fallbackLang = ref.read(appPreferencesProvider).targetLanguageCode;
    final service = ref.read(urlImportServiceProvider);

    try {
      final fetched = await service.fetchArticleFromUrl(
        rawUrl: raw,
        fallbackLanguageCode: fallbackLang,
      );
      if (!mounted) return;
      _titleController.text = fetched.title;
      _bodyController.text = fetched.body;
      _sourceController.text = fetched.sourceName;
      _urlController.text = fetched.sourceUrl;
      _manualOverride = false;
      _updateEstimatedLevel();
      setState(() {
        _fetchingUrl = false;
        _fetchedCollection = fetched.hasChapters ? fetched : null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.importFetchSuccess)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _fetchingUrl = false;
        _urlFetchError = l10n.importFetchError;
      });
    }
  }

  Future<void> _saveFetchedAsCollection() async {
    final full = _fetchedCollection;
    if (full == null || _saving) return;

    setState(() => _saving = true);
    final db = ref.read(appDatabaseProvider);
    final service = ref.read(urlImportServiceProvider);
    final packs = ref.read(languagePacksProvider).valueOrNull;
    final pack = packs?[full.languageCode];

    final collectionId = await db.saveRemoteCollection(
      languageCode: full.languageCode,
      title: full.title,
      description: full.isCollectionOnly ? null : full.body.trim(),
      sourceId: full.sourceId,
      sourceName: full.sourceName,
      sourceUrl: full.sourceUrl,
      license: full.license,
      author: full.author,
      chapters: full.chapters
          .map(
            (c) => (order: c.order, title: c.title, sourceUrl: c.sourceUrl),
          )
          .toList(),
    );

    try {
      final detail = await db.watchCollectionDetail(collectionId).first;
      final first = detail?.chapters.firstOrNull;
      if (first != null &&
          !first.isDownloaded &&
          first.chapter.sourceUrl != null &&
          first.chapter.sourceUrl!.isNotEmpty) {
        final chapterFull = await service.fetchArticleFromUrl(
          rawUrl: first.chapter.sourceUrl!,
          fallbackLanguageCode: full.languageCode,
        );
        final body = chapterFull.body.trim();
        if (body.isNotEmpty) {
          final level = ReadabilityEstimator.estimateCefr(
            body,
            metric: pack?.readabilityMetric ?? 'lix',
            abbreviations: pack?.abbreviations ?? const [],
          );
          await db.saveDownloadedChapterText(
            collectionId: collectionId,
            chapterId: first.chapter.id,
            chapterOrder: first.chapter.chapterOrder,
            languageCode: full.languageCode,
            title: first.chapter.title.isNotEmpty
                ? first.chapter.title
                : chapterFull.title,
            body: body,
            cefrLevel: level.name,
            wordCount: UnicodeTokenizer.countWords(body),
            sourceId: chapterFull.sourceId,
            sourceName: chapterFull.sourceName,
            sourceUrl: chapterFull.sourceUrl,
            license: chapterFull.license,
            author: chapterFull.author,
          );
        }
      }
    } catch (_) {
      // Leave Chapter 1 downloadable inside CollectionDetailScreen.
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.collectionSavedSnackbar)),
    );
    context.pushReplacement('/collection/$collectionId');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final db = ref.read(appDatabaseProvider);
    final lang = ref.read(appPreferencesProvider).targetLanguageCode;
    final body = _bodyController.text.trim();
    final id = await db.insertUserText(
      languageCode: lang,
      title: _titleController.text,
      body: body,
      cefrLevel: _selectedLevel.name,
      wordCount: UnicodeTokenizer.countWords(body),
      sourceName: _sourceController.text,
      sourceUrl: _urlController.text,
    );
    if (widget.initialCollectionId != null) {
      await db.addExistingTextToCollection(
        collectionId: widget.initialCollectionId!,
        textId: id,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).importSavedSuccess)),
    );
    context.pushReplacement('/reader/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = ref.watch(
      appPreferencesProvider.select((s) => s.targetLanguageCode),
    );
    final pack = ref.watch(languagePacksProvider).valueOrNull?[lang];
    final langName = pack?.nativeName ?? lang.toUpperCase();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.importFromUrlTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _fetchUrlController,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              hintText: l10n.importFromUrlHint,
                              isDense: true,
                              errorText: _urlFetchError,
                            ),
                            onSubmitted: (_) {
                              if (!_fetchingUrl) _fetchFromUrl();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(
                          onPressed: _fetchingUrl ? null : _fetchFromUrl,
                          child: _fetchingUrl
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(l10n.importFetchButton),
                        ),
                      ],
                    ),
                    if (_fetchedCollection != null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saving ? null : _saveFetchedAsCollection,
                          icon: const Icon(Icons.collections_bookmark_outlined),
                          label: Text(
                            l10n.importAsCollectionButton(
                              _fetchedCollection!.chapters.length,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: l10n.importTitleField),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.importTitleRequired : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bodyController,
              decoration: InputDecoration(
                labelText: l10n.importBodyField,
                hintText: l10n.importBodyHint(langName),
                alignLabelWithHint: true,
              ),
              minLines: 7,
              maxLines: 14,
              onChanged: (_) => _updateEstimatedLevel(),
              validator: (v) =>
                  (v == null || v.trim().length < 40) ? l10n.importBodyTooShort : null,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.importEstimatedLevel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CefrLevel.values.map((lvl) {
                return ChoiceChip(
                  label: Text(lvl.label),
                  selected: _selectedLevel == lvl,
                  onSelected: (_) {
                    setState(() {
                      _selectedLevel = lvl;
                      _manualOverride = true;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sourceController,
              decoration: InputDecoration(labelText: l10n.importSourceField),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _urlController,
              decoration: InputDecoration(labelText: l10n.importUrlField),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(l10n.importSaveButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
