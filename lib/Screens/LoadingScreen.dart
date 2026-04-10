// Fixed LoadingScreen.dart
// Migrated from audioplayers to just_audio for consistency across the project
// Removed import for audioplayers; added just_audio
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'Game_Screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({Key? key}) : super(key: key);

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  late AudioPlayer _audioPlayer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _initializeMedia();
  }

  Future<void> _initializeMedia() async {
    try {
      print('Starting media initialization...');

      // Initialize audio player
      _audioPlayer = AudioPlayer();

      // Play spooky sound effect
      print('Attempting to play sound...');
      await _audioPlayer.setAsset('assets/scary-laugh-377526.mp3');
      await _audioPlayer.play();
      print('Sound playing');

      // Small delay to ensure GIF has time to render before navigation starts
      //await Future.delayed(const Duration(milliseconds: 200));

      // Use a short timer so the GIF flashes once, then move on
      Future.delayed(const Duration(milliseconds: 200), () {
        _navigateToGame();
      });

    } catch (e) {
      print('Error initializing media: $e');
      // Navigate to game screen anyway if there's an error
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _navigateToGame();
        }
      });
    }
  }

  void _navigateToGame() {
    if (mounted && !_hasNavigated) {
      _hasNavigated = true;
      _audioPlayer.stop();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const GameScreen()),
      );
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // GIF background
          Image.asset(
            'assets/loading_screen.gif',
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
          // Loading text overlay
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                Text(
                  'Loading...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 50),
              ],
            ),
          ),
        ],
      ),
    );
  }
}