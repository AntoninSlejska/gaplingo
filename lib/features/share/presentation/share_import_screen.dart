import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/widgets/source_attribution_footer.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/presentation/exercise_settings_sheet.dart';
import '../data/gist_share_service.dart';
import '../data/share_repository.dart';
import '../domain/share_payload.dart';

class ShareImportScreen extends ConsumerStatefulWidget {
  const ShareImportScreen({
    super.key,
    this.encodedData,
    this.gistId,
    this.rawJson,
  });

  final String? encodedData;
  final String? gistId;
  final String? rawJson;

  @override
  ConsumerState<ShareImportScreen> createState() => _ShareImportScreenState();
}

class _ShareImportScreenState extends ConsumerState<ShareImportScreen> {
  SharedExercisePayload? _exercise;
  SharedCollectionPayload? _collection;
  bool _loading = false;
  bool _saving = false;
  bool _missingLink = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPayload();
  }

  @override
  void didUpdateWidget(covariant ShareImportScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.encodedData != widget.encodedData ||
        oldWidget.gistId != widget.gistId ||
        oldWidget.rawJson != widget.rawJson) {
      _loadPayload();
    }
  }

  Future<void> _loadPayload() async {
    setState(() {
      _loading = true;
      _missingLink = false;
      _errorMessage = null;
      _exercise = null;
      _collection = null;
    });

    try {
      if (widget.encodedData != null && widget.encodedData!.trim().isNotEmpty) {
        final exercise = ShareCodec.decodeExercise(widget.encodedData!);
        setState(() {
          _exercise = exercise;
          _loading = false;
        });
        return;
      }

      if (widget.rawJson != null && widget.rawJson!.trim().isNotEmpty) {
        final raw = widget.rawJson!;
        if (raw.length > ShareCodec.maxCollectionJsonBytes) {
          throw const FormatException('Shared JSON payload is too large.');
        }
        final decoded = jsonDecode(raw);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Expected JSON object.');
        }
        if (decoded['kind'] == SharedCollectionPayload.payloadKind ||
            decoded.containsKey('items')) {
          final collection = SharedCollectionPayload.fromJson(decoded);
          setState(() {
            _collection = collection;
            _loading = false;
          });
        } else {
          final exercise = SharedExercisePayload.fromJson(decoded);
          setState(() {
            _exercise = exercise;
            _loading = false;
          });
        }
        return;
      }

      if (widget.gistId != null && widget.gistId!.trim().isNotEmpty) {
        final collection = await ref
            .read(gistShareServiceProvider)
            .fetchCollectionFromGist(widget.gistId!);
        if (!mounted) return;
        setState(() {
          _collection = collection;
          _loading = false;
        });
        return;
      }

      setState(() {
        _loading = false;
        _missingLink = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _ensureOnboarded(String languageCode) async {
    final prefs = ref.read(appPreferencesProvider);
    if (!prefs.hasCompletedOnboarding) {
      final packs = ref.read(languagePacksProvider).valueOrNull;
      final normalized = ShareCodec.normalizeLanguageCode(languageCode);
      final targetLang = (normalized != null &&
              packs != null &&
              packs.containsKey(normalized))
          ? normalized
          : prefs.targetLanguageCode;
      await ref.read(appPreferencesProvider.notifier).completeOnboarding(
            uiLocaleCode: prefs.uiLocaleCode,
            targetLanguageCode: targetLang,
            cefrLevel: prefs.preferredCefrLevel,
          );
    }
  }

  Future<void> _saveExercise({required bool startPractice}) async {
    final exercise = _exercise;
    if (exercise == null || _saving) return;

    setState(() => _saving = true);
    try {
      await _ensureOnboarded(exercise.languageCode);
      Map<String, LanguagePack>? loadedPacks;
      try {
        loadedPacks = await ref.read(languagePacksProvider.future);
      } catch (_) {
        loadedPacks = ref.read(languagePacksProvider).valueOrNull;
      }
      final pack = loadedPacks?[exercise.languageCode];
      final textId = await ref
          .read(shareRepositoryProvider)
          .importExercise(exercise, pack: pack);

      if (!mounted) return;
      final router = GoRouter.of(context);
      if (startPractice) {
        final prefs = ref.read(appPreferencesProvider);
        final fallbackTypes = pack != null
            ? pack.filterSupportedExercises(prefs.activeExerciseTypeList)
            : prefs.activeExerciseTypeList;
        final fallback = ExerciseConfig(
          type: fallbackTypes.isNotEmpty
              ? fallbackTypes.first
              : ExerciseType.articles,
        );
        final rawConfig =
            exercise.config?.toExerciseConfig(fallback) ?? fallback;
        final config = (pack != null && !pack.supportsExercise(rawConfig.type))
            ? rawConfig.copyWith(type: fallback.type)
            : rawConfig;
        router.go('/library');
        router.push('/exercise/$textId', extra: config);
      } else {
        router.go('/library');
        router.push('/reader/$textId');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _saveCollection() async {
    final collection = _collection;
    if (collection == null || _saving) return;

    setState(() => _saving = true);
    try {
      await _ensureOnboarded(collection.languageCode);
      final packs = ref.read(languagePacksProvider).valueOrNull;
      final pack = packs?[collection.languageCode];
      final collectionId = await ref
          .read(shareRepositoryProvider)
          .importCollection(collection, pack: pack);

      if (!mounted) return;
      final router = GoRouter.of(context);
      router.go('/library');
      router.push('/collection/$collectionId');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _collection != null
              ? l10n.sharePreviewCollectionTitle
              : l10n.sharePreviewExerciseTitle,
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/library');
            }
          },
        ),
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.sharePreviewLoading),
                ],
              ),
            )
          : (_errorMessage != null || _missingLink)
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage ?? l10n.shareImportMissingLink,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _loadPayload,
                          child: Text(l10n.discoverRetry),
                        ),
                      ],
                    ),
                  ),
                )
              : _exercise != null
                  ? _buildExercisePreview(context, l10n, _exercise!)
                  : _collection != null
                      ? _buildCollectionPreview(context, l10n, _collection!)
                      : const SizedBox.shrink(),
    );
  }

  Widget _buildExercisePreview(
    BuildContext context,
    AppLocalizations l10n,
    SharedExercisePayload exercise,
  ) {
    final theme = Theme.of(context);
    final wordCount = UnicodeTokenizer.countWords(exercise.body);
    final configSummary = formatExerciseSettingsSummary(
      l10n,
      defaultExerciseType: exercise.config?.exerciseType,
      defaultInputMode: exercise.config?.inputMode,
      defaultDensity: exercise.config?.density,
      defaultParagraphsPerPart: exercise.config?.paragraphsPerPart,
      defaultInstantFeedback: exercise.config?.instantFeedback,
      defaultCaseSensitive: exercise.config?.caseSensitive,
      emptyFallback: l10n.collectionSettingsSummaryDefault,
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          exercise.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text(exercise.languageCode.toUpperCase())),
            if (exercise.cefrLevel != null)
              Chip(label: Text(exercise.cefrLevel!.toUpperCase())),
            Chip(label: Text(l10n.libraryWordCount(wordCount))),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sharePreviewConfigTitle,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(configSummary, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              exercise.body,
              maxLines: 10,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
        if ((exercise.sourceUrl?.trim().isNotEmpty ?? false) ||
            (exercise.sourceName?.trim().isNotEmpty ?? false)) ...[
          const SizedBox(height: 16),
          SourceAttributionFooter(
            sourceName: exercise.sourceName ?? '',
            license: exercise.license ?? 'Private / Local',
            sourceUrl: exercise.sourceUrl,
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _saving ? null : () => _saveExercise(startPractice: true),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(l10n.shareSaveAndPractice),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _saving ? null : () => _saveExercise(startPractice: false),
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(l10n.shareSaveToLibrary),
        ),
      ],
    );
  }

  Widget _buildCollectionPreview(
    BuildContext context,
    AppLocalizations l10n,
    SharedCollectionPayload collection,
  ) {
    final theme = Theme.of(context);
    final configSummary = formatExerciseSettingsSummary(
      l10n,
      defaultExerciseType: collection.config?.exerciseType,
      defaultInputMode: collection.config?.inputMode,
      defaultDensity: collection.config?.density,
      defaultParagraphsPerPart: collection.config?.paragraphsPerPart,
      defaultInstantFeedback: collection.config?.instantFeedback,
      defaultCaseSensitive: collection.config?.caseSensitive,
      emptyFallback: l10n.collectionSettingsSummaryDefault,
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          collection.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (collection.description != null) ...[
          const SizedBox(height: 6),
          Text(collection.description!, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text(collection.languageCode.toUpperCase())),
            Chip(label: Text(l10n.shareItemCount(collection.items.length))),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sharePreviewConfigTitle,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(configSummary, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...collection.items.map(
          (item) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 14,
              child: Text('${item.chapterOrder + 1}'),
            ),
            title: Text(item.title),
            subtitle: item.hasBody
                ? Text(
                    l10n.libraryWordCount(
                      UnicodeTokenizer.countWords(item.body!),
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _saving ? null : _saveCollection,
          icon: const Icon(Icons.library_add_outlined),
          label: Text(l10n.shareSaveCollection),
        ),
      ],
    );
  }
}
