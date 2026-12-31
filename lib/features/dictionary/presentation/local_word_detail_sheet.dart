import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/overlay_toast.dart';
import '../../../core/widgets/source_attribution_footer.dart';
import '../../../domain/engines/vocab_practice_engine.dart';
import '../../../domain/engines/vocab_scheduler.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pronunciation_player.dart';
import '../domain/wiktionary_entry.dart';
import 'edit_word_sheet.dart';

extension DictionaryWordVocabExt on DictionaryWord {
  VocabReviewState toReviewState() {
    return VocabReviewState(
      repetitions: repetitions,
      intervalDays: intervalDays,
      easeFactor: easeFactor,
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      nextReviewAt: nextReviewAt,
      lastReviewedAt: lastReviewedAt,
    );
  }

  List<String> get decodedAudioUrls => WiktionaryEntry.decodeAudioUrls(audioUrlsJson);

  List<WiktionarySection> get decodedSections =>
      WiktionaryEntry.decodeSections(sectionsJson);

  VocabPracticeCard toPracticeCard() {
    return VocabPracticeCard(
      wordId: id,
      headword: headword,
      normalizedWord: normalizedWord,
      languageCode: languageCode,
      partOfSpeech: partOfSpeech,
      ipa: ipa,
      primaryDefinition: primaryDefinition,
      personalNote: personalNote,
      exampleSentence: contextSentence,
      audioUrls: decodedAudioUrls,
      isFavorite: isFavorite,
      reviewState: toReviewState(),
      createdAt: createdAt,
    );
  }
}

String vocabMasteryLabel(AppLocalizations l10n, VocabMastery mastery) {
  return switch (mastery) {
    VocabMastery.newWord => l10n.dictionaryMasteryNew,
    VocabMastery.learning => l10n.dictionaryMasteryLearning,
    VocabMastery.reviewing => l10n.dictionaryMasteryReviewing,
    VocabMastery.mastered => l10n.dictionaryMasteryMastered,
  };
}

String vocabNextReviewLabel(
  AppLocalizations l10n,
  VocabReviewState state, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  if (state.isDue(current)) {
    return l10n.dictionaryNextReviewDueNow;
  }
  final diffHours = state.nextReviewAt!.difference(current).inHours;
  final days = (diffHours / 24).ceil().clamp(1, 36500);
  return l10n.dictionaryNextReviewInDays(days);
}

final dictionaryWordByIdProvider =
    StreamProvider.autoDispose.family<DictionaryWord?, int>((ref, id) {
  return ref.watch(appDatabaseProvider).watchDictionaryWordById(id);
});

Future<void> showLocalWordDetailSheet(
  BuildContext context, {
  required int wordId,
  Future<bool> Function(Uri uri)? onLaunchUrl,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => LocalWordDetailSheet(
      wordId: wordId,
      onLaunchUrl: onLaunchUrl,
    ),
  );
}

class LocalWordDetailSheet extends ConsumerStatefulWidget {
  const LocalWordDetailSheet({
    super.key,
    required this.wordId,
    this.onLaunchUrl,
  });

  final int wordId;
  final Future<bool> Function(Uri uri)? onLaunchUrl;

  @override
  ConsumerState<LocalWordDetailSheet> createState() =>
      _LocalWordDetailSheetState();
}

class _LocalWordDetailSheetState extends ConsumerState<LocalWordDetailSheet> {
  late final PronunciationPlayer _player;
  StreamSubscription<bool>? _playingSub;
  bool _audioPlaying = false;
  bool _audioLoading = false;

  @override
  void initState() {
    super.initState();
    _player = ref.read(pronunciationPlayerProvider);
    _playingSub = _player.playingStream.listen((playing) {
      if (mounted) {
        setState(() => _audioPlaying = playing);
      }
    });
  }

  @override
  void dispose() {
    _playingSub?.cancel();
    unawaited(_player.stop());
    super.dispose();
  }

  Future<void> _toggleAudio(List<String> audioUrls) async {
    if (audioUrls.isEmpty || _audioLoading) return;
    if (_audioPlaying) {
      await _player.stop();
      return;
    }
    setState(() => _audioLoading = true);
    final ok = await _player.play(audioUrls);
    if (!mounted) return;
    setState(() => _audioLoading = false);
    if (!ok) {
      final l10n = AppLocalizations.of(context);
      showOverlayToast(context, message: l10n.dictionaryAudioError);
    }
  }

  Future<void> _openSource(Uri uri) async {
    final launcher = widget.onLaunchUrl ??
        (u) => launchUrl(
              u,
              mode: LaunchMode.externalApplication,
              webOnlyWindowName: '_blank',
            );
    await launcher(uri);
  }

  Future<void> _confirmDelete(DictionaryWord word) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(l10n.dictionaryDeleteTitle),
        content: Text(l10n.dictionaryDeleteBody(word.headword)),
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
      await ref.read(appDatabaseProvider).deleteDictionaryWord(word.id);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(pronunciationPlayerProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final wordAsync = ref.watch(dictionaryWordByIdProvider(widget.wordId));

    return SafeArea(
      child: wordAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (err, _) => Padding(
          padding: const EdgeInsets.all(24),
          child: Text('$err'),
        ),
        data: (word) {
          if (word == null) {
            return const SizedBox.shrink();
          }

          final sections = word.decodedSections;
          final audioUrls = word.decodedAudioUrls;
          final reviewState = word.toReviewState();
          final mastery = reviewState.mastery;
          final accuracy = reviewState.accuracyPercent;
          final sourceUri =
              SourceAttributionFooter.parseExternalHttpUri(word.sourceUrl);
          final sectionExamples = <String>{
            for (final section in sections)
              for (final def in section.definitions)
                for (final ex in def.examples) ex.trim(),
          };
          final trimmedContext = word.contextSentence?.trim();
          final showContextSentence = trimmedContext != null &&
              trimmedContext.isNotEmpty &&
              !sectionExamples.contains(trimmedContext);

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              word.headword,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(word.languageCode.toUpperCase()),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          if (audioUrls.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            IconButton.filledTonal(
                              visualDensity: VisualDensity.compact,
                              tooltip: l10n.dictionaryPlayPronunciation,
                              onPressed: () => _toggleAudio(audioUrls),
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
                      tooltip: l10n.libraryFavoritesOnly,
                      icon: Icon(
                        word.isFavorite ? Icons.star : Icons.star_border,
                        color: word.isFavorite ? Colors.amber.shade700 : null,
                      ),
                      onPressed: () => ref
                          .read(appDatabaseProvider)
                          .toggleDictionaryWordFavorite(word.id),
                    ),
                    IconButton(
                      tooltip: l10n.dictionaryEditWord,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => showEditWordSheet(
                        context,
                        languageCode: word.languageCode,
                        existingWord: word,
                        showOverlayFeedback: true,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmDelete(word),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: mastery == VocabMastery.mastered
                            ? readingTheme.correctBg
                            : theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        vocabMasteryLabel(l10n, mastery),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: mastery == VocabMastery.mastered
                              ? readingTheme.correctFg
                              : theme.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      vocabNextReviewLabel(l10n, reviewState),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: reviewState.isDue(DateTime.now())
                            ? theme.colorScheme.primary
                            : readingTheme.paperMuted,
                        fontWeight: reviewState.isDue(DateTime.now())
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    Text(
                      l10n.dictionaryReviewsCount(reviewState.totalReviews),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: readingTheme.paperMuted,
                      ),
                    ),
                    if (accuracy != null)
                      Text(
                        l10n.dictionaryAccuracyValue(
                          accuracy,
                          reviewState.correctCount,
                          reviewState.totalReviews,
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: readingTheme.paperMuted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                  ),
                  child: SelectionArea(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (word.personalNote != null &&
                              word.personalNote!.trim().isNotEmpty) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer
                                    .withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.dictionaryPersonalNoteLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    word.personalNote!,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          if (sections.isNotEmpty)
                            for (var sIdx = 0; sIdx < sections.length; sIdx++) ...[
                              if (sIdx > 0) const SizedBox(height: 16),
                              _OfflineSectionView(section: sections[sIdx]),
                            ]
                          else ...[
                            if ((word.partOfSpeech != null &&
                                    word.partOfSpeech!.isNotEmpty) ||
                                (word.ipa != null && word.ipa!.isNotEmpty)) ...[
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (word.partOfSpeech != null &&
                                      word.partOfSpeech!.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            theme.colorScheme.secondaryContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        word.partOfSpeech!,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme.onSecondaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  if (word.ipa != null && word.ipa!.isNotEmpty)
                                    Text(
                                      word.ipa!,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: readingTheme.paperMuted,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              word.primaryDefinition,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.45,
                              ),
                            ),
                          ],
                          if (showContextSentence) ...[
                            const SizedBox(height: 14),
                            Text(
                              l10n.dictionaryExampleLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: readingTheme.paperMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '“$trimmedContext”',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: readingTheme.paperMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                if (sourceUri != null) ...[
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
                      OutlinedButton.icon(
                        onPressed: () => _openSource(sourceUri),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(l10n.dictionaryOpenWiktionary),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OfflineSectionView extends StatelessWidget {
  const _OfflineSectionView({required this.section});

  final WiktionarySection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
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
        for (var i = 0; i < section.definitions.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${i + 1}. ${section.definitions[i].text}',
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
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
    );
  }
}
