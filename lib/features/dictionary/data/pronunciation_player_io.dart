import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'pronunciation_player.dart';

PronunciationPlayer createPronunciationPlayer() =>
    AudioPlayersPronunciationPlayer();

class AudioPlayersPronunciationPlayer implements PronunciationPlayer {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;
  final StreamController<bool> _playingController =
      StreamController<bool>.broadcast();
  bool _disposed = false;
  int _playRequestId = 0;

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
    final requestId = ++_playRequestId;
    final player = _ensurePlayer();
    for (final rawUrl in candidateUrls) {
      if (_disposed || requestId != _playRequestId) return false;
      final url = rawUrl.trim();
      if (url.isEmpty) continue;
      try {
        if (player.state != PlayerState.stopped) {
          await player.stop();
        }
        if (_disposed || requestId != _playRequestId) return false;
        final mimeType =
            url.toLowerCase().endsWith('.mp3') ? 'audio/mpeg' : null;
        await player.play(UrlSource(url, mimeType: mimeType));
        if (_disposed || requestId != _playRequestId) {
          await player.stop();
          return false;
        }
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
    _playRequestId++;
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
    _playRequestId++;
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
