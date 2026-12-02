import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../l10n/app_localizations.dart';

final _progressStatsProvider = StreamProvider<ProgressStats>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  return db.watchProgressStats(lang);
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final statsAsync = ref.watch(_progressStatsProvider);
    final recentAsync = ref.watch(_recentSessionsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.progressTitle)),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('$err')),
        data: (stats) {
          if (stats.completedCount == 0) {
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
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.75,
                children: [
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
                  label: _exerciseLabel(l10n, ExerciseType.fromName(b.key)),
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
                          '${_exerciseLabel(l10n, ExerciseType.fromName(s.exerciseType))} · ${s.cefrLevel.toUpperCase()}',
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
          );
        },
      ),
    );
  }

  String _exerciseLabel(AppLocalizations l10n, ExerciseType type) {
    return switch (type) {
      ExerciseType.articles => l10n.pickerExerciseArticles,
      ExerciseType.prepositions => l10n.pickerExercisePrepositions,
      ExerciseType.missingWords => l10n.pickerExerciseMissingWords,
      ExerciseType.paragraphOrder => l10n.pickerExerciseParagraphOrder,
      ExerciseType.wordOrder => l10n.pickerExerciseWordOrder,
    };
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
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: scheme.primary, size: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
