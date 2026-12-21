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
import 'features/discover/data/native_share_intent.dart';
import 'features/settings/data/web_update_service.dart';
import 'l10n/app_localizations.dart';

class GapLingoApp extends ConsumerStatefulWidget {
  const GapLingoApp({super.key});

  @override
  ConsumerState<GapLingoApp> createState() => _GapLingoAppState();
}

class _GapLingoAppState extends ConsumerState<GapLingoApp> {
  AppLifecycleListener? _lifecycleListener;
  late final NativeShareIntentService _shareIntentService;
  StreamSubscription<SharedTextIntent>? _shareIntentSub;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _checkForWebUpdate);
    _shareIntentService = createNativeShareIntentService();
    _shareIntentSub = _shareIntentService.stream.listen(_handleSharedIntent);
    Future.microtask(_checkForWebUpdate);
    Future.microtask(_checkInitialSharedIntent);
  }

  Future<void> _checkInitialSharedIntent() async {
    final initial = await _shareIntentService.getInitialSharedText();
    if (!mounted || initial == null) return;
    _handleSharedIntent(initial);
  }

  void _handleSharedIntent(SharedTextIntent intent) {
    if (!mounted || !intent.hasContent) return;
    final params = <String, String>{'autoFetch': '1'};
    if (intent.url != null && intent.url!.trim().isNotEmpty) {
      params['url'] = intent.url!.trim();
    }
    if (intent.title != null && intent.title!.trim().isNotEmpty) {
      params['title'] = intent.title!.trim();
    }
    if (intent.text != null && intent.text!.trim().isNotEmpty) {
      params['text'] = intent.text!.trim();
    }
    final target = Uri(path: '/import-text', queryParameters: params).toString();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(routerProvider).push(target);
    });
  }

  void _checkForWebUpdate() {
    if (!mounted) return;
    unawaited(ref.read(webUpdateControllerProvider.notifier).checkForUpdate());
  }

  @override
  void dispose() {
    _shareIntentSub?.cancel();
    _shareIntentService.dispose();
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

