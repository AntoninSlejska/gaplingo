import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class PronunciationPlayer {
  Stream<bool> get playingStream;
  Future<bool> play(List<String> candidateUrls);
  Future<void> stop();
  void dispose();
}

class AudioPlayersPronunciationPlayer implements PronunciationPlayer {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;
  final StreamController<bool> _playingController =
      StreamController<bool>.broadcast();
  bool _disposed = false;

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final player = AudioPlayer();
    _stateSub = player.onPlayerStateChanged.listen((state) {
      if (!_disposed && !_playingController.isClosed) {
        _playingController.add(state == PlayerState.playing);
      }
    });
    _player = player;
    return player;
  }

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Future<bool> play(List<String> candidateUrls) async {
    if (_disposed || candidateUrls.isEmpty) return false;
    final player = _ensurePlayer();
    for (final rawUrl in candidateUrls) {
      final url = rawUrl.trim();
      if (url.isEmpty) continue;
      try {
        await player.stop();
        await player.play(UrlSource(url));
        return true;
      } catch (_) {
        // Try next audio candidate (e.g. MP3 transcode vs original OGG/WAV).
      }
    }
    if (!_disposed && !_playingController.isClosed) {
      _playingController.add(false);
    }
    return false;
  }

  @override
  Future<void> stop() async {
    if (_disposed || _player == null) return;
    try {
      await _player!.stop();
    } catch (_) {
      // Ignore stop failures during teardown.
    }
    if (!_disposed && !_playingController.isClosed) {
      _playingController.add(false);
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_stateSub?.cancel());
    _stateSub = null;
    final player = _player;
    _player = null;
    if (player != null) {
      unawaited(player.dispose());
    }
    unawaited(_playingController.close());
  }
}

final pronunciationPlayerProvider =
    Provider.autoDispose<PronunciationPlayer>((ref) {
  final player = AudioPlayersPronunciationPlayer();
  ref.onDispose(player.dispose);
  return player;
});
