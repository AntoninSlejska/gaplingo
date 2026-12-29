import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pronunciation_player.dart';
import '../data/wiktionary_service.dart';
import '../domain/wiktionary_entry.dart';
import 'edit_word_sheet.dart';

typedef DictionaryWordKey = ({String languageCode, String normalizedWord});

final savedDictionaryWordProvider =
    StreamProvider.autoDispose.family<DictionaryWord?, DictionaryWordKey>(
  (ref, key) {
    return ref.watch(appDatabaseProvider).watchDictionaryWord(
          languageCode: key.languageCode,
          normalizedWord: key.normalizedWord,
        );
  },
);

/// Opens a modal bottom sheet displaying Wiktionary definitions for [word].
Future<void> showWiktionaryDefinitionSheet(
  BuildContext context, {
  required String word,
  required String textLanguageCode,
  int? sourceTextId,
  String? contextSentence,
  Future<bool> Function(Uri uri)? onLaunchUrl,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => WiktionaryDefinitionSheet(
      word: word,
      textLanguageCode: textLanguageCode,
      sourceTextId: sourceTextId,
      contextSentence: contextSentence,
      onLaunchUrl: onLaunchUrl,
    ),
  );
}

class _LookupTarget {
  const _LookupTarget({
    required this.word,
    required this.textLanguageCode,
    this.fallbackLanguageCode,
  });

  final String word;
  final String textLanguageCode;
  final String? fallbackLanguageCode;
}

class WiktionaryDefinitionSheet extends ConsumerStatefulWidget {
  const WiktionaryDefinitionSheet({
    super.key,
    required this.word,
    required this.textLanguageCode,
    this.sourceTextId,
    this.contextSentence,
    this.onLaunchUrl,
  });

  final String word;
  final String textLanguageCode;
  final int? sourceTextId;
  final String? contextSentence;
  final Future<bool> Function(Uri uri)? onLaunchUrl;

  @override
  ConsumerState<WiktionaryDefinitionSheet> createState() =>
      _WiktionaryDefinitionSheetState();
}

class _WiktionaryDefinitionSheetState
    extends ConsumerState<WiktionaryDefinitionSheet> {
  late final List<_LookupTarget> _history = [
    _LookupTarget(
      word: widget.word,
      textLanguageCode: widget.textLanguageCode,
    ),
  ];
  final ScrollController _scrollController = ScrollController();

  bool _loading = true;
  Object? _error;
  WiktionaryEntry? _entry;
  List<String> _audioUrls = const [];
  bool _audioLoading = false;
  bool _audioPlaying = false;
  late final PronunciationPlayer _player;
  StreamSubscription<bool>? _playingSub;
  int _requestId = 0;

  _LookupTarget get _current => _history.last;

  @override
  void initState() {
    super.initState();
    _player = ref.read(pronunciationPlayerProvider);
    _playingSub = _player.playingStream.listen((playing) {
      if (mounted) {
        setState(() => _audioPlaying = playing);
      }
    });
    Future.microtask(_loadDefinition);
  }

  @override
  void dispose() {
    _playingSub?.cancel();
    unawaited(_player.stop());
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadDefinition() async {
    if (!mounted) return;
    final requestId = ++_requestId;
    final target = _current;

    unawaited(_player.stop());

    setState(() {
      _loading = true;
      _error = null;
      _entry = null;
      _audioUrls = const [];
      _audioLoading = false;
      _audioPlaying = false;
    });

    final uiLocaleCode = ref.read(appPreferencesProvider).uiLocaleCode;
    final service = ref.read(wiktionaryServiceProvider);

    try {
      var entry = await service.lookup(
        word: target.word,
        textLanguageCode: target.textLanguageCode,
        uiLocaleCode: uiLocaleCode,
      );
      if (entry == null &&
          target.fallbackLanguageCode != null &&
          target.fallbackLanguageCode != target.textLanguageCode) {
        entry = await service.lookup(
          word: target.word,
          textLanguageCode: target.fallbackLanguageCode!,
          uiLocaleCode: uiLocaleCode,
        );
      }

      if (!mounted || requestId != _requestId) return;
      setState(() {
        _entry = entry;
        _audioUrls = entry?.audioUrls ?? const [];
        _loading = false;
      });
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }

      if (entry != null &&
          entry.audioUrls.isEmpty &&
          (entry.wiktionaryEdition == 'en' ||
              entry.wiktionaryEdition == 'fr' ||
              entry.wiktionaryEdition == 'cs')) {
        unawaited(_loadEnAudio(entry, requestId));
      }
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadEnAudio(WiktionaryEntry entry, int requestId) async {
    final service = ref.read(wiktionaryServiceProvider);
    final urls = await service.lookupEnAudioUrls(
      headword: entry.headword,
      textLanguageCode: entry.languageCode,
    );
    if (!mounted || requestId != _requestId || urls.isEmpty) return;
    setState(() {
      _audioUrls = urls;
    });
    final db = ref.read(appDatabaseProvider);
    await db.updateDictionaryWordAudioUrls(
      languageCode: entry.languageCode,
      normalizedWord: WiktionaryService.normalizeWord(entry.headword),
      audioUrlsJson: WiktionaryEntry.encodeAudioUrls(urls),
    );
  }

  Future<void> _saveCurrentEntry(WiktionaryEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(appDatabaseProvider);
    final savedId = await db.saveDictionaryWordFromWiktionary(
      languageCode: entry.languageCode,
      headword: entry.headword,
      primaryDefinition: entry.primaryDefinitionText,
      partOfSpeech: entry.primaryPartOfSpeech,
      ipa: entry.primaryIpa,
      wiktionaryEdition: entry.wiktionaryEdition,
      sourceUrl: entry.sourceUrl,
      sectionsJson: WiktionaryEntry.encodeSections(entry.sections),
      audioUrlsJson: WiktionaryEntry.encodeAudioUrls(_audioUrls),
      sourceTextId: widget.sourceTextId,
      contextSentence: widget.contextSentence ?? entry.primaryExample,
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.dictionaryWordSavedSnackbar(entry.headword)),
          action: SnackBarAction(
            label: l10n.dictionaryEditNote,
            onPressed: () async {
              final word = await db.getDictionaryWordById(savedId);
              if (word != null && mounted) {
                await showEditWordSheet(
                  context,
                  languageCode: word.languageCode,
                  existingWord: word,
                );
              }
            },
          ),
        ),
      );
  }

  Future<void> _removeSavedWord(DictionaryWord savedWord) async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(appDatabaseProvider);
    await db.deleteDictionaryWord(savedWord.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.dictionaryWordRemovedSnackbar(savedWord.headword)),
          action: SnackBarAction(
            label: l10n.dictionaryUndo,
            onPressed: () => db.restoreDeletedDictionaryWord(savedWord),
          ),
        ),
      );
  }

  Future<void> _toggleAudioPlayback() async {
    if (_audioUrls.isEmpty || _audioLoading) return;
    if (_audioPlaying) {
      await _player.stop();
      return;
    }

    setState(() => _audioLoading = true);
    final ok = await _player.play(_audioUrls);
    if (!mounted) return;
    setState(() => _audioLoading = false);
    if (!ok) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.dictionaryAudioError)));
    }
  }

  void _navigateToWord(String word, String? linkLanguageCode) {
    final trimmed = word.trim();
    if (trimmed.isEmpty) return;
    final primaryLang = (linkLanguageCode != null && linkLanguageCode.isNotEmpty)
        ? linkLanguageCode
        : _current.textLanguageCode;
    if (trimmed.toLowerCase() == _current.word.toLowerCase() &&
        primaryLang == _current.textLanguageCode) {
      return;
    }

    final fallbackLang = primaryLang != _current.textLanguageCode
        ? _current.textLanguageCode
        : (primaryLang == 'en' ? 'de' : 'en');

    setState(() {
      _history.add(
        _LookupTarget(
          word: trimmed,
          textLanguageCode: primaryLang,
          fallbackLanguageCode: fallbackLang,
        ),
      );
    });
    _loadDefinition();
  }

  void _navigateBack() {
    if (_history.length <= 1) return;
    setState(() {
      _history.removeLast();
    });
    _loadDefinition();
  }

  Future<void> _openWiktionary(Uri uri) async {
    final launcher = widget.onLaunchUrl ??
        (u) => launchUrl(
              u,
              mode: LaunchMode.externalApplication,
              webOnlyWindowName: '_blank',
            );
    await launcher(uri);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(pronunciationPlayerProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final uiLocaleCode = ref.watch(
      appPreferencesProvider.select((s) => s.uiLocaleCode),
    );
    final target = _current;
    final displayWord = _entry?.headword ?? target.word;
    final displayLanguageCode = _entry?.languageCode ?? target.textLanguageCode;
    final normalizedKeyWord =
        WiktionaryService.normalizeWord(displayWord).toLowerCase();
    final savedWord = ref
        .watch(
          savedDictionaryWordProvider(
            (
              languageCode: displayLanguageCode.toLowerCase(),
              normalizedWord: normalizedKeyWord,
            ),
          ),
        )
        .valueOrNull;
    final externalUrl = _entry != null
        ? Uri.parse(_entry!.sourceUrl)
        : WiktionaryService.fallbackWebUrl(
            word: target.word,
            uiLocaleCode: uiLocaleCode,
          );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (_history.length > 1) ...[
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: l10n.dictionaryBack,
                    visualDensity: VisualDensity.compact,
                    onPressed: _navigateBack,
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          displayWord,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(displayLanguageCode.toUpperCase()),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      if (_audioUrls.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.dictionaryPlayPronunciation,
                          onPressed: _toggleAudioPlayback,
                          icon: _audioLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  _audioPlaying
                                      ? Icons.stop_rounded
                                      : Icons.volume_up_rounded,
                                  size: 20,
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(
                      l10n.dictionaryLoading,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: readingTheme.paperMuted,
                      ),
                    ),
                  ],
                ),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: 36,
                      color: readingTheme.paperMuted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.dictionaryError,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: _loadDefinition,
                      child: Text(l10n.dictionaryRetry),
                    ),
                  ],
                ),
              )
            else if (_entry == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 36,
                      color: readingTheme.paperMuted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.dictionaryNotFound(target.word),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: readingTheme.paperMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => showEditWordSheet(
                        context,
                        languageCode: target.textLanguageCode,
                        initialHeadword:
                            WiktionaryService.normalizeWord(target.word),
                        sourceTextId: widget.sourceTextId,
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.dictionaryAddManual),
                    ),
                  ],
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                ),
                child: SelectionArea(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var sIdx = 0;
                            sIdx < _entry!.sections.length;
                            sIdx++) ...[
                          if (sIdx > 0) const SizedBox(height: 16),
                          _SectionView(
                            section: _entry!.sections[sIdx],
                            onLinkTap: _navigateToWord,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  l10n.dictionaryAttribution,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: readingTheme.paperMuted,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_entry != null) ...[
                      if (savedWord != null) ...[
                        IconButton.outlined(
                          tooltip: l10n.dictionaryEditNote,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => showEditWordSheet(
                            context,
                            languageCode: savedWord.languageCode,
                            existingWord: savedWord,
                          ),
                          icon: const Icon(Icons.edit_note_rounded, size: 18),
                        ),
                        FilledButton.icon(
                          onPressed: () => _removeSavedWord(savedWord),
                          icon: const Icon(Icons.bookmark_added, size: 16),
                          label: Text(l10n.dictionarySavedWord),
                        ),
                      ] else
                        FilledButton.tonalIcon(
                          onPressed: () => _saveCurrentEntry(_entry!),
                          icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                          label: Text(l10n.dictionarySaveWord),
                        ),
                    ],
                    OutlinedButton.icon(
                      onPressed: () => _openWiktionary(externalUrl),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: Text(l10n.dictionaryOpenWiktionary),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView({
    required this.section,
    required this.onLinkTap,
  });

  final WiktionarySection section;
  final void Function(String word, String? languageCode) onLinkTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final bodyStyle = theme.textTheme.bodyMedium?.copyWith(height: 1.45) ??
        const TextStyle(height: 1.45);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                section.partOfSpeech,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (section.ipa != null && section.ipa!.isNotEmpty)
              Text(
                section.ipa!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: readingTheme.paperMuted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < section.definitions.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LinkedDefinitionText(
                  index: i + 1,
                  definition: section.definitions[i],
                  style: bodyStyle,
                  onLinkTap: onLinkTap,
                ),
                for (final example in section.definitions[i].examples)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 3),
                    child: Text(
                      '“$example”',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: readingTheme.paperMuted,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LinkedDefinitionText extends StatefulWidget {
  const _LinkedDefinitionText({
    required this.index,
    required this.definition,
    required this.style,
    required this.onLinkTap,
  });

  final int index;
  final WiktionaryDefinition definition;
  final TextStyle style;
  final void Function(String word, String? languageCode) onLinkTap;

  @override
  State<_LinkedDefinitionText> createState() => _LinkedDefinitionTextState();
}

class _LinkedDefinitionTextState extends State<_LinkedDefinitionText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _rebuildRecognizers();
  }

  @override
  void didUpdateWidget(covariant _LinkedDefinitionText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.definition != widget.definition) {
      _disposeRecognizers();
      _rebuildRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  void _rebuildRecognizers() {
    for (final seg in widget.definition.segments) {
      if (!seg.isLink) continue;
      final word = seg.linkWord!;
      final lang = seg.linkLanguageCode;
      final recognizer = TapGestureRecognizer()
        ..onTap = () => widget.onLinkTap(word, lang);
      _recognizers.add(recognizer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final segments = widget.definition.segments;
    if (segments.isEmpty) {
      return Text(
        '${widget.index}. ${widget.definition.text}',
        style: widget.style,
      );
    }

    final linkColor = Theme.of(context).colorScheme.primary;
    var recognizerIdx = 0;

    return Text.rich(
      TextSpan(
        style: widget.style,
        children: [
          TextSpan(text: '${widget.index}. '),
          for (final seg in segments)
            if (!seg.isLink)
              TextSpan(text: seg.text)
            else
              TextSpan(
                text: seg.text,
                recognizer: _recognizers[recognizerIdx++],
                mouseCursor: SystemMouseCursors.click,
                style: TextStyle(
                  color: linkColor,
                  decoration: TextDecoration.underline,
                  decorationColor: linkColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
        ],
      ),
    );
  }
}
