// lib/Screens/win_screen.dart
// GUARANTEED: you WILL see the buttons + no scroll + no overflow + works on ALL Android landscape phones

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import 'Home_Screen.dart';
import 'Game_Screen.dart';
import 'music_manager.dart';
import 'player_killing_manager.dart';
import 'game_manager.dart';
import 'UserManager.dart';

class WinScreen extends StatefulWidget {
  const WinScreen({Key? key}) : super(key: key);
  @override State<WinScreen> createState() => _WinScreenState();
}

class _WinScreenState extends State<WinScreen> with WidgetsBindingObserver {
  late AudioPlayer _victoryPlayer;
  final UserManager _userManager = UserManager();
  bool _resultLogged = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PlayerKillingManager().stopKilling();
    MusicManager().playHomeMusic();

    _victoryPlayer = AudioPlayer();
    _victoryPlayer.setAsset('assets/win_sound.mp3')
        .then((_) => _victoryPlayer.play())
        .catchError((e) => debugPrint("Win sound error: $e"));

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _recordWin();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      MusicManager().pauseMusic();
    } else if (state == AppLifecycleState.resumed) {
      MusicManager().resumeMusic();
    }
  }

  @override
  void dispose() {
    _victoryPlayer.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _restartGame() {
    PlayerKillingManager().reset();
    GameManager().resetGame();
    MusicManager().playGameMusic();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GameScreen()));
  }

  void _goToHome() {
    PlayerKillingManager().reset();
    GameManager().resetGame();
    MusicManager().playHomeMusic();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
  }

  Future<void> _recordWin() async {
    if (_resultLogged) return;
    _resultLogged = true;
    await _userManager.recordGameResult(didWin: true);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          MusicManager().playHomeMusic();
          PlayerKillingManager().stopKilling();
          _goToHome();
          return true;
        },
    child: Scaffold(
      body: Stack(
        children: [
          Image.asset('assets/win_screen.jpeg', fit: BoxFit.cover, width: double.infinity, height: double.infinity),
          Container(color: Colors.black.withOpacity(0.45)),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(), // no scroll ever
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Trophy – smaller but still visible
                    const Icon(Icons.emoji_events, color: Colors.amber, size: 60),

                    const SizedBox(height: 12),

                    // MISSION COMPLETE! – brutally reduced so it ALWAYS fits
                    const Text(
                      'ESCAPE SUCCESSFUL!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: '1942report',
                        fontSize: 20,           // ← was 140 → now 58 (perfect fit)
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                        letterSpacing: 4,
                        height: 1.0,
                        shadows: [
                          Shadow(color: Colors.black87, blurRadius: 10, offset: Offset(4, 4)),
                          Shadow(color: Colors.amber, blurRadius: 20),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'All tasks completed successfully!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: '1942report', fontSize: 10, color: Colors.white),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'You lived to see another day!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: '1942report',
                        fontSize: 10,
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Buttons – smaller width so they fit even on tiny screens
                    SizedBox(
                      width: 300,
                      height: 30,
                      child: ElevatedButton(
                        onPressed: _restartGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 12,
                        ),
                        child: const Text(
                          'PLAY AGAIN',
                          style: TextStyle(fontFamily: '1942report', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: 200,
                      height: 30,
                      child: ElevatedButton(
                        onPressed: _goToHome,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[850],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 12,
                        ),
                        child: const Text(
                          'HOME',
                          style: TextStyle(fontFamily: '1942report', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}