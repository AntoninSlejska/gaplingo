import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pronunciation_player_stub.dart'
    if (dart.library.js_interop) 'pronunciation_player_web.dart'
    if (dart.library.io) 'pronunciation_player_io.dart' as impl;

abstract class PronunciationPlayer {
  Stream<bool> get playingStream;
  Future<bool> play(List<String> candidateUrls);
  Future<void> stop();
  void dispose();
}

final pronunciationPlayerProvider = Provider<PronunciationPlayer>((ref) {
  final player = impl.createPronunciationPlayer();
  ref.onDispose(player.dispose);
  return player;
});
