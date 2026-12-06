import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'web_update_service.dart';

@JS('__gaplingoPwaUpdate')
external _GapLingoPwaUpdateBridge? get _pwaUpdateBridge;

extension type _GapLingoPwaUpdateBridge._(JSObject _) implements JSObject {
  external bool isSupported();
  external String? getCurrentBuildId();
  external bool isUpdateAvailable();
  external JSPromise<JSBoolean> checkForUpdate();
  external JSPromise<JSAny?> applyUpdate();
}

WebUpdateService createWebUpdateService() => _WebUpdateService();

class _WebUpdateService implements WebUpdateService {
  _WebUpdateService() {
    if (isSupported) {
      _eventSubscription =
          const web.EventStreamProvider<web.Event>('gaplingo-pwa-update-available')
              .forTarget(web.window)
              .listen((_) {
        if (!_disposed && !_controller.isClosed) {
          _controller.add(true);
        }
      });
    }
  }

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<web.Event>? _eventSubscription;
  bool _disposed = false;

  @override
  bool get isSupported {
    try {
      return _pwaUpdateBridge?.isSupported() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  String? get currentBuildId {
    try {
      return _pwaUpdateBridge?.getCurrentBuildId();
    } catch (_) {
      return null;
    }
  }

  @override
  bool get hasPendingUpdate {
    try {
      return _pwaUpdateBridge?.isUpdateAvailable() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<bool> get updateAvailableStream => _controller.stream;

  @override
  Future<bool> checkForUpdate() async {
    final bridge = _pwaUpdateBridge;
    if (bridge == null) return false;
    try {
      final result = await bridge.checkForUpdate().toDart;
      return result.toDart;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> applyUpdate() async {
    final bridge = _pwaUpdateBridge;
    if (bridge == null) return;
    try {
      await bridge.applyUpdate().toDart;
    } catch (_) {
      // Ignore bridge teardown errors while reloading.
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_eventSubscription?.cancel());
    _eventSubscription = null;
    unawaited(_controller.close());
  }
}
