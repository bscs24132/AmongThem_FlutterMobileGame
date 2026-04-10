// File: music_manager.dart
import 'package:just_audio/just_audio.dart';

class MusicManager {
  static final MusicManager _instance = MusicManager._internal();
  factory MusicManager() => _instance;
  MusicManager._internal();

  final AudioPlayer _musicPlayer = AudioPlayer();
  String? _currentTrack;
  bool _isPlaying = false;

  // Play home music (looping)
  Future<void> playHomeMusic() async {
    if (_currentTrack == 'home' && _isPlaying) {
      return; // already playing
    }

    await _stopAndReset();
    try {
      await _musicPlayer.setLoopMode(LoopMode.all);
      await _musicPlayer.setAsset('assets/home_music.mp3');
      await _musicPlayer.play();
      _currentTrack = 'home';
      _isPlaying = true;
      print('Playing home music');
    } catch (e) {
      print('Error playing home music: $e');
      _isPlaying = false;
    }
  }

  // Play game music (looping) — works every time you enter a room
  Future<void> playGameMusic() async {
    if (_currentTrack == 'game' && _isPlaying) {
      return; // already playing
    }

    await _stopAndReset();
    try {
      await _musicPlayer.setLoopMode(LoopMode.all);
      await _musicPlayer.setAsset('assets/game_music.mp3');
      await _musicPlayer.play();
      _currentTrack = 'game';
      _isPlaying = true;
      print('Playing game music');
    } catch (e) {
      print('Error playing game music: $e');
      _isPlaying = false;
    }
  }

  // Play lose music (plays once)
  Future<void> playLoseMusic() async {
    await _stopAndReset();
    try {
      await _musicPlayer.setLoopMode(LoopMode.off);
      await _musicPlayer.setAsset('assets/lose.mp3');
      await _musicPlayer.play();
      _currentTrack = 'lose';
      _isPlaying = true;
      print('Playing lose music');
    } catch (e) {
      print('Error playing lose music: $e');
      _isPlaying = false;
    }
  }

  // Helper: stops music and prepares for a fresh track
  Future<void> _stopAndReset() async {
    try {
      await _musicPlayer.stop();
      _isPlaying = false;
    } catch (e) {
      print('Error stopping music: $e');
    }
  }

  // Pause (used when app goes to background)
  Future<void> pauseMusic() async {
    try {
      await _musicPlayer.pause();
      _isPlaying = false;
      print('Music paused');
    } catch (e) {
      print('Error pausing music: $e');
    }
  }

  // Resume (used when app comes back to foreground)
  Future<void> resumeMusic() async {
    try {
      await _musicPlayer.play();
      _isPlaying = true;
      print('Music resumed');
    } catch (e) {
      print('Error resuming music: $e');
    }
  }

  // Completely stop everything (useful before switching tracks)
  Future<void> stopMusic() async {
    await _stopAndReset();
    _currentTrack = null;
  }

  // Clean up when app closes
  void dispose() {
    _musicPlayer.dispose();
  }
}