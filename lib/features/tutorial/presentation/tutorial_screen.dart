import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/preferences/app_preferences.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/tutorial_content.dart';
import 'tutorial_demos.dart';

class TutorialScreen extends ConsumerStatefulWidget {
  const TutorialScreen({
    super.key,
    this.args = const TutorialLaunchArgs(),
  });

  final TutorialLaunchArgs args;

  @override
  ConsumerState<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends ConsumerState<TutorialScreen> {
  static const int _totalSteps = 6;

  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _completingOnboarding = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _closeTutorial() {
    final prefs = ref.read(appPreferencesProvider);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(prefs.hasCompletedOnboarding ? '/settings' : '/onboarding');
    }
  }

  Future<void> _completeAndStartLearning() async {
    if (_completingOnboarding) return;
    setState(() => _completingOnboarding = true);
    try {
      final prefs = ref.read(appPreferencesProvider);
      final effectiveTargetLang =
          widget.args.targetLanguageCode ?? prefs.targetLanguageCode;
      await ref.read(appPreferencesProvider.notifier).completeOnboarding(
            uiLocaleCode: prefs.uiLocaleCode,
            targetLanguageCode: effectiveTargetLang,
            cefrLevel: widget.args.cefrLevel ?? prefs.preferredCefrLevel,
            exerciseMode: widget.args.exerciseMode ?? prefs.exerciseMode,
          );
      if (mounted) {
        context.go('/library');
      }
    } finally {
      if (mounted) {
        setState(() => _completingOnboarding = false);
      }
    }
  }

  void _goToPage(int page) {
    final target = page.clamp(0, _totalSteps - 1);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(appPreferencesProvider);
    final effectiveTargetLang =
        widget.args.targetLanguageCode ?? prefs.targetLanguageCode;
    final pack = TutorialContent.forTargetLanguage(effectiveTargetLang);
    final isPreOnboarding =
        widget.args.fromOnboarding || !prefs.hasCompletedOnboarding;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tutorialTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: l10n.tutorialSkip,
          onPressed: _closeTutorial,
        ),
        actions: [
          TextButton(
            onPressed: _closeTutorial,
            child: Text(l10n.tutorialSkip),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: (_currentPage + 1) / _totalSteps,
            minHeight: 3,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Text(
              l10n.tutorialStepProgress(_currentPage + 1, _totalSteps),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  children: [
                    _StepPage(
                      icon: Icons.auto_stories_rounded,
                      title: l10n.tutorialIntroTitle,
                      body: l10n.tutorialIntroBody,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _SummaryItem(
                                icon: Icons.menu_book_outlined,
                                text: l10n.tutorialIntroPointRealTexts,
                              ),
                              const Divider(height: 20),
                              _SummaryItem(
                                icon: Icons.quiz_outlined,
                                text: l10n.tutorialIntroPointExercises,
                              ),
                              const Divider(height: 20),
                              _SummaryItem(
                                icon: Icons.book_outlined,
                                text: l10n.tutorialIntroPointVocab,
                              ),
                              const Divider(height: 20),
                              _SummaryItem(
                                icon: Icons.offline_pin_outlined,
                                text: l10n.tutorialIntroPointOffline,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _StepPage(
                      icon: Icons.dashboard_outlined,
                      title: l10n.tutorialStep1Title,
                      body: l10n.tutorialStep1Body,
                      child: const TutorialWorkflowDemo(),
                    ),
                    _StepPage(
                      icon: Icons.collections_bookmark_rounded,
                      title: l10n.tutorialStep2Title,
                      body: l10n.tutorialStep2Body,
                      child: const TutorialLibraryFilterDemo(),
                    ),
                    _StepPage(
                      icon: Icons.edit_note_rounded,
                      title: l10n.tutorialStep3Title,
                      body: l10n.tutorialStep3Body,
                      child: TutorialExerciseDemo(
                        pack: pack,
                        fontScale: prefs.fontScale,
                      ),
                    ),
                    _StepPage(
                      icon: Icons.style_rounded,
                      title: l10n.tutorialStep4Title,
                      body: l10n.tutorialStep4Body,
                      child: TutorialVocabDemo(
                        wordEntry: pack.flashcardEntry,
                        uiLocaleCode: prefs.uiLocaleCode,
                      ),
                    ),
                    _StepPage(
                      icon: Icons.insights_rounded,
                      title: l10n.tutorialStep5Title,
                      body: l10n.tutorialStep5Body,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _SummaryItem(
                                icon: Icons.trending_up_rounded,
                                text: l10n.tutorialSummaryProgress,
                              ),
                              const Divider(height: 20),
                              _SummaryItem(
                                icon: Icons.share_outlined,
                                text: l10n.tutorialSummaryShare,
                              ),
                              const Divider(height: 20),
                              _SummaryItem(
                                icon: Icons.backup_outlined,
                                text: l10n.tutorialSummaryBackup,
                              ),
                              const Divider(height: 20),
                              _SummaryItem(
                                icon: Icons.school_outlined,
                                text: l10n.tutorialSummaryReopen,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _totalSteps; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _currentPage ? 20 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (_currentPage > 0)
                          TextButton.icon(
                            onPressed: () => _goToPage(_currentPage - 1),
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: Text(l10n.tutorialBack),
                          )
                        else
                          const SizedBox(width: 8),
                        if (_currentPage == _totalSteps - 1 && isPreOnboarding) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: _closeTutorial,
                                  child: Text(l10n.tutorialBackToSetup),
                                ),
                                FilledButton.icon(
                                  onPressed: _completingOnboarding
                                      ? null
                                      : _completeAndStartLearning,
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label: Text(l10n.onboardingGetStarted),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          const Spacer(),
                          if (_currentPage < _totalSteps - 1)
                            FilledButton.icon(
                              onPressed: () => _goToPage(_currentPage + 1),
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: Text(l10n.tutorialNext),
                            )
                          else
                            FilledButton.icon(
                              onPressed: _closeTutorial,
                              icon: const Icon(Icons.check_rounded),
                              label: Text(l10n.tutorialDone),
                            ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.icon,
    required this.title,
    required this.body,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 28,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
