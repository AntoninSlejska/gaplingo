import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../l10n/app_localizations.dart';

bool hasCustomTextExerciseSettings(TextEntry t) {
  return t.defaultExerciseType != null ||
      t.defaultInputMode != null ||
      t.defaultDensity != null ||
      t.defaultParagraphsPerPart != null ||
      t.defaultInstantFeedback != null ||
      t.defaultCaseSensitive != null;
}

String formatExerciseSettingsSummary(
  AppLocalizations l10n, {
  String? defaultExerciseType,
  String? defaultInputMode,
  String? defaultDensity,
  int? defaultParagraphsPerPart,
  bool? defaultInstantFeedback,
  bool? defaultCaseSensitive,
  required String emptyFallback,
}) {
  final parts = <String>[];
  if (defaultExerciseType != null) {
    parts.add(exerciseTypeLabel(l10n, ExerciseType.fromName(defaultExerciseType)));
  }
  if (defaultInputMode != null) {
    parts.add(inputModeLabel(l10n, ClozeInputMode.fromName(defaultInputMode)));
  }
  if (defaultDensity != null) {
    parts.add(densityLabel(l10n, GapDensity.fromName(defaultDensity)));
  }
  if (defaultParagraphsPerPart != null) {
    final pLabel = defaultParagraphsPerPart == 0
        ? l10n.settingsParagraphsAll
        : '$defaultParagraphsPerPart';
    parts.add('${l10n.settingsParagraphsPerPart}: $pLabel');
  }
  if (defaultInstantFeedback != null && !defaultInstantFeedback) {
    parts.add('${l10n.pickerInstantFeedback}: Off');
  }
  if (defaultCaseSensitive == true) {
    parts.add(l10n.pickerCaseSensitive);
  }
  if (parts.isEmpty) {
    return emptyFallback;
  }
  return parts.join(' · ');
}

String exerciseTypeLabel(AppLocalizations l10n, ExerciseType type) {
  return switch (type) {
    ExerciseType.articles => l10n.pickerExerciseArticles,
    ExerciseType.prepositions => l10n.pickerExercisePrepositions,
    ExerciseType.conjunctions => l10n.pickerExerciseConjunctions,
    ExerciseType.auxiliaries => l10n.pickerExerciseAuxiliaries,
    ExerciseType.missingWords => l10n.pickerExerciseMissingWords,
    ExerciseType.cTest => l10n.pickerExerciseCTest,
    ExerciseType.paragraphOrder => l10n.pickerExerciseParagraphOrder,
    ExerciseType.sentenceOrder => l10n.pickerExerciseSentenceOrder,
    ExerciseType.wordOrder => l10n.pickerExerciseWordOrder,
  };
}

String inputModeLabel(AppLocalizations l10n, ClozeInputMode mode) {
  return switch (mode) {
    ClozeInputMode.multipleChoice => l10n.pickerModeMultipleChoice,
    ClozeInputMode.wordBank => l10n.pickerModeWordBank,
    ClozeInputMode.typeIn => l10n.pickerModeTypeIn,
  };
}

String densityLabel(AppLocalizations l10n, GapDensity density) {
  return switch (density) {
    GapDensity.light => l10n.pickerDensityLight,
    GapDensity.standard => l10n.pickerDensityStandard,
    GapDensity.full => l10n.pickerDensityFull,
  };
}

class ExerciseSettingsSheet extends ConsumerStatefulWidget {
  const ExerciseSettingsSheet.forCollection({
    super.key,
    required CollectionEntry this.collection,
  })  : textEntry = null,
        parentCollection = null;

  const ExerciseSettingsSheet.forText({
    super.key,
    required TextEntry this.textEntry,
    this.parentCollection,
  }) : collection = null;

  final CollectionEntry? collection;
  final TextEntry? textEntry;
  final CollectionEntry? parentCollection;

  @override
  ConsumerState<ExerciseSettingsSheet> createState() =>
      _ExerciseSettingsSheetState();
}

class _ExerciseSettingsSheetState extends ConsumerState<ExerciseSettingsSheet> {
  late ExerciseType? _exerciseType;
  late ClozeInputMode _inputMode;
  late GapDensity _density;
  late int? _paragraphsPerPart;
  late bool _instantFeedback;
  late bool _caseSensitive;

  bool get _isTextMode => widget.textEntry != null;

  @override
  void initState() {
    super.initState();
    if (_isTextMode) {
      final t = widget.textEntry!;
      final p = widget.parentCollection;
      final typeStr = t.defaultExerciseType ?? p?.defaultExerciseType;
      _exerciseType =
          typeStr != null ? ExerciseType.fromName(typeStr) : null;
      _inputMode =
          ClozeInputMode.fromName(t.defaultInputMode ?? p?.defaultInputMode);
      _density = GapDensity.fromName(t.defaultDensity ?? p?.defaultDensity);
      _paragraphsPerPart = t.defaultParagraphsPerPart;
      _instantFeedback =
          t.defaultInstantFeedback ?? p?.defaultInstantFeedback ?? true;
      _caseSensitive =
          t.defaultCaseSensitive ?? p?.defaultCaseSensitive ?? false;
    } else {
      final c = widget.collection!;
      _exerciseType = c.defaultExerciseType != null
          ? ExerciseType.fromName(c.defaultExerciseType)
          : null;
      _inputMode = ClozeInputMode.fromName(c.defaultInputMode);
      _density = GapDensity.fromName(c.defaultDensity);
      _paragraphsPerPart = c.defaultParagraphsPerPart;
      _instantFeedback = c.defaultInstantFeedback ?? true;
      _caseSensitive = c.defaultCaseSensitive ?? false;
    }
  }

  Future<void> _saveSettings() async {
    final db = ref.read(appDatabaseProvider);
    final languageCode =
        widget.textEntry?.languageCode ?? widget.collection?.languageCode;
    final packs = ref.read(languagePacksProvider).valueOrNull;
    final pack =
        languageCode != null && packs != null ? packs[languageCode] : null;
    final resolvedType =
        (_exerciseType != null &&
                (pack == null || pack.supportsExercise(_exerciseType!)))
            ? _exerciseType
            : null;
    if (_isTextMode) {
      await db.updateTextSettings(
        textId: widget.textEntry!.id,
        defaultExerciseType: resolvedType?.name,
        defaultInputMode: _inputMode.name,
        defaultDensity: _density.name,
        defaultParagraphsPerPart: _paragraphsPerPart,
        defaultInstantFeedback: _instantFeedback,
        defaultCaseSensitive: _caseSensitive,
      );
    } else {
      await db.updateCollectionSettings(
        collectionId: widget.collection!.id,
        defaultExerciseType: resolvedType?.name,
        defaultInputMode: _inputMode.name,
        defaultDensity: _density.name,
        defaultParagraphsPerPart: _paragraphsPerPart,
        defaultInstantFeedback: _instantFeedback,
        defaultCaseSensitive: _caseSensitive,
      );
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isTextMode ? l10n.textSettingsSaved : l10n.collectionSettingsSaved,
          ),
        ),
      );
  }

  Future<void> _resetDefaults() async {
    final db = ref.read(appDatabaseProvider);
    if (_isTextMode) {
      await db.updateTextSettings(textId: widget.textEntry!.id);
    } else {
      await db.updateCollectionSettings(collectionId: widget.collection!.id);
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isTextMode ? l10n.textSettingsSaved : l10n.collectionSettingsSaved,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final appParagraphs = ref.watch(
      appPreferencesProvider.select((s) => s.paragraphsPerPart),
    );
    final activeTypeList = ref.watch(
      appPreferencesProvider.select((s) => s.activeExerciseTypeList),
    );
    final languageCode =
        widget.textEntry?.languageCode ?? widget.collection?.languageCode;
    final packs = ref.watch(languagePacksProvider).valueOrNull;
    final pack =
        languageCode != null && packs != null ? packs[languageCode] : null;
    final supportedActiveTypes = pack != null
        ? pack.filterSupportedExercises(activeTypeList)
        : activeTypeList;
    final selectedType =
        (_exerciseType != null && (pack == null || pack.supportsExercise(_exerciseType!)))
            ? _exerciseType
            : null;
    final visibleTypes = [
      ...supportedActiveTypes,
      if (selectedType != null && !supportedActiveTypes.contains(selectedType))
        selectedType,
    ];
    final appDefaultLabel =
        appParagraphs == 0 ? l10n.settingsParagraphsAll : '$appParagraphs';

    String inheritedParagraphLabel;
    if (_isTextMode && widget.parentCollection?.defaultParagraphsPerPart != null) {
      final colVal = widget.parentCollection!.defaultParagraphsPerPart!;
      final colLabel = colVal == 0 ? l10n.settingsParagraphsAll : '$colVal';
      inheritedParagraphLabel = l10n.textSettingsUseCollectionDefault(colLabel);
    } else {
      inheritedParagraphLabel = l10n.collectionSettingsUseAppDefault(appDefaultLabel);
    }

    final showInputMode =
        selectedType == null || selectedType.supportsInputModes;
    final showDensity = selectedType == null || selectedType.isCloze;
    final showCaseSensitive =
        selectedType == null ||
        selectedType == ExerciseType.cTest ||
        (selectedType.supportsInputModes &&
            _inputMode == ClozeInputMode.typeIn);

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        minChildSize: 0.5,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.collectionSettingsTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_isTextMode) ...[
                const SizedBox(height: 4),
                Text(
                  widget.textEntry!.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 16),
              Text(
                l10n.collectionSettingsExerciseType,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(l10n.collectionSettingsAutoType),
                    selected: selectedType == null,
                    onSelected: (_) => setState(() => _exerciseType = null),
                  ),
                  for (final type in visibleTypes)
                    ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(exerciseTypeLabel(l10n, type)),
                      selected: selectedType == type,
                      onSelected: (_) => setState(() => _exerciseType = type),
                    ),
                ],
              ),
              if (showInputMode) ...[
                const SizedBox(height: 16),
                Text(l10n.pickerInputMode, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<ClozeInputMode>(
                  segments: [
                    ButtonSegment(
                      value: ClozeInputMode.multipleChoice,
                      label: Text(l10n.pickerModeMultipleChoice),
                    ),
                    ButtonSegment(
                      value: ClozeInputMode.wordBank,
                      label: Text(l10n.pickerModeWordBank),
                    ),
                    ButtonSegment(
                      value: ClozeInputMode.typeIn,
                      label: Text(l10n.pickerModeTypeIn),
                    ),
                  ],
                  selected: {_inputMode},
                  onSelectionChanged: (v) => setState(() => _inputMode = v.first),
                ),
              ],
              if (showDensity) ...[
                const SizedBox(height: 16),
                Text(l10n.pickerDensity, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<GapDensity>(
                  segments: [
                    ButtonSegment(
                      value: GapDensity.light,
                      label: Text(l10n.pickerDensityLight),
                    ),
                    ButtonSegment(
                      value: GapDensity.standard,
                      label: Text(l10n.pickerDensityStandard),
                    ),
                    ButtonSegment(
                      value: GapDensity.full,
                      label: Text(l10n.pickerDensityFull),
                    ),
                  ],
                  selected: {_density},
                  onSelectionChanged: (v) => setState(() => _density = v.first),
                ),
              ],
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.view_agenda_outlined),
                title: Text(l10n.settingsParagraphsPerPart),
                trailing: DropdownButton<int?>(
                  value: const [null, 1, 2, 3, 4, 5, 6, 8, 10, 0]
                          .contains(_paragraphsPerPart)
                      ? _paragraphsPerPart
                      : null,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text(inheritedParagraphLabel),
                    ),
                    for (final n in const [1, 2, 3, 4, 5, 6, 8, 10])
                      DropdownMenuItem<int?>(value: n, child: Text('$n')),
                    DropdownMenuItem<int?>(
                      value: 0,
                      child: Text(l10n.settingsParagraphsAll),
                    ),
                  ],
                  onChanged: (v) => setState(() => _paragraphsPerPart = v),
                ),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.pickerInstantFeedback),
                value: _instantFeedback,
                onChanged: (v) => setState(() => _instantFeedback = v),
              ),
              if (showCaseSensitive)
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.pickerCaseSensitive),
                  value: _caseSensitive,
                  onChanged: (v) => setState(() => _caseSensitive = v),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  TextButton(
                    onPressed: _resetDefaults,
                    child: Text(l10n.collectionSettingsReset),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _saveSettings,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ],
            ),
          );
        },
      ),
    );
  }
}
