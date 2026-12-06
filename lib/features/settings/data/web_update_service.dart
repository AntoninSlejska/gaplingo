import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'web_update_service_stub.dart'
    if (dart.library.js_interop) 'web_update_service_web.dart' as impl;

/// Result of checking for a newer deployed Web PWA build.
enum WebUpdateCheckResult {
  upToDate,
  updateAvailable,
  failed,
}

/// Platform bridge for checking and applying deployed Web PWA updates.
abstract class WebUpdateService {
  bool get isSupported;

  String? get currentBuildId;

  bool get hasPendingUpdate;

  Stream<bool> get updateAvailableStream;

  Future<WebUpdateCheckResult> checkForUpdate();

  Future<void> applyUpdate();

  void dispose();
}

/// Immutable UI state for Web PWA update detection and application.
class WebUpdateState {
  const WebUpdateState({
    required this.isSupported,
    this.isChecking = false,
    this.updateAvailable = false,
    this.isApplying = false,
    this.bannerDismissed = false,
  });

  final bool isSupported;
  final bool isChecking;
  final bool updateAvailable;
  final bool isApplying;
  final bool bannerDismissed;

  bool get showBanner => isSupported && updateAvailable && !bannerDismissed;

  WebUpdateState copyWith({
    bool? isSupported,
    bool? isChecking,
    bool? updateAvailable,
    bool? isApplying,
    bool? bannerDismissed,
  }) {
    return WebUpdateState(
      isSupported: isSupported ?? this.isSupported,
      isChecking: isChecking ?? this.isChecking,
      updateAvailable: updateAvailable ?? this.updateAvailable,
      isApplying: isApplying ?? this.isApplying,
      bannerDismissed: bannerDismissed ?? this.bannerDismissed,
    );
  }
}

/// Manages throttled update checks, dismissal, and reload application.
class WebUpdateController extends StateNotifier<WebUpdateState> {
  WebUpdateController(
    this._service, {
    this.minCheckInterval = const Duration(seconds: 30),
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        super(
          WebUpdateState(
            isSupported: _service.isSupported,
            updateAvailable: _service.hasPendingUpdate,
          ),
        ) {
    if (_service.isSupported) {
      _subscription = _service.updateAvailableStream.listen((available) {
        if (!mounted || !available) return;
        state = state.copyWith(
          updateAvailable: true,
          bannerDismissed: false,
        );
      });
    }
  }

  final WebUpdateService _service;
  final Duration minCheckInterval;
  final DateTime Function() _now;
  StreamSubscription<bool>? _subscription;
  DateTime? _lastCheckAt;

  /// Checks for a newer deployed web build, respecting [minCheckInterval] unless [force] is true.
  Future<WebUpdateCheckResult> checkForUpdate({bool force = false}) async {
    if (!state.isSupported) {
      return WebUpdateCheckResult.failed;
    }
    if (state.isChecking || state.isApplying) {
      return state.updateAvailable
          ? WebUpdateCheckResult.updateAvailable
          : WebUpdateCheckResult.failed;
    }

    final currentTime = _now();
    if (!force &&
        _lastCheckAt != null &&
        currentTime.difference(_lastCheckAt!) < minCheckInterval) {
      return state.updateAvailable
          ? WebUpdateCheckResult.updateAvailable
          : WebUpdateCheckResult.upToDate;
    }

    _lastCheckAt = currentTime;
    state = state.copyWith(isChecking: true);

    var result = WebUpdateCheckResult.failed;
    try {
      result = await _service.checkForUpdate();
    } catch (_) {
      result = WebUpdateCheckResult.failed;
    }

    if (!mounted) return result;

    final foundUpdate = result == WebUpdateCheckResult.updateAvailable;
    state = state.copyWith(
      isChecking: false,
      updateAvailable: state.updateAvailable || foundUpdate,
      bannerDismissed:
          (!state.updateAvailable && foundUpdate) ? false : state.bannerDismissed,
    );
    return state.updateAvailable
        ? WebUpdateCheckResult.updateAvailable
        : result;
  }

  /// Applies a pending update and reloads the web application.
  Future<void> applyUpdate() async {
    if (!state.isSupported || state.isApplying) return;
    state = state.copyWith(isApplying: true);
    try {
      await _service.applyUpdate();
    } finally {
      if (mounted) {
        state = state.copyWith(isApplying: false);
      }
    }
  }

  /// Hides the update banner for the current session without clearing availability.
  void dismissBanner() {
    if (!state.showBanner) return;
    state = state.copyWith(bannerDismissed: true);
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    super.dispose();
  }
}

final webUpdateServiceProvider = Provider<WebUpdateService>((ref) {
  final service = impl.createWebUpdateService();
  ref.onDispose(service.dispose);
  return service;
});

final webUpdateControllerProvider =
    StateNotifierProvider<WebUpdateController, WebUpdateState>((ref) {
  return WebUpdateController(ref.watch(webUpdateServiceProvider));
});
