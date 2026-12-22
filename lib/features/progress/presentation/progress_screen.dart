import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../domain/models/exercise_progress.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/presentation/exercise_settings_sheet.dart';

final _progressStatsProvider = StreamProvider<ProgressStats>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  return db.watchProgressStats(lang);
});

final _inProgressSessionsProvider = StreamProvider<List<SessionWithText>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  return db.watchInProgressSessions(languageCode: lang);
});

final _recentSessionsProvider = StreamProvider<List<SessionWithText>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  return db.watchRecentSessions(languageCode: lang);
});

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  Future<void> _confirmDiscardSession(
    BuildContext context,
    WidgetRef ref,
    TestSession session,
  ) async {
    final l10n = AppLocalizations.of(context);
    final db = ref.read(appDatabaseProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(l10n.progressDiscardSessionTitle),
        content: Text(l10n.progressDiscardSessionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.progressDiscardConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await db.deleteSession(session.id);
    }
  }

  void _continueSession(BuildContext context, TestSession session) {
    context.push(
      '/exercise/${session.textId}?sessionId=${session.id}',
      extra: ExerciseSessionSnapshot.resolveConfig(
        exerciseType: session.exerciseType,
        inputMode: session.inputMode,
        density: session.density,
        snapshotJson: session.snapshotJson,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final statsAsync = ref.watch(_progressStatsProvider);
    final inProgressAsync = ref.watch(_inProgressSessionsProvider);
    final recentAsync = ref.watch(_recentSessionsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.progressTitle)),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('$err')),
        data: (stats) {
          final inProgress =
              inProgressAsync.valueOrNull ?? const <SessionWithText>[];
          if (stats.completedCount == 0 && inProgress.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.insights_outlined,
                      size: 56,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.progressEmpty,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (inProgress.isNotEmpty) ...[
                Text(
                  l10n.progressInProgress,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ...inProgress.map((item) {
                  final s = item.session;
                  final snap = ExerciseSessionSnapshot.parse(s.snapshotJson);
                  final done = snap.doneCount;
                  final total = s.totalItems;
                  final progressValue =
                      total > 0 ? (done / total).clamp(0.0, 1.0) : 0.0;
                  final partSuffix = snap.partCount > 1
                      ? ' · ${l10n.partIndicator(snap.partIndex + 1, snap.partCount)}'
                      : '';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _continueSession(context, s),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.textTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${exerciseTypeLabel(l10n, ExerciseType.fromName(s.exerciseType))} · ${s.cefrLevel.toUpperCase()}$partSuffix · ${l10n.exerciseProgress(done, total)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.progressDiscardSession,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () =>
                                      _confirmDiscardSession(context, ref, s),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progressValue,
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.tonalIcon(
                                onPressed: () => _continueSession(context, s),
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 18,
                                ),
                                label: Text(l10n.progressContinueSession),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (stats.completedCount > 0) const SizedBox(height: 14),
              ],
              if (stats.completedCount > 0) ...[
                _KpiStatsGrid(
                  cards: [
                    _StatKpiCard(
                      label: l10n.progressTestsCompleted,
                      value: '${stats.completedCount}',
                      icon: Icons.check_circle_outline,
                    ),
                    _StatKpiCard(
                      label: l10n.progressAvgAccuracy,
                      value: '${stats.avgAccuracyPercent.round()}%',
                      icon: Icons.track_changes_outlined,
                    ),
                    _StatKpiCard(
                      label: l10n.progressStreakDays,
                      value: '${stats.streakDays}',
                      icon: Icons.local_fire_department_outlined,
                    ),
                    _StatKpiCard(
                      label: l10n.progressTextsPracticed,
                      value: '${stats.textsPracticedCount}',
                      icon: Icons.menu_book_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.progressByExercise,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ...stats.byExerciseType.map(
                  (b) => _AccuracyBarRow(
                    label: exerciseTypeLabel(l10n, ExerciseType.fromName(b.key)),
                    percent: b.avgAccuracyPercent,
                    count: b.sessionsCount,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.progressByLevel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ...stats.byCefrLevel.map(
                  (b) => _AccuracyBarRow(
                    label: b.key.toUpperCase(),
                    percent: b.avgAccuracyPercent,
                    count: b.sessionsCount,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.progressRecentSessions,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                recentAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (sessions) => Column(
                    children: sessions.map((item) {
                      final s = item.session;
                      final pct = s.totalItems > 0
                          ? ((s.correctFirstTry / s.totalItems) * 100).round()
                          : 0;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            item.textTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${exerciseTypeLabel(l10n, ExerciseType.fromName(s.exerciseType))} · ${s.cefrLevel.toUpperCase()}',
                          ),
                          trailing: Text(
                            '$pct%',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          onTap: () => context.push('/results/${s.id}'),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _KpiStatsGrid extends StatelessWidget {
  const _KpiStatsGrid({required this.cards});

  static const double _wideMinWidth = 560;
  static const double _spacing = 10;

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final wideThreshold = MediaQuery.textScalerOf(context).scale(_wideMinWidth);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= wideThreshold ? 4 : 2;
        final rows = <Widget>[];
        for (var start = 0; start < cards.length; start += columns) {
          final end = (start + columns).clamp(0, cards.length);
          final rowCards = cards.sublist(start, end);
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < columns; i++) ...[
                    if (i > 0) const SizedBox(width: _spacing),
                    Expanded(
                      child: i < rowCards.length
                          ? rowCards[i]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        if (rows.length == 1) {
          return rows.first;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: _spacing),
              rows[i],
            ],
          ],
        );
      },
    );
  }
}

class _StatKpiCard extends StatelessWidget {
  const _StatKpiCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary, size: 20),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AccuracyBarRow extends StatelessWidget {
  const _AccuracyBarRow({
    required this.label,
    required this.percent,
    required this.count,
  });

  final String label;
  final double percent;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text('${percent.round()}% ($count)'),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (percent / 100.0).clamp(0.0, 1.0),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
