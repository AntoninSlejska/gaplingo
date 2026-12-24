import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/presentation/exercise_settings_sheet.dart';
import '../domain/share_payload.dart';

class ShareExerciseSheet extends ConsumerStatefulWidget {
  const ShareExerciseSheet({
    super.key,
    required this.textEntry,
    this.parentCollection,
  });

  final TextEntry textEntry;
  final CollectionEntry? parentCollection;

  @override
  ConsumerState<ShareExerciseSheet> createState() => _ShareExerciseSheetState();
}

class _ShareExerciseSheetState extends ConsumerState<ShareExerciseSheet> {
  late ExerciseType _exerciseType;
  late ClozeInputMode _inputMode;
  late GapDensity _density;
  late int _paragraphsPerPart;
  late bool _instantFeedback;
  late bool _caseSensitive;
  bool _rightsConfirmed = false;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(appPreferencesProvider);
    final t = widget.textEntry;
    final c = widget.parentCollection;
    _exerciseType = ExerciseType.fromName(
      t.defaultExerciseType ?? c?.defaultExerciseType,
    );
    _inputMode = ClozeInputMode.fromName(
      t.defaultInputMode ?? c?.defaultInputMode,
    );
    _density = GapDensity.fromName(
      t.defaultDensity ?? c?.defaultDensity,
    );
    _paragraphsPerPart =
        t.defaultParagraphsPerPart ?? c?.defaultParagraphsPerPart ?? prefs.paragraphsPerPart;
    _instantFeedback =
        t.defaultInstantFeedback ?? c?.defaultInstantFeedback ?? true;
    _caseSensitive =
        t.defaultCaseSensitive ?? c?.defaultCaseSensitive ?? false;
  }

  SharedExercisePayload _buildPayload(ExerciseType effectiveExerciseType) {
    final t = widget.textEntry;
    return SharedExercisePayload(
      languageCode: t.languageCode,
      title: t.title,
      body: t.body,
      cefrLevel: t.cefrLevel,
      author: t.author,
      license: t.license,
      sourceName: t.sourceName,
      sourceUrl: t.sourceUrl,
      config: SharedExerciseConfig(
        exerciseType: effectiveExerciseType.name,
        inputMode: _inputMode.name,
        density: _density.name,
        paragraphsPerPart: _paragraphsPerPart,
        instantFeedback: _instantFeedback,
        caseSensitive: _caseSensitive,
      ),
    );
  }

  Future<void> _copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.shareLinkCopied)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pack = ref.watch(languagePacksProvider).valueOrNull?[widget.textEntry.languageCode];
    final supportedTypes = pack != null
        ? pack.filterSupportedExercises(ExerciseType.values)
        : ExerciseType.values.toList();
    final effectiveType = supportedTypes.contains(_exerciseType)
        ? _exerciseType
        : supportedTypes.first;
    final payload = _buildPayload(effectiveType);
    final shareUrl = ShareCodec.buildExerciseShareUrl(payload);
    final isLongUrl = shareUrl.length > ShareCodec.maxRecommendedUrlLength;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.share_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.shareExerciseTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.shareExerciseSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ExerciseType>(
                key: ValueKey('${widget.textEntry.id}_${pack?.code ?? 'none'}'),
                initialValue: effectiveType,
                decoration: InputDecoration(
                  labelText: l10n.collectionSettingsExerciseType,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                items: supportedTypes
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(exerciseTypeLabel(l10n, t)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _exerciseType = v);
                },
              ),
              if (effectiveType.supportsInputModes) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<ClozeInputMode>(
                  initialValue: _inputMode,
                  decoration: InputDecoration(
                    labelText: l10n.pickerInputMode,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: ClozeInputMode.values
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(inputModeLabel(l10n, m)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _inputMode = v);
                  },
                ),
              ],
              if (effectiveType.isCloze) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<GapDensity>(
                  initialValue: _density,
                  decoration: InputDecoration(
                    labelText: l10n.pickerDensity,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: GapDensity.values
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(densityLabel(l10n, d)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _density = v);
                  },
                ),
              ],
              const SizedBox(height: 12),
              Builder(
                builder: (_) {
                  const baseOptions = [1, 2, 3, 4, 5, 6, 8, 10, 0];
                  final options = baseOptions.contains(_paragraphsPerPart)
                      ? baseOptions
                      : [_paragraphsPerPart, ...baseOptions];
                  return DropdownButtonFormField<int>(
                    initialValue: _paragraphsPerPart,
                    decoration: InputDecoration(
                      labelText: l10n.settingsParagraphsPerPart,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: options
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(
                              value == 0 ? l10n.settingsParagraphsAll : '$value',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _paragraphsPerPart = v);
                    },
                  );
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.pickerInstantFeedback),
                value: _instantFeedback,
                onChanged: (v) => setState(() => _instantFeedback = v),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.pickerCaseSensitive),
                value: _caseSensitive,
                onChanged: (v) => setState(() => _caseSensitive = v),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.shareLinkLengthLabel(shareUrl.length),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isLongUrl
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (isLongUrl) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.shareLinkLongWarning,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _rightsConfirmed,
                onChanged: (v) =>
                    setState(() => _rightsConfirmed = v ?? false),
                title: Text(
                  l10n.shareRightsConfirmationLabel,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _rightsConfirmed ? () => _copyLink(shareUrl) : null,
                icon: const Icon(Icons.copy_rounded),
                label: Text(l10n.shareCopyLink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
