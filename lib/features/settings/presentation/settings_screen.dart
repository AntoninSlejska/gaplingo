import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/supported_languages.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../domain/models/language_pack.dart';
import '../../../l10n/app_localizations.dart';
import '../../backup/data/backup_file_transfer.dart';
import '../../backup/data/backup_models.dart';
import '../../backup/data/backup_service.dart';
import '../../library/presentation/exercise_settings_sheet.dart';
import '../data/app_release_service.dart';
import '../data/web_update_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.onLaunchUrl, this.onOpenTutorial});

  static final Uri repositoryUri =
      Uri.parse('https://github.com/AntoninSlejska/gaplingo');
  static final Uri issuesUri =
      Uri.parse('https://github.com/AntoninSlejska/gaplingo/issues');
  static final Uri releasesUri = AppReleaseService.releasesPageUri;
  static final Uri privacyPolicyUri =
      Uri.parse('https://www.slejska.eu/gaplingo/privacy.html');

  /// Optional override for external URL launches, primarily for testing.
  final Future<bool> Function(Uri uri)? onLaunchUrl;

  /// Optional override for opening the interactive tutorial, primarily for testing.
  final VoidCallback? onOpenTutorial;

  Future<void> _openExternal(Uri uri) async {
    final launcher = onLaunchUrl ??
        (u) => launchUrl(
              u,
              mode: LaunchMode.externalApplication,
              webOnlyWindowName: '_blank',
            );
    await launcher(uri);
  }

  Future<void> _checkForWebUpdate(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(webUpdateControllerProvider.notifier)
        .checkForUpdate(force: true);
    if (!context.mounted || result == WebUpdateCheckResult.updateAvailable) {
      return;
    }
    final message = result == WebUpdateCheckResult.upToDate
        ? l10n.settingsWebAppUpToDate
        : l10n.settingsWebAppUpdateCheckFailed;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final service = ref.read(backupServiceProvider);
    final transfer = ref.read(backupFileTransferProvider);

    final exported = await service.exportBackupJson();
    final now = DateTime.now();
    final dateStr =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final savedPath = await transfer.saveJsonFile(
      fileName: 'gaplingo-backup-$dateStr.json',
      content: exported.json,
    );

    if (!context.mounted) return;
    final message = savedPath != null
        ? l10n.backupExportedToPath(savedPath)
        : (exported.wordsCount > 0
            ? l10n.backupExportSuccessWithWords(
                exported.textsCount,
                exported.sessionsCount,
                exported.wordsCount,
              )
            : l10n.backupExportSuccess(
                exported.textsCount,
                exported.sessionsCount,
              ));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final transfer = ref.read(backupFileTransferProvider);
    final service = ref.read(backupServiceProvider);

    final rawJson = await transfer.pickAndReadJsonFile();
    if (!context.mounted || rawJson == null) return;

    BackupPreview preview;
    try {
      preview = service.parseAndValidate(rawJson);
    } on FormatException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.backupImportInvalid)));
      return;
    }

    final exportedDate = preview.exportedAt?.toLocal();
    final dateLabel = exportedDate != null
        ? '${exportedDate.year.toString().padLeft(4, '0')}-${exportedDate.month.toString().padLeft(2, '0')}-${exportedDate.day.toString().padLeft(2, '0')}'
        : '—';

    final mode = await showDialog<BackupImportMode>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(l10n.backupImportTitle),
        content: Text(
          preview.wordsCount > 0
              ? l10n.backupImportSummaryWithWords(
                  dateLabel,
                  preview.textsCount,
                  preview.sessionsCount,
                  preview.wordsCount,
                )
              : l10n.backupImportSummary(
                  dateLabel,
                  preview.textsCount,
                  preview.sessionsCount,
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, BackupImportMode.replace),
            child: Text(l10n.backupImportReplace),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, BackupImportMode.merge),
            child: Text(l10n.backupImportMerge),
          ),
        ],
      ),
    );

    if (mode == null || !context.mounted) return;
    final result = await service.restoreBackup(preview: preview, mode: mode);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.wordsImported > 0
                ? l10n.backupImportSuccessWithWords(
                    result.textsImported,
                    result.sessionsImported,
                    result.wordsImported,
                  )
                : l10n.backupImportSuccess(
                    result.textsImported,
                    result.sessionsImported,
                  ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(appPreferencesProvider);
    final notifier = ref.read(appPreferencesProvider.notifier);
    final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};
    final currentVersion = ref.watch(currentAppVersionProvider);
    final isPlayStoreBuild = ref.watch(isPlayStoreBuildProvider);
    final latestReleaseAsync =
        isPlayStoreBuild ? null : ref.watch(latestReleaseProvider);
    final webUpdate = ref.watch(webUpdateControllerProvider);
    final webUpdateSubtitle = webUpdate.isApplying
        ? l10n.settingsWebAppUpdating
        : webUpdate.updateAvailable
            ? l10n.settingsWebAppUpdateReady
            : webUpdate.isChecking
                ? l10n.settingsWebAppUpdateChecking
                : l10n.settingsWebAppUpdateCheckSubtitle;
    final latestRelease = latestReleaseAsync?.valueOrNull;
    final releaseComparison = latestRelease != null
        ? AppReleaseService.compareVersions(currentVersion, latestRelease.tagName)
        : null;
    final String latestReleaseSubtitle;
    if (latestReleaseAsync == null) {
      latestReleaseSubtitle = '';
    } else if (latestReleaseAsync.isLoading) {
      latestReleaseSubtitle = l10n.settingsLatestReleaseChecking;
    } else if (latestRelease != null) {
      latestReleaseSubtitle = switch (releaseComparison!) {
        ReleaseComparison.upToDate =>
          l10n.settingsLatestReleaseUpToDate(latestRelease.tagName),
        ReleaseComparison.updateAvailable =>
          l10n.settingsLatestReleaseUpdateAvailable(latestRelease.tagName),
        ReleaseComparison.devBuild => latestRelease.tagName,
      };
    } else {
      latestReleaseSubtitle = l10n.settingsLatestReleaseUnavailable;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(l10n.settingsUiLanguage),
                  trailing: DropdownButton<String>(
                    value: SupportedLanguages.uiLocaleCodes
                            .contains(prefs.uiLocaleCode)
                        ? prefs.uiLocaleCode
                        : SupportedLanguages.uiLocales.first.code,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final lang in SupportedLanguages.uiLocales)
                        DropdownMenuItem(
                          value: lang.code,
                          child: Text(lang.nativeName),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) notifier.setUiLocale(v);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(l10n.settingsTargetLanguage),
                  trailing: Builder(
                    builder: (_) {
                      final loadedPacks =
                          ref.watch(languagePacksProvider).valueOrNull ??
                              const {};
                      final options = loadedPacks.values.isNotEmpty
                          ? loadedPacks.values
                              .map((p) => (code: p.code, label: p.nativeName))
                              .toList()
                          : SupportedLanguages.targetLanguages
                              .map((l) => (code: l.code, label: l.nativeName))
                              .toList();
                      final validValue = options
                              .any((o) => o.code == prefs.targetLanguageCode)
                          ? prefs.targetLanguageCode
                          : options.first.code;
                      return DropdownButton<String>(
                        value: validValue,
                        underline: const SizedBox.shrink(),
                        items: [
                          for (final opt in options)
                            DropdownMenuItem(
                              value: opt.code,
                              child: Text(opt.label),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) notifier.setTargetLanguage(v);
                        },
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: Text(l10n.settingsCefrLevel),
                  trailing: DropdownButton<String>(
                    value: CefrLevel.fromCode(prefs.preferredCefrLevel).name,
                    underline: const SizedBox.shrink(),
                    items: CefrLevel.values
                        .map(
                          (lvl) => DropdownMenuItem(
                            value: lvl.name,
                            child: Text(lvl.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) notifier.setPreferredCefrLevel(v);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l10n.settingsReadingTheme),
                  trailing: DropdownButton<ReadingThemeMode>(
                    value: prefs.readingThemeMode,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: ReadingThemeMode.system,
                        child: Text(l10n.readerThemeSystem),
                      ),
                      DropdownMenuItem(
                        value: ReadingThemeMode.light,
                        child: Text(l10n.readerThemeLight),
                      ),
                      DropdownMenuItem(
                        value: ReadingThemeMode.sepia,
                        child: Text(l10n.readerThemeSepia),
                      ),
                      DropdownMenuItem(
                        value: ReadingThemeMode.dark,
                        child: Text(l10n.readerThemeDark),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) notifier.setReadingThemeMode(v);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.view_agenda_outlined),
                  title: Text(l10n.settingsParagraphsPerPart),
                  trailing: DropdownButton<int>(
                    value: const [1, 2, 3, 4, 5, 6, 8, 10, 0]
                            .contains(prefs.paragraphsPerPart)
                        ? prefs.paragraphsPerPart
                        : 3,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final n in const [1, 2, 3, 4, 5, 6, 8, 10])
                        DropdownMenuItem(value: n, child: Text('$n')),
                      DropdownMenuItem(
                        value: 0,
                        child: Text(l10n.settingsParagraphsAll),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) notifier.setParagraphsPerPart(v);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _FontSizeCard(
            fontScale: prefs.fontScale,
            onChanged: notifier.setFontScale,
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    l10n.settingsExerciseSection,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.settingsExerciseMode,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ExerciseMode>(
                          segments: [
                            ButtonSegment(
                              value: ExerciseMode.simple,
                              label: Text(l10n.exerciseModeSimple),
                            ),
                            ButtonSegment(
                              value: ExerciseMode.advanced,
                              label: Text(l10n.exerciseModeAdvanced),
                            ),
                          ],
                          selected: {prefs.exerciseMode},
                          onSelectionChanged: (values) {
                            notifier.setExerciseMode(values.first);
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        prefs.exerciseMode == ExerciseMode.simple
                            ? l10n.exerciseModeSimpleDesc
                            : l10n.exerciseModeAdvancedDesc,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                if (prefs.exerciseMode == ExerciseMode.advanced) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsAvailableExercises,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.settingsAvailableExercisesHint,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  for (final type in ExerciseType.values)
                    Builder(
                      builder: (context) {
                        final isEnabled =
                            prefs.advancedEnabledExercises.contains(type);
                        final canDisable =
                            prefs.advancedEnabledExercises.length > 1;
                        return SwitchListTile.adaptive(
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          title: Text(exerciseTypeLabel(l10n, type)),
                          value: isEnabled,
                          onChanged: (isEnabled && !canDisable)
                              ? null
                              : (v) =>
                                  notifier.setAdvancedExerciseEnabled(type, v),
                        );
                      },
                    ),
                  const SizedBox(height: 4),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    l10n.settingsBackupSection,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: Text(l10n.settingsExportBackup),
                  subtitle: Text(l10n.settingsExportSubtitle),
                  onTap: () => _exportBackup(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.upload_file_outlined),
                  title: Text(l10n.settingsImportBackup),
                  subtitle: Text(l10n.settingsImportSubtitle),
                  onTap: () => _importBackup(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    l10n.settingsHelpSection,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: Text(l10n.settingsTutorialTitle),
                  subtitle: Text(l10n.settingsTutorialSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onOpenTutorial != null
                      ? onOpenTutorial!()
                      : context.push('/tutorial'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.extension_outlined),
                  title: Text(l10n.settingsLanguagePacks),
                  subtitle: Text(
                    l10n.settingsLanguagePacksSubtitle(
                      packs.length,
                      packs.keys.map((e) => e.toUpperCase()).join(', '),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.code_rounded),
                  title: Text(l10n.settingsRepository),
                  subtitle: Text(l10n.settingsRepositorySubtitle),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _openExternal(repositoryUri),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: Text(l10n.settingsReportIssue),
                  subtitle: Text(l10n.settingsReportIssueSubtitle),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _openExternal(issuesUri),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tag_outlined),
                  title: Text(l10n.settingsCurrentVersion),
                  subtitle: Text(currentVersion),
                ),
                if (!isPlayStoreBuild) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.new_releases_outlined,
                      color: releaseComparison == ReleaseComparison.updateAvailable
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(l10n.settingsLatestRelease),
                    subtitle: Text(latestReleaseSubtitle),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          tooltip: l10n.settingsLatestReleaseRefresh,
                          onPressed: latestReleaseAsync!.isLoading
                              ? null
                              : () {
                                  ref.invalidate(latestReleaseProvider);
                                  if (webUpdate.isSupported) {
                                    ref
                                        .read(webUpdateControllerProvider.notifier)
                                        .checkForUpdate(force: true);
                                  }
                                },
                        ),
                        const Icon(Icons.open_in_new_rounded, size: 18),
                      ],
                    ),
                    onTap: () =>
                        _openExternal(latestRelease?.htmlUrl ?? releasesUri),
                  ),
                ],
                if (webUpdate.isSupported) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.system_update_outlined,
                      color: webUpdate.updateAvailable
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(l10n.settingsWebAppUpdate),
                    subtitle: Text(webUpdateSubtitle),
                    trailing: webUpdate.updateAvailable
                        ? FilledButton.tonal(
                            onPressed: webUpdate.isApplying
                                ? null
                                : () => ref
                                    .read(webUpdateControllerProvider.notifier)
                                    .applyUpdate(),
                            child: Text(l10n.pwaUpdateNow),
                          )
                        : IconButton(
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            tooltip: l10n.settingsWebAppUpdate,
                            onPressed: webUpdate.isChecking
                                ? null
                                : () => _checkForWebUpdate(context, ref),
                          ),
                    onTap: webUpdate.updateAvailable
                        ? (webUpdate.isApplying
                            ? null
                            : () => ref
                                .read(webUpdateControllerProvider.notifier)
                                .applyUpdate())
                        : (webUpdate.isChecking
                            ? null
                            : () => _checkForWebUpdate(context, ref)),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l10n.settingsPrivacyPolicy),
                  subtitle: Text(l10n.settingsPrivacyPolicySubtitle),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _openExternal(privacyPolicyUri),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.settingsAbout),
                  subtitle: Text(l10n.settingsVersion(currentVersion)),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: l10n.appTitle,
                    applicationVersion: currentVersion,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FontSizeCard extends StatelessWidget {
  const _FontSizeCard({
    required this.fontScale,
    required this.onChanged,
  });

  final double fontScale;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.settingsFontSize,
                  style: theme.textTheme.titleSmall,
                ),
                const Spacer(),
                Text('${(fontScale * 100).round()}%'),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              l10n.settingsFontSizeDescription,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Slider(
              key: const Key('settings_font_size_slider'),
              value: fontScale,
              min: 0.85,
              max: 1.4,
              divisions: 11,
              onChanged: onChanged,
            ),
            const SizedBox(height: 4),
            Container(
              key: const Key('settings_font_size_preview_box'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: readingTheme.paperBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsFontSizePreviewLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: readingTheme.paperMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.settingsFontSizePreviewText,
                    key: const Key('settings_font_size_preview_text'),
                    style: TextStyle(
                      fontSize: 17 * fontScale,
                      height: 1.65,
                      color: readingTheme.paperText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
