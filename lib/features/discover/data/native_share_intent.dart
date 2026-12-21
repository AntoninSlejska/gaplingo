import 'native_share_intent_stub.dart'
    if (dart.library.io) 'native_share_intent_io.dart' as impl;

class SharedTextIntent {
  const SharedTextIntent({
    this.url,
    this.title,
    this.text,
  });

  final String? url;
  final String? title;
  final String? text;

  bool get hasContent =>
      (url != null && url!.trim().isNotEmpty) ||
      (text != null && text!.trim().isNotEmpty);
}

abstract class NativeShareIntentService {
  Future<SharedTextIntent?> getInitialSharedText();
  Stream<SharedTextIntent> get stream;
  void dispose();
}

NativeShareIntentService createNativeShareIntentService() =>
    impl.createNativeShareIntentService();
