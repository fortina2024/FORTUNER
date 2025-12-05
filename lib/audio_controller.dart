import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  bool isPlaying = false;
  Duration position = Duration.zero;
  Duration total = Duration.zero;
  int? currentSongId;

  AudioController() {
    _player.onPlayerStateChanged.listen((state) {
      isPlaying = state == PlayerState.playing;
      notifyListeners();
    });

    _player.onDurationChanged.listen((d) {
      total = d;
      notifyListeners();
    });

    _player.onPositionChanged.listen((p) {
      position = p;
      notifyListeners();
    });

    _player.onPlayerComplete.listen((_) {
      isPlaying = false;
      position = Duration.zero;
      notifyListeners();
    });
  }

  Future<void> playSong(int id) async {
    currentSongId = id;
    await _player.stop();
    await _player.play(AssetSource("audios/$id.mp3"));
  }

  Future<void> playPiano(int id) async {
    currentSongId = id;
    await _player.stop();
    await _player.play(AssetSource("audios_piano/$id.mp3"));
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    await _player.resume();
  }

  Future<void> stop() async {
    await _player.stop();
    isPlaying = false;
    position = Duration.zero;
    notifyListeners();
  }
}

final audio = AudioController(); // GLOBAL
