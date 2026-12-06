import 'dart:async';

import 'pronunciation_player.dart';

PronunciationPlayer createPronunciationPlayer() => _StubPronunciationPlayer();

class _StubPronunciationPlayer implements PronunciationPlayer {
  final StreamController<bool> _playingController =
      StreamController<bool>.broadcast();

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Future<bool> play(List<String> candidateUrls) async => false;

  @override
  Future<void> stop() async {}

  @override
  void dispose() {
    unawaited(_playingController.close());
  }
}
