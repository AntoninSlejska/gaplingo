import 'native_share_intent.dart';

class _StubNativeShareIntentService implements NativeShareIntentService {
  @override
  Future<SharedTextIntent?> getInitialSharedText() async => null;

  @override
  Stream<SharedTextIntent> get stream => const Stream.empty();

  @override
  void dispose() {}
}

NativeShareIntentService createNativeShareIntentService() =>
    _StubNativeShareIntentService();
