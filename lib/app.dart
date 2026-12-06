import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/database/database_providers.dart';
import 'core/preferences/app_preferences.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/data/web_update_service.dart';
import 'l10n/app_localizations.dart';

class GapLingoApp extends ConsumerStatefulWidget {
  const GapLingoApp({super.key});

  @override
  ConsumerState<GapLingoApp> createState() => _GapLingoAppState();
}

class _GapLingoAppState extends ConsumerState<GapLingoApp> {
  AppLifecycleListener? _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _checkForWebUpdate);
    Future.microtask(_checkForWebUpdate);
  }

  void _checkForWebUpdate() {
    if (!mounted) return;
    unawaited(ref.read(webUpdateControllerProvider.notifier).checkForUpdate());
  }

  @override
  void dispose() {
    _lifecycleListener?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ensure database seed & language packs initialize at startup.
    ref.watch(databaseSeedProvider);
    ref.watch(languagePacksProvider);

    final prefs = ref.watch(appPreferencesProvider);
    final router = ref.watch(routerProvider);

    final (theme, darkTheme, themeMode) = switch (prefs.readingThemeMode) {
      ReadingThemeMode.light => (AppTheme.light(), AppTheme.dark(), ThemeMode.light),
      ReadingThemeMode.sepia => (AppTheme.sepia(), AppTheme.dark(), ThemeMode.light),
      ReadingThemeMode.dark => (AppTheme.light(), AppTheme.dark(), ThemeMode.dark),
      ReadingThemeMode.system => (AppTheme.light(), AppTheme.dark(), ThemeMode.system),
    };

    return MaterialApp.router(
      title: 'GapLingo',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      locale: prefs.uiLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}

