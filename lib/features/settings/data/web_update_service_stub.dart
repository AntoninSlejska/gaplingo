import 'web_update_service.dart';

WebUpdateService createWebUpdateService() => _StubWebUpdateService();

class _StubWebUpdateService implements WebUpdateService {
  @override
  bool get isSupported => false;

  @override
  String? get currentBuildId => null;

  @override
  bool get hasPendingUpdate => false;

  @override
  Stream<bool> get updateAvailableStream => const Stream<bool>.empty();

  @override
  Future<WebUpdateCheckResult> checkForUpdate() async =>
      WebUpdateCheckResult.failed;

  @override
  Future<void> applyUpdate() async {}

  @override
  void dispose() {}
}
