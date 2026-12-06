import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/features/settings/data/app_release_service.dart';
import 'package:gaplingo/features/settings/data/web_update_service.dart';
import 'package:gaplingo/features/settings/presentation/pwa_update_banner.dart';
import 'package:gaplingo/features/settings/presentation/settings_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWebUpdateService implements WebUpdateService {
  _FakeWebUpdateService({
    this.isSupported = true,
    this.hasPendingUpdate = false,
    this.onCheckForUpdate,
    this.onApplyUpdate,
  });

  @override
  final bool isSupported;

  @override
  String? get currentBuildId => isSupported ? '1001' : null;

  @override
  bool hasPendingUpdate;

  final Future<WebUpdateCheckResult> Function()? onCheckForUpdate;
  final Future<void> Function()? onApplyUpdate;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  int checkCallCount = 0;
  int applyCallCount = 0;
  bool disposed = false;

  @override
  Stream<bool> get updateAvailableStream => _controller.stream;

  void emitUpdateAvailable(bool available) {
    if (available) {
      hasPendingUpdate = true;
    }
    _controller.add(available);
  }

  @override
  Future<WebUpdateCheckResult> checkForUpdate() async {
    checkCallCount += 1;
    if (onCheckForUpdate != null) {
      return onCheckForUpdate!();
    }
    return hasPendingUpdate
        ? WebUpdateCheckResult.updateAvailable
        : WebUpdateCheckResult.upToDate;
  }

  @override
  Future<void> applyUpdate() async {
    applyCallCount += 1;
    if (onApplyUpdate != null) {
      await onApplyUpdate!();
    }
  }

  @override
  void dispose() {
    disposed = true;
    unawaited(_controller.close());
  }
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('WebUpdateController', () {
    test('does nothing when service is unsupported', () async {
      final service = _FakeWebUpdateService(isSupported: false);
      addTearDown(service.dispose);
      final controller = WebUpdateController(service);
      addTearDown(controller.dispose);

      final result = await controller.checkForUpdate(force: true);

      expect(result, WebUpdateCheckResult.failed);
      expect(service.checkCallCount, 0);
      expect(controller.state.isSupported, isFalse);
      expect(controller.state.showBanner, isFalse);
    });

    test('updates isChecking and exposes banner when update is detected',
        () async {
      final completer = Completer<WebUpdateCheckResult>();
      final service = _FakeWebUpdateService(
        onCheckForUpdate: () => completer.future,
      );
      addTearDown(service.dispose);
      final controller = WebUpdateController(service);
      addTearDown(controller.dispose);

      final checkFuture = controller.checkForUpdate();
      expect(controller.state.isChecking, isTrue);
      expect(controller.state.showBanner, isFalse);

      completer.complete(WebUpdateCheckResult.updateAvailable);
      final result = await checkFuture;

      expect(result, WebUpdateCheckResult.updateAvailable);
      expect(service.checkCallCount, 1);
      expect(controller.state.isChecking, isFalse);
      expect(controller.state.updateAvailable, isTrue);
      expect(controller.state.showBanner, isTrue);
    });

    test('throttles non-forced checks and allows forced or elapsed checks',
        () async {
      var now = DateTime(2026, 12, 6, 12, 0, 0);
      final service = _FakeWebUpdateService(
        onCheckForUpdate: () async => WebUpdateCheckResult.upToDate,
      );
      addTearDown(service.dispose);
      final controller = WebUpdateController(
        service,
        minCheckInterval: const Duration(seconds: 30),
        now: () => now,
      );
      addTearDown(controller.dispose);

      expect(await controller.checkForUpdate(), WebUpdateCheckResult.upToDate);
      expect(service.checkCallCount, 1);

      now = now.add(const Duration(seconds: 10));
      expect(await controller.checkForUpdate(), WebUpdateCheckResult.upToDate);
      expect(service.checkCallCount, 1);

      expect(
        await controller.checkForUpdate(force: true),
        WebUpdateCheckResult.upToDate,
      );
      expect(service.checkCallCount, 2);

      now = now.add(const Duration(seconds: 30));
      expect(await controller.checkForUpdate(), WebUpdateCheckResult.upToDate);
      expect(service.checkCallCount, 3);
    });

    test('distinguishes failed checks from upToDate and preserves detected update',
        () async {
      var nextResult = WebUpdateCheckResult.failed;
      final service = _FakeWebUpdateService(
        onCheckForUpdate: () async => nextResult,
      );
      addTearDown(service.dispose);
      final controller = WebUpdateController(service);
      addTearDown(controller.dispose);

      expect(
        await controller.checkForUpdate(force: true),
        WebUpdateCheckResult.failed,
      );
      expect(controller.state.updateAvailable, isFalse);

      nextResult = WebUpdateCheckResult.updateAvailable;
      expect(
        await controller.checkForUpdate(force: true),
        WebUpdateCheckResult.updateAvailable,
      );
      expect(controller.state.updateAvailable, isTrue);

      nextResult = WebUpdateCheckResult.failed;
      expect(
        await controller.checkForUpdate(force: true),
        WebUpdateCheckResult.updateAvailable,
      );
      expect(controller.state.updateAvailable, isTrue);
      expect(controller.state.showBanner, isTrue);
    });

    test('shows banner on stream event even after earlier upToDate check',
        () async {
      final service = _FakeWebUpdateService(
        onCheckForUpdate: () async => WebUpdateCheckResult.upToDate,
      );
      addTearDown(service.dispose);
      final controller = WebUpdateController(service);
      addTearDown(controller.dispose);

      await controller.checkForUpdate();
      expect(controller.state.updateAvailable, isFalse);
      expect(controller.state.showBanner, isFalse);

      service.emitUpdateAvailable(true);
      await Future<void>.delayed(Duration.zero);

      expect(controller.state.updateAvailable, isTrue);
      expect(controller.state.showBanner, isTrue);
    });

    test('dismissBanner stays dismissed across subsequent checks', () async {
      final service = _FakeWebUpdateService(
        onCheckForUpdate: () async => WebUpdateCheckResult.updateAvailable,
      );
      addTearDown(service.dispose);
      final controller = WebUpdateController(service);
      addTearDown(controller.dispose);

      await controller.checkForUpdate(force: true);
      expect(controller.state.showBanner, isTrue);

      controller.dismissBanner();

      expect(controller.state.updateAvailable, isTrue);
      expect(controller.state.bannerDismissed, isTrue);
      expect(controller.state.showBanner, isFalse);

      await controller.checkForUpdate(force: true);

      expect(controller.state.updateAvailable, isTrue);
      expect(controller.state.bannerDismissed, isTrue);
      expect(controller.state.showBanner, isFalse);
    });

    test('applyUpdate prevents duplicate concurrent calls and resets isApplying',
        () async {
      final completer = Completer<void>();
      final service = _FakeWebUpdateService(
        onApplyUpdate: () => completer.future,
      );
      addTearDown(service.dispose);
      final controller = WebUpdateController(service);
      addTearDown(controller.dispose);

      final firstApply = controller.applyUpdate();
      expect(controller.state.isApplying, isTrue);
      expect(service.applyCallCount, 1);

      await controller.applyUpdate();
      expect(service.applyCallCount, 1);

      completer.complete();
      await firstApply;

      expect(controller.state.isApplying, isFalse);
    });
  });

  group('PwaUpdateBanner', () {
    testWidgets('is hidden when showBanner is false', (tester) async {
      final service = _FakeWebUpdateService(hasPendingUpdate: false);
      addTearDown(service.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            webUpdateServiceProvider.overrideWithValue(service),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const Scaffold(body: PwaUpdateBanner()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('A new version of GapLingo is available.'),
        findsNothing,
      );
    });

    testWidgets('triggers applyUpdate and dismisses when requested',
        (tester) async {
      final service = _FakeWebUpdateService(hasPendingUpdate: true);
      addTearDown(service.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            webUpdateServiceProvider.overrideWithValue(service),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const Scaffold(body: PwaUpdateBanner()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('A new version of GapLingo is available.'),
        findsOneWidget,
      );
      expect(find.text('Update'), findsOneWidget);

      await tester.tap(find.text('Update'));
      await tester.pump();
      expect(service.applyCallCount, 1);

      await tester.tap(find.byTooltip('Dismiss update notice'));
      await tester.pumpAndSettle();
      expect(
        find.text('A new version of GapLingo is available.'),
        findsNothing,
      );
    });
  });

  group('SettingsScreen Web App Update tile', () {
    Future<void> pumpSettingsWithWebUpdate(
      WidgetTester tester, {
      required WebUpdateService webUpdateService,
    }) async {
      SharedPreferences.setMockInitialValues({
        'has_completed_onboarding': true,
        'ui_locale_code': 'en',
        'target_language_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await db.close();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            languagePacksProvider.overrideWith((ref) async => const {}),
            latestReleaseProvider.overrideWith((ref) async => null),
            webUpdateServiceProvider.overrideWithValue(webUpdateService),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('omits Web App Update tile when unsupported', (tester) async {
      final service = _FakeWebUpdateService(isSupported: false);
      addTearDown(service.dispose);

      await pumpSettingsWithWebUpdate(tester, webUpdateService: service);

      await tester.scrollUntilVisible(find.text('Latest Release'), 200);
      await tester.pumpAndSettle();

      expect(find.text('Web App Update'), findsNothing);
    });

    testWidgets(
        'shows Web App Update tile, checks on tap, and shows up-to-date SnackBar',
        (tester) async {
      final service = _FakeWebUpdateService(
        isSupported: true,
        onCheckForUpdate: () async => WebUpdateCheckResult.upToDate,
      );
      addTearDown(service.dispose);

      await pumpSettingsWithWebUpdate(tester, webUpdateService: service);

      await tester.scrollUntilVisible(find.text('Web App Update'), 200);
      await tester.ensureVisible(find.text('Web App Update'));
      await tester.pumpAndSettle();

      expect(find.text('Web App Update'), findsOneWidget);
      expect(
        find.text('Check for a newer deployed version'),
        findsOneWidget,
      );

      await tester.tap(find.text('Web App Update'));
      await tester.pumpAndSettle();

      expect(service.checkCallCount, 1);
      expect(
        find.text('GapLingo is already on the latest deployed web version.'),
        findsOneWidget,
      );
    });

    testWidgets('shows failure SnackBar when update check fails offline',
        (tester) async {
      final service = _FakeWebUpdateService(
        isSupported: true,
        onCheckForUpdate: () async => WebUpdateCheckResult.failed,
      );
      addTearDown(service.dispose);

      await pumpSettingsWithWebUpdate(tester, webUpdateService: service);

      await tester.scrollUntilVisible(find.text('Web App Update'), 200);
      await tester.ensureVisible(find.text('Web App Update'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Web App Update'));
      await tester.pumpAndSettle();

      expect(service.checkCallCount, 1);
      expect(
        find.text(
          'Could not check for web app updates. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('GapLingo is already on the latest deployed web version.'),
        findsNothing,
      );
    });

    testWidgets('shows Update action when ready and refreshes on Latest Release',
        (tester) async {
      var nextResult = WebUpdateCheckResult.upToDate;
      final service = _FakeWebUpdateService(
        isSupported: true,
        onCheckForUpdate: () async => nextResult,
      );
      addTearDown(service.dispose);

      await pumpSettingsWithWebUpdate(tester, webUpdateService: service);

      await tester.scrollUntilVisible(find.text('Latest Release'), 200);
      await tester.ensureVisible(find.text('Latest Release'));
      await tester.pumpAndSettle();

      nextResult = WebUpdateCheckResult.updateAvailable;
      await tester.tap(find.byTooltip('Check for latest release'));
      await tester.pumpAndSettle();

      expect(service.checkCallCount, 1);

      await tester.scrollUntilVisible(find.text('Web App Update'), 200);
      await tester.ensureVisible(find.text('Web App Update'));
      await tester.pumpAndSettle();

      expect(
        find.text('New version ready · Reload to update'),
        findsOneWidget,
      );
      expect(find.text('Update'), findsOneWidget);

      await tester.tap(find.text('Update'));
      await tester.pump();

      expect(service.applyCallCount, 1);
    });
  });
}
