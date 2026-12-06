import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'pronunciation_player.dart';

PronunciationPlayer createPronunciationPlayer() => _WebPronunciationPlayer();

class _WebPronunciationPlayer implements PronunciationPlayer {
  final StreamController<bool> _playingController =
      StreamController<bool>.broadcast();
  web.HTMLAudioElement? _audio;
  StreamSubscription<web.Event>? _endedSub;
  StreamSubscription<web.Event>? _pauseSub;
  StreamSubscription<web.Event>? _errorSub;
  bool _disposed = false;
  int _playRequestId = 0;

  @override
  Stream<bool> get playingStream => _playingController.stream;

  void _emitPlaying(bool playing) {
    if (!_disposed && !_playingController.isClosed) {
      _playingController.add(playing);
    }
  }

  void _cleanupAudio({web.HTMLAudioElement? target}) {
    final audio = target ?? _audio;
    if (audio != null && (target == null || identical(audio, _audio))) {
      unawaited(_endedSub?.cancel());
      _endedSub = null;
      unawaited(_pauseSub?.cancel());
      _pauseSub = null;
      unawaited(_errorSub?.cancel());
      _errorSub = null;
      _audio = null;
    }
    if (audio != null) {
      try {
        audio.pause();
        audio.src = '';
        audio.load();
      } catch (_) {
        // Ignore teardown errors on detached elements.
      }
    }
  }

  @override
  Future<bool> play(List<String> candidateUrls) async {
    if (_disposed || candidateUrls.isEmpty) return false;
    final requestId = ++_playRequestId;
    // Clean up synchronously so audio.play() keeps the browser user gesture.
    _cleanupAudio();

    for (final rawUrl in candidateUrls) {
      if (_disposed || requestId != _playRequestId) return false;
      final url = rawUrl.trim();
      if (url.isEmpty) continue;

      final audio = web.HTMLAudioElement()
        ..preload = 'auto'
        ..src = url;
      _audio = audio;

      try {
        await audio.play().toDart;
        if (_disposed || requestId != _playRequestId) {
          _cleanupAudio(target: audio);
          return false;
        }
        _endedSub = audio.onEnded.listen((_) {
          if (identical(_audio, audio)) {
            _emitPlaying(false);
          }
        });
        _pauseSub = audio.onPause.listen((_) {
          if (identical(_audio, audio)) {
            _emitPlaying(false);
          }
        });
        _errorSub = audio.onError.listen((_) {
          if (identical(_audio, audio)) {
            _emitPlaying(false);
          }
        });
        _emitPlaying(true);
        return true;
      } catch (_) {
        _cleanupAudio(target: audio);
      }
    }

    _emitPlaying(false);
    return false;
  }

  @override
  Future<void> stop() async {
    _playRequestId++;
    if (_disposed) return;
    _cleanupAudio();
    _emitPlaying(false);
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _playRequestId++;
    _cleanupAudio();
    unawaited(_playingController.close());
  }
}
