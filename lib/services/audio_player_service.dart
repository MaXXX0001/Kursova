import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';


class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();

  AudioPlayer get player => _player;

  Future<void> play(String filePath) async {
    try {
      debugPrint('🔊 Playing from: $filePath');
      await _player.setFilePath(filePath);
      debugPrint('🔊 File set, duration: ${_player.duration}');
      await _player.play();
      debugPrint('🔊 Play command sent');
    } catch (e) {
      debugPrint('🔊 Play ERROR: $e');
      rethrow;
    }
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
  }

  bool get isPlaying => _player.playing;

  Stream<Duration> get positionStream => _player.positionStream;

  Future<void> dispose() async {
    await _player.dispose();
  }
}
