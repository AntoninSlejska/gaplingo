import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/supported_languages.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/exercise_config.dart';
import '../../../domain/models/language_pack.dart';
import '../../../l10n/app_localizations.dart';
import '../../tutorial/domain/tutorial_content.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late String _uiLocale;
  late String _targetLang;
  late CefrLevel _level;
  late ExerciseMode _exerciseMode;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(appPreferencesProvider);
    _uiLocale = prefs.uiLocaleCode;
    _targetLang = prefs.targetLanguageCode;
    _level = CefrLevel.fromCode(prefs.preferredCefrLevel);
    _exerciseMode = prefs.exerciseMode;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 16),
                Icon(
                  Icons.auto_stories_rounded,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.onboardingTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.onboardingSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Text(
                  l10n.onboardingUiLanguage,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: const Key('onboarding_ui_language_dropdown'),
                  initialValue:
                      SupportedLanguages.uiLocaleCodes.contains(_uiLocale)
                          ? _uiLocale
                          : SupportedLanguages.uiLocales.first.code,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    prefixIcon: Icon(Icons.language_rounded),
                  ),
                  items: [
                    for (final lang in SupportedLanguages.uiLocales)
                      DropdownMenuItem(
                        value: lang.code,
                        child: Text(lang.nativeName),
                      ),
                  ],
                  onChanged: (next) {
                    if (next == null) return;
                    setState(() => _uiLocale = next);
                    ref.read(appPreferencesProvider.notifier).setUiLocale(next);
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.onboardingTargetLanguage,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: const Key('onboarding_target_language_dropdown'),
                  initialValue: SupportedLanguages.targetLanguages
                          .any((l) => l.code == _targetLang)
                      ? _targetLang
                      : SupportedLanguages.targetLanguages.first.code,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    prefixIcon: Icon(Icons.translate_rounded),
                  ),
                  items: [
                    for (final lang in SupportedLanguages.targetLanguages)
                      DropdownMenuItem(
                        value: lang.code,
                        child: Text(lang.labelWithCode),
                      ),
                  ],
                  onChanged: (next) {
                    if (next == null) return;
                    setState(() => _targetLang = next);
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.onboardingCefrLevel,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CefrLevel.values.map((level) {
                    final selected = _level == level;
                    return ChoiceChip(
                      label: Text(level.label),
                      selected: selected,
                      onSelected: (_) => setState(() => _level = level),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.onboardingExerciseMode,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SegmentedButton<ExerciseMode>(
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
                  selected: {_exerciseMode},
                  onSelectionChanged: (values) {
                    setState(() => _exerciseMode = values.first);
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  _exerciseMode == ExerciseMode.simple
                      ? l10n.exerciseModeSimpleDesc
                      : l10n.exerciseModeAdvancedDesc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 36),
                FilledButton.icon(
                  onPressed: () async {
                    await ref
                        .read(appPreferencesProvider.notifier)
                        .completeOnboarding(
                          uiLocaleCode: _uiLocale,
                          targetLanguageCode: _targetLang,
                          cefrLevel: _level.name,
                          exerciseMode: _exerciseMode,
                        );
                    if (context.mounted) {
                      context.go('/library');
                    }
                  },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(l10n.onboardingGetStarted),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    context.push(
                      '/tutorial',
                      extra: TutorialLaunchArgs(
                        fromOnboarding: true,
                        targetLanguageCode: _targetLang,
                        cefrLevel: _level.name,
                        exerciseMode: _exerciseMode,
                      ),
                    );
                  },
                  icon: const Icon(Icons.school_outlined),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.onboardingOpenTutorial),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
