import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/supported_languages.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/engines/vocab_scheduler.dart';
import '../../../domain/models/language_pack.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pronunciation_player.dart';
import 'edit_word_sheet.dart';
import 'local_word_detail_sheet.dart';
import 'vocab_practice_setup_sheet.dart';

enum _DictionaryFilter { all, due, favorites, learning, mastered }

enum _DictionarySort { recent, dueFirst, alpha }

final dictionaryWordsProvider =
    StreamProvider.autoDispose<List<DictionaryWord>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  return db.watchDictionaryWords(languageCode: lang);
});

class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _DictionaryFilter _filter = _DictionaryFilter.all;
  _DictionarySort _sort = _DictionarySort.recent;

  late final PronunciationPlayer _player;
  StreamSubscription<bool>? _playingSub;
  int? _playingWordId;

  @override
  void initState() {
    super.initState();
    _player = ref.read(pronunciationPlayerProvider);
    _playingSub = _player.playingStream.listen((playing) {
      if (mounted && !playing && _playingWordId != null) {
        setState(() => _playingWordId = null);
      }
    });
  }

  @override
  void dispose() {
    _playingSub?.cancel();
    unawaited(_player.stop());
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleWordAudio(DictionaryWord word) async {
    final urls = word.decodedAudioUrls;
    if (urls.isEmpty) return;
    if (_playingWordId == word.id) {
      await _player.stop();
      if (mounted) setState(() => _playingWordId = null);
      return;
    }
    setState(() => _playingWordId = word.id);
    final ok = await _player.play(urls);
    if (!mounted) return;
    if (!ok) {
      setState(() => _playingWordId = null);
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.dictionaryAudioError)));
    }
  }

  List<DictionaryWord> _applyFilterAndSort(
    List<DictionaryWord> allWords,
    DateTime now,
  ) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = allWords.where((word) {
      if (q.isNotEmpty) {
        final inWord = word.headword.toLowerCase().contains(q);
        final inDef = word.primaryDefinition.toLowerCase().contains(q);
        final inNote = word.personalNote?.toLowerCase().contains(q) ?? false;
        final inCtx = word.contextSentence?.toLowerCase().contains(q) ?? false;
        if (!inWord && !inDef && !inNote && !inCtx) return false;
      }
      final state = word.toReviewState();
      return switch (_filter) {
        _DictionaryFilter.all => true,
        _DictionaryFilter.due => state.isDue(now),
        _DictionaryFilter.favorites => word.isFavorite,
        _DictionaryFilter.learning => state.mastery != VocabMastery.mastered,
        _DictionaryFilter.mastered => state.mastery == VocabMastery.mastered,
      };
    }).toList();

    filtered.sort((a, b) {
      switch (_sort) {
        case _DictionarySort.recent:
          final cmp = b.createdAt.compareTo(a.createdAt);
          return cmp != 0 ? cmp : b.id.compareTo(a.id);
        case _DictionarySort.dueFirst:
          final aDue = a.toReviewState().isDue(now);
          final bDue = b.toReviewState().isDue(now);
          if (aDue != bDue) return aDue ? -1 : 1;
          final aNext = a.nextReviewAt;
          final bNext = b.nextReviewAt;
          if (aNext != null && bNext != null) {
            final cmp = aNext.compareTo(bNext);
            if (cmp != 0) return cmp;
          } else if (aNext != null || bNext != null) {
            return aNext != null ? -1 : 1;
          }
          return b.createdAt.compareTo(a.createdAt);
        case _DictionarySort.alpha:
          return a.normalizedWord.compareTo(b.normalizedWord);
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(pronunciationPlayerProvider);
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(appPreferencesProvider);
    final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};
    final wordsAsync = ref.watch(dictionaryWordsProvider);

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: l10n.dictionarySearchHint,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              )
            : Text(l10n.dictionaryTitle),
        actions: [
          if (!_searching)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: PopupMenuButton<String>(
                tooltip: l10n.onboardingTargetLanguage,
                onSelected: (code) => ref
                    .read(appPreferencesProvider.notifier)
                    .setTargetLanguage(code),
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
          PopupMenuButton<_DictionarySort>(
            icon: const Icon(Icons.sort_rounded),
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _DictionarySort.recent,
                child: Text(l10n.dictionarySortRecent),
              ),
              PopupMenuItem(
                value: _DictionarySort.dueFirst,
                child: Text(l10n.dictionarySortDue),
              ),
              PopupMenuItem(
                value: _DictionarySort.alpha,
                child: Text(l10n.dictionarySortAlpha),
              ),
            ],
          ),
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showEditWordSheet(
          context,
          languageCode: prefs.targetLanguageCode,
        ),
        icon: const Icon(Icons.add),
        label: Text(l10n.dictionaryAddWord),
      ),
      body: wordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('$err')),
        data: (allWords) {
          final now = DateTime.now();
          var dueCount = 0;
          var masteredCount = 0;
          for (final w in allWords) {
            final state = w.toReviewState();
            if (state.isDue(now)) dueCount++;
            if (state.mastery == VocabMastery.mastered) masteredCount++;
          }
          final visibleWords = _applyFilterAndSort(allWords, now);

          return Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  children: [
                    for (final (filter, label) in [
                      (_DictionaryFilter.all, l10n.dictionaryFilterAll),
                      (_DictionaryFilter.due, l10n.dictionaryFilterDue),
                      (
                        _DictionaryFilter.favorites,
                        l10n.dictionaryFilterFavorites,
                      ),
                      (
                        _DictionaryFilter.learning,
                        l10n.dictionaryFilterLearning,
                      ),
                      (
                        _DictionaryFilter.mastered,
                        l10n.dictionaryFilterMastered,
                      ),
                    ]) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: allWords.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.book_outlined,
                                size: 56,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.dictionaryEmptyTitle,
                                style: Theme.of(context).textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.dictionaryEmptyBody,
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
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                        children: [
                          _PracticeSummaryCard(
                            savedCount: allWords.length,
                            dueCount: dueCount,
                            masteredCount: masteredCount,
                            onPractice: () => showVocabPracticeSetupSheet(
                              context,
                              languageCode: prefs.targetLanguageCode,
                              words: allWords,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (visibleWords.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Column(
                                children: [
                                  Text(
                                    l10n.dictionaryFilterEmptyTitle,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.dictionaryFilterEmptyBody,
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
                            )
                          else
                            for (final word in visibleWords)
                              _DictionaryWordCard(
                                word: word,
                                isPlaying: _playingWordId == word.id,
                                onTap: () => showLocalWordDetailSheet(
                                  context,
                                  wordId: word.id,
                                ),
                                onToggleFavorite: () => ref
                                    .read(appDatabaseProvider)
                                    .toggleDictionaryWordFavorite(word.id),
                                onToggleAudio: () => _toggleWordAudio(word),
                              ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PracticeSummaryCard extends StatelessWidget {
  const _PracticeSummaryCard({
    required this.savedCount,
    required this.dueCount,
    required this.masteredCount,
    required this.onPractice,
  });

  final int savedCount;
  final int dueCount;
  final int masteredCount;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    value: '$savedCount',
                    label: l10n.dictionaryStatsSaved,
                  ),
                ),
                Expanded(
                  child: _MiniStat(
                    value: '$dueCount',
                    label: l10n.dictionaryStatsDue,
                    highlight: dueCount > 0,
                  ),
                ),
                Expanded(
                  child: _MiniStat(
                    value: '$masteredCount',
                    label: l10n.dictionaryStatsMastered,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onPractice,
              icon: const Icon(Icons.school_outlined),
              label: Text(l10n.vocabPracticeButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: highlight ? theme.colorScheme.primary : null,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DictionaryWordCard extends StatelessWidget {
  const _DictionaryWordCard({
    required this.word,
    required this.isPlaying,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onToggleAudio,
  });

  final DictionaryWord word;
  final bool isPlaying;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onToggleAudio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final state = word.toReviewState();
    final isDue = state.isDue(DateTime.now());
    final hasAudio = word.decodedAudioUrls.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          word.headword,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (word.partOfSpeech != null &&
                            word.partOfSpeech!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              word.partOfSpeech!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                        if (word.ipa != null && word.ipa!.isNotEmpty)
                          Text(
                            word.ipa!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: readingTheme.paperMuted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      word.primaryDefinition,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (word.personalNote != null &&
                        word.personalNote!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        word.personalNote!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          vocabMasteryLabel(l10n, state.mastery),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: state.mastery == VocabMastery.mastered
                                ? readingTheme.correctFg
                                : readingTheme.paperMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isDue)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              l10n.dictionaryDueBadge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      word.isFavorite ? Icons.star : Icons.star_border,
                      color: word.isFavorite ? Colors.amber.shade700 : null,
                      size: 20,
                    ),
                    onPressed: onToggleFavorite,
                  ),
                  if (hasAudio)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.dictionaryPlayPronunciation,
                      icon: Icon(
                        isPlaying
                            ? Icons.stop_rounded
                            : Icons.volume_up_rounded,
                        size: 20,
                      ),
                      onPressed: onToggleAudio,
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
