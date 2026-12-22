import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/source_attribution_footer.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../domain/models/exercise_model.dart';
import '../../../domain/models/mistake_review.dart';
import '../../../domain/nlp/text_chunker.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';
import '../../../l10n/app_localizations.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key, required this.sessionId});

  final int sessionId;

  static int _parsePartIndex(String snapshotJson) {
    try {
      final map = jsonDecode(snapshotJson) as Map<String, dynamic>;
      return (map['partIndex'] as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(appDatabaseProvider);
    final readingTheme = context.readingTheme;
    final paragraphsPerPart = ref.watch(
      appPreferencesProvider.select((s) => s.paragraphsPerPart),
    );
    final fontScale = ref.watch(
      appPreferencesProvider.select((s) => s.fontScale),
    );
    final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};

    return FutureBuilder<
        (TestSession?, List<AttemptItem>, TextEntry?, ChapterNavigationContext?)>(
      future: () async {
        final session = await db.getSessionById(sessionId);
        final items = await db.getAttemptItemsForSession(sessionId);
        final text =
            session != null ? await db.getTextById(session.textId) : null;
        final chapterNav = text?.collectionId != null
            ? await db.getChapterNavigationForText(text!.id)
            : null;
        return (session, items, text, chapterNav);
      }(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snapshot.data;
        final session = data?.$1;
        final items = data?.$2 ?? const [];
        final textEntry = data?.$3;
        final chapterNav = data?.$4;

        if (session == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.resultsTitle)),
            body: const Center(child: Text('Session not found')),
          );
        }

        final firstTryPct = session.totalItems > 0
            ? ((session.correctFirstTry / session.totalItems) * 100).round()
            : 0;
        final finalPct = session.totalItems > 0
            ? ((session.correctFinal / session.totalItems) * 100).round()
            : 0;
        final mistakes =
            items.where((i) => !i.isCorrect || i.attemptsCount > 1).toList();
        final payload =
            MistakeReviewResolver.tryParsePayload(session.snapshotJson);
        final abbreviations =
            packs[session.languageCode]?.abbreviations ?? const <String>[];

        final partIndex = _parsePartIndex(session.snapshotJson);
        final effectiveParagraphsPerPart = textEntry?.defaultParagraphsPerPart ??
            chapterNav?.collection.defaultParagraphsPerPart ??
            paragraphsPerPart;
        final parts = textEntry != null
            ? TextChunker.splitIntoParts(
                textEntry.body,
                paragraphsPerPart: effectiveParagraphsPerPart,
              )
            : const <String>[];
        final hasNextPart = textEntry != null && partIndex + 1 < parts.length;

        return Scaffold(
          appBar: AppBar(title: Text(l10n.resultsTitle)),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (textEntry != null)
                Text(
                  parts.length > 1
                      ? '${textEntry.title} · ${l10n.partIndicator(partIndex + 1, parts.length)}'
                      : textEntry.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '$firstTryPct%',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      Text(l10n.resultsFirstTry),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MiniMetric(
                            label: l10n.resultsFinalScore,
                            value: '$finalPct%',
                          ),
                          _MiniMetric(
                            label: l10n.resultsDuration,
                            value: '${session.durationSeconds}s',
                          ),
                          _MiniMetric(
                            label: l10n.resultsHintsUsed,
                            value: '${session.hintsUsed}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.resultsMistakesTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              if (mistakes.isEmpty)
                Card(
                  color: readingTheme.correctBg,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.celebration_outlined,
                          color: readingTheme.correctFg,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.resultsNoMistakes,
                            style: TextStyle(
                              color: readingTheme.correctFg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...mistakes.map(
                  (m) => _MistakeReviewCard(
                    attempt: m,
                    payload: payload,
                    abbreviations: abbreviations,
                    fontScale: fontScale,
                  ),
                ),
              const SizedBox(height: 24),
              if (hasNextPart) ...[
                FilledButton.icon(
                  onPressed: () {
                    context.pushReplacement(
                      '/exercise/${session.textId}',
                      extra: ExerciseConfig(
                        type: ExerciseType.fromName(session.exerciseType),
                        inputMode: ClozeInputMode.fromName(session.inputMode),
                        density: GapDensity.fromName(session.density),
                        instantFeedback: textEntry.defaultInstantFeedback ??
                            chapterNav?.collection.defaultInstantFeedback ??
                            true,
                        caseSensitive: textEntry.defaultCaseSensitive ??
                            chapterNav?.collection.defaultCaseSensitive ??
                            false,
                        partIndex: partIndex + 1,
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      l10n.resultsContinuePart(partIndex + 2, parts.length),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    context.pushReplacement(
                      '/exercise/${session.textId}?fresh=1',
                      extra: ExerciseConfig(
                        type: ExerciseType.fromName(session.exerciseType),
                        inputMode: ClozeInputMode.fromName(session.inputMode),
                        density: GapDensity.fromName(session.density),
                        partIndex: partIndex,
                      ),
                    );
                  },
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(l10n.resultsRetry),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.pushReplacement(
                    '/reader/${session.textId}?part=${partIndex + 1}',
                  ),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(l10n.resultsReadNextPart(partIndex + 2)),
                ),
              ] else ...[
                if (chapterNav != null && chapterNav.next != null) ...[
                  FilledButton.icon(
                    onPressed: () {
                      final next = chapterNav.next!;
                      if (next.isDownloaded) {
                        context.pushReplacement('/reader/${next.textEntry!.id}');
                      } else {
                        context.pushReplacement(
                          '/collection/${chapterNav.collection.id}',
                        );
                      }
                    },
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        l10n.collectionNextChapter(
                          chapterNav.next!.chapter.title,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      context.pushReplacement(
                        '/exercise/${session.textId}?fresh=1',
                        extra: ExerciseConfig(
                          type: ExerciseType.fromName(session.exerciseType),
                          inputMode: ClozeInputMode.fromName(session.inputMode),
                          density: GapDensity.fromName(session.density),
                          instantFeedback: textEntry?.defaultInstantFeedback ??
                              chapterNav.collection.defaultInstantFeedback ??
                              true,
                          caseSensitive: textEntry?.defaultCaseSensitive ??
                              chapterNav.collection.defaultCaseSensitive ??
                              false,
                          partIndex: partIndex,
                        ),
                      );
                    },
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(l10n.resultsRetry),
                  ),
                ] else
                  FilledButton.icon(
                    onPressed: () {
                      context.pushReplacement(
                        '/exercise/${session.textId}?fresh=1',
                        extra: ExerciseConfig(
                          type: ExerciseType.fromName(session.exerciseType),
                          inputMode: ClozeInputMode.fromName(session.inputMode),
                          density: GapDensity.fromName(session.density),
                          instantFeedback: textEntry?.defaultInstantFeedback ??
                              chapterNav?.collection.defaultInstantFeedback ??
                              true,
                          caseSensitive: textEntry?.defaultCaseSensitive ??
                              chapterNav?.collection.defaultCaseSensitive ??
                              false,
                          partIndex: partIndex,
                        ),
                      );
                    },
                    icon: const Icon(Icons.replay_rounded),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(l10n.resultsRetry),
                    ),
                  ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.pushReplacement('/reader/${session.textId}'),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(l10n.resultsTryAnother),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go('/library'),
                child: Text(l10n.resultsBackToLibrary),
              ),
              if (textEntry != null) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                SourceAttributionFooter(
                  sourceName: textEntry.sourceName,
                  license: textEntry.license,
                  sourceUrl: textEntry.sourceUrl,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MistakeReviewCard extends StatelessWidget {
  const _MistakeReviewCard({
    required this.attempt,
    required this.payload,
    required this.abbreviations,
    required this.fontScale,
  });

  final AttemptItem attempt;
  final ExercisePayload? payload;
  final List<String> abbreviations;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final hasDistinctWrong = MistakeReviewResolver.hasDistinctWrongAnswer(
      expectedAnswer: attempt.expectedAnswer,
      userAnswer: attempt.userAnswer,
      isCorrect: attempt.isCorrect,
    );
    final displayAnswer = attempt.userAnswer.trim().isEmpty
        ? l10n.resultsEmptyAnswer
        : attempt.userAnswer;

    ClozeMistakeSentence? clozeSentence;
    WordOrderMistakeReview? wordOrderReview;
    switch (payload) {
      case final ClozeExercise cloze:
        clozeSentence = MistakeReviewResolver.resolveClozeSentence(
          cloze,
          attempt.itemIndex,
          abbreviations: abbreviations,
        );
      case final WordOrderExercise wordOrder:
        wordOrderReview = MistakeReviewResolver.resolveWordOrderReview(
          wordOrder,
          attempt.itemIndex,
          attempt.userAnswer,
        );
      case ParagraphOrderExercise():
      case SentenceOrderExercise():
      case null:
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: readingTheme.wrongBg,
                  foregroundColor: readingTheme.wrongFg,
                  child: Text(
                    '${attempt.itemIndex + 1}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.resultsCorrectAnswer(attempt.expectedAnswer),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: readingTheme.correctFg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasDistinctWrong
                            ? l10n.resultsYourAnswer(displayAnswer)
                            : l10n.resultsAttemptsCount(attempt.attemptsCount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: hasDistinctWrong
                              ? readingTheme.wrongFg
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (clozeSentence != null || wordOrderReview != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: readingTheme.paperBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.55),
                  ),
                ),
                child: clozeSentence != null
                    ? _buildClozeSentence(context, clozeSentence)
                    : _buildWordOrderSentence(context, wordOrderReview!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildClozeSentence(
    BuildContext context,
    ClozeMistakeSentence sentence,
  ) {
    final readingTheme = context.readingTheme;
    final baseStyle = TextStyle(
      fontSize: 15.5 * fontScale,
      height: 1.65,
      color: readingTheme.paperText,
    );

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          if (sentence.beforeText.isNotEmpty) TextSpan(text: sentence.beforeText),
          if (sentence.visiblePrefix.isNotEmpty)
            TextSpan(text: sentence.visiblePrefix),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _InlineAnswerBadge(
              text: sentence.targetText,
              bg: readingTheme.correctBg,
              fg: readingTheme.correctFg,
              fontSize: 14.5 * fontScale,
              borderWidth: 1.5,
            ),
          ),
          if (sentence.afterText.isNotEmpty) TextSpan(text: sentence.afterText),
        ],
      ),
    );
  }

  Widget _buildWordOrderSentence(
    BuildContext context,
    WordOrderMistakeReview review,
  ) {
    final readingTheme = context.readingTheme;
    final baseStyle = TextStyle(
      fontSize: 15.5 * fontScale,
      height: 1.65,
      color: readingTheme.paperText,
    );
    final tokens = UnicodeTokenizer.tokenize(review.originalSentence);
    final spans = <InlineSpan>[];
    var wordIdx = 0;

    for (final token in tokens) {
      if (token.isWord) {
        if (review.mismatchedIndices.contains(wordIdx)) {
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: _InlineAnswerBadge(
                text: token.text,
                bg: readingTheme.correctBg,
                fg: readingTheme.correctFg,
                fontSize: 14.5 * fontScale,
                borderWidth: 1.0,
              ),
            ),
          );
        } else {
          spans.add(TextSpan(text: token.text));
        }
        wordIdx++;
      } else {
        spans.add(TextSpan(text: token.text));
      }
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}

class _InlineAnswerBadge extends StatelessWidget {
  const _InlineAnswerBadge({
    required this.text,
    required this.bg,
    required this.fg,
    required this.fontSize,
    this.borderWidth = 0,
  });

  final String text;
  final Color bg;
  final Color fg;
  final double fontSize;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: borderWidth > 0 ? Border.all(color: fg, width: borderWidth) : null,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
