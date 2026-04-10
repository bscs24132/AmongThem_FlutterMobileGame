// lib/Screens/lose_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Home_Screen.dart';
import 'Game_Screen.dart';
import 'music_manager.dart';
import 'player_killing_manager.dart';
import 'game_manager.dart';
import 'UserManager.dart';

class LoseScreen extends StatefulWidget {
  const LoseScreen({Key? key}) : super(key: key);

  @override
  State<LoseScreen> createState() => _LoseScreenState();
}

class _LoseScreenState extends State<LoseScreen> with WidgetsBindingObserver {
  final UserManager _userManager = UserManager();
  bool _resultLogged = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PlayerKillingManager().stopKilling();
    MusicManager().playLoseMusic();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _recordLoss();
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
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _restartGame() {
    PlayerKillingManager().reset();
    MusicManager().playGameMusic();
    GameManager().resetGame();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GameScreen()));
  }

  void _goToHome() {
    PlayerKillingManager().reset();
    MusicManager().playHomeMusic();
    GameManager().resetGame();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
  }

  Future<void> _recordLoss() async {
    if (_resultLogged) return;
    _resultLogged = true;
    await _userManager.recordGameResult(didWin: false);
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
          // Background
          Image.asset(
            'assets/lose_screen.jpeg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

          // Optional dark overlay (helps text readability)
          Container(
            color: Colors.black.withOpacity(0.5), // ← This is 100% safe and correct
          ),

          // Main content – perfectly centered
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 50),
                    // YOU LOSE – auto scales
                    FittedBox(
                      fit: BoxFit.scaleDown,

                      child: Text(
                        'YOU LOSE',
                        style: TextStyle(
                          fontFamily: '1942report',
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF800000), // dark blood red
                          shadows: const [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 20,
                              offset: Offset(6, 6),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Text(
                      'Better luck next time...',
                      style: TextStyle(
                        fontFamily: '1942report',
                        fontSize: 20,
                        color: Colors.grey[400],
                        shadows: const [
                          Shadow(color: Colors.black87, blurRadius: 10),
                        ],
                      ),
                    ),

                    const SizedBox(height: 50),

                    // RESTART Button
                    SizedBox(
                      width: 200,
                      height: 30,
                      child: ElevatedButton(
                        onPressed: _restartGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF800000),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          elevation: 15,
                        ),
                        child: const Text(
                          'RESTART',
                          style: TextStyle(
                            fontFamily: '1942report',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // HOME Button
                    SizedBox(
                      width: 150,
                      height: 30,
                      child: ElevatedButton(
                        onPressed: _goToHome,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[850],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          elevation: 15,
                        ),
                        child: const Text(
                          'HOME',
                          style: TextStyle(
                            fontFamily: '1942report',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 50),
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