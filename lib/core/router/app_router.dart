import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/engines/vocab_practice_engine.dart';
import '../../domain/models/exercise_config.dart';
import '../../features/dictionary/presentation/dictionary_screen.dart';
import '../../features/dictionary/presentation/vocab_practice_screen.dart';
import '../../features/discover/presentation/discover_screen.dart';
import '../../features/exercise/presentation/exercise_runner_screen.dart';
import '../../features/exercise/presentation/results_screen.dart';
import '../../features/library/presentation/collection_detail_screen.dart';
import '../../features/library/presentation/edit_text_screen.dart';
import '../../features/library/presentation/import_text_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/reader/presentation/reader_screen.dart';
import '../../features/settings/presentation/pwa_update_banner.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/share/presentation/share_import_screen.dart';
import '../../features/tutorial/domain/tutorial_content.dart';
import '../../features/tutorial/presentation/tutorial_screen.dart';
import '../../l10n/app_localizations.dart';
import '../preferences/app_preferences.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final hasOnboardedNotifier = ValueNotifier<bool>(
    ref.read(appPreferencesProvider.select((s) => s.hasCompletedOnboarding)),
  );
  ref.listen<bool>(
    appPreferencesProvider.select((s) => s.hasCompletedOnboarding),
    (_, next) => hasOnboardedNotifier.value = next,
  );

  final router = GoRouter(
    initialLocation: hasOnboardedNotifier.value ? '/library' : '/onboarding',
    refreshListenable: hasOnboardedNotifier,
    redirect: (context, state) {
      final hasOnboarded = hasOnboardedNotifier.value;
      final location = state.matchedLocation;
      if (location == '/') {
        return hasOnboarded ? '/library' : '/onboarding';
      }
      if (!hasOnboarded &&
          location != '/onboarding' &&
          location != '/tutorial' &&
          location != '/share') {
        final params = state.uri.queryParameters;
        final isIncomingImport = location == '/import-text' &&
            ((params['url']?.trim().isNotEmpty ?? false) ||
                (params['text']?.trim().isNotEmpty ?? false) ||
                (params['b']?.trim().isNotEmpty ?? false));
        if (!isIncomingImport) {
          return '/onboarding';
        }
      }
      if (hasOnboarded && location == '/onboarding') {
        return '/library';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/tutorial',
        builder: (context, state) {
          final args = state.extra is TutorialLaunchArgs
              ? state.extra! as TutorialLaunchArgs
              : const TutorialLaunchArgs();
          return TutorialScreen(args: args);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/discover',
                builder: (context, state) => const DiscoverScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dictionary',
                builder: (context, state) => const DictionaryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/import-text',
        builder: (context, state) {
          final params = state.uri.queryParameters;
          final collectionId = int.tryParse(params['collectionId'] ?? '');
          final autoFetchRaw = params['autoFetch']?.toLowerCase();
          return ImportTextScreen(
            initialCollectionId: collectionId,
            initialUrl: params['url'],
            initialTitle: params['title'],
            initialBody: params['text'],
            bookmarkletPayload: params['b'],
            autoFetch: autoFetchRaw == '1' || autoFetchRaw == 'true',
          );
        },
      ),
      GoRoute(
        path: '/collection/:collectionId',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['collectionId']!);
          return CollectionDetailScreen(collectionId: id);
        },
      ),
      GoRoute(
        path: '/edit-text/:textId',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['textId']!);
          return EditTextScreen(textId: id);
        },
      ),
      GoRoute(
        path: '/reader/:textId',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['textId']!);
          final part =
              int.tryParse(state.uri.queryParameters['part'] ?? '') ?? 0;
          return ReaderScreen(textId: id, initialPartIndex: part);
        },
      ),
      GoRoute(
        path: '/exercise/:textId',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['textId']!);
          final params = state.uri.queryParameters;
          final resumeSessionId = int.tryParse(params['sessionId'] ?? '');
          final freshRaw = params['fresh']?.toLowerCase();
          final forceNew = freshRaw == '1' || freshRaw == 'true';
          final config = state.extra is ExerciseConfig
              ? state.extra! as ExerciseConfig
              : const ExerciseConfig(type: ExerciseType.articles);
          return ExerciseRunnerScreen(
            textId: id,
            config: config,
            resumeSessionId: resumeSessionId,
            forceNew: forceNew,
          );
        },
      ),
      GoRoute(
        path: '/results/:sessionId',
        builder: (context, state) {
          final sessionId = int.parse(state.pathParameters['sessionId']!);
          return ResultsScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: '/dictionary/practice',
        builder: (context, state) {
          final fallbackLang = ref.read(appPreferencesProvider).targetLanguageCode;
          final config = state.extra is VocabPracticeConfig
              ? state.extra! as VocabPracticeConfig
              : VocabPracticeConfig(languageCode: fallbackLang);
          return VocabPracticeScreen(config: config);
        },
      ),
      GoRoute(
        path: '/share',
        builder: (context, state) {
          return ShareImportScreen(
            encodedData: state.uri.queryParameters['d'],
            gistId: state.uri.queryParameters['gist'],
            rawJson: state.extra is String ? state.extra! as String : null,
          );
        },
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    hasOnboardedNotifier.dispose();
  });
  return router;
});

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          const PwaUpdateBanner(),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: l10n.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: l10n.navDiscover,
          ),
          NavigationDestination(
            icon: const Icon(Icons.book_outlined),
            selectedIcon: const Icon(Icons.book),
            label: l10n.navDictionary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: l10n.navProgress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
