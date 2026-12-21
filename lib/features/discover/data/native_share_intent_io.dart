import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import 'bookmarklet_import.dart';
import 'native_share_intent.dart';

class _IoNativeShareIntentService implements NativeShareIntentService {
  _IoNativeShareIntentService() {
    if (Platform.isAndroid) {
      _channel.setMethodCallHandler(_handleMethodCall);
    }
  }

  static const MethodChannel _channel =
      MethodChannel('eu.slejska.gaplingo/share_intent');

  final StreamController<SharedTextIntent> _controller =
      StreamController<SharedTextIntent>.broadcast();

  @override
  Stream<SharedTextIntent> get stream => _controller.stream;

  @override
  Future<SharedTextIntent?> getInitialSharedText() async {
    if (!Platform.isAndroid) return null;
    try {
      final raw =
          await _channel.invokeMapMethod<String, String>('getInitialSharedText');
      return _parsePayload(raw);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    if (call.method != 'onSharedText') return;
    final args = call.arguments;
    if (args is! Map) return;
    final map = <String, String>{};
    args.forEach((key, value) {
      if (key is String && value is String) {
        map[key] = value;
      }
    });
    final parsed = _parsePayload(map);
    if (parsed != null && !_controller.isClosed) {
      _controller.add(parsed);
    }
  }

  SharedTextIntent? _parsePayload(Map<String, String>? raw) {
    if (raw == null || raw.isEmpty) return null;
    final extracted = BookmarkletImport.extractUrlFromSharedInput(
      url: raw['url'],
      text: raw['text'],
    );
    final rawTitle = raw['title']?.trim();
    final intent = SharedTextIntent(
      url: extracted.url,
      title: (rawTitle != null && rawTitle.isNotEmpty) ? rawTitle : null,
      text: extracted.text,
    );
    return intent.hasContent ? intent : null;
  }

  @override
  void dispose() {
    if (Platform.isAndroid) {
      _channel.setMethodCallHandler(null);
    }
    unawaited(_controller.close());
  }
}

NativeShareIntentService createNativeShareIntentService() =>
    _IoNativeShareIntentService();
