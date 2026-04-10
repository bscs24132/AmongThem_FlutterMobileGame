import 'package:flutter/material.dart';

import 'cafeteria_screen.dart';
import 'morgue_screen.dart';
import 'mri_screen.dart';
import 'operation_screen.dart';
import 'patient_screen.dart';
import 'pharmaceutical_screen.dart';
import 'Game_Screen.dart';
import 'player_killing_manager.dart';
import 'music_manager.dart';
import 'lose_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with WidgetsBindingObserver {
  final PlayerKillingManager killingManager = PlayerKillingManager();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Set callbacks for the map screen
    killingManager.setCallbacks(
      onPlayerKilled: (playerName) {
        setState(() {}); // Update the UI to show dead players
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '$playerName has been eliminated!',
              style: TextStyle(color: Colors.grey),
            ),
            duration: const Duration(seconds: 2),
            backgroundColor: Color(0xFF800000),
          ),
        );
      },
      onGameOver: () {
        // Navigate to lose screen when game ends
        _navigateToLoseScreen();
      },
    );

    // Continue killing even on map screen
    killingManager.startKilling();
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

  void _navigateToLoseScreen() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoseScreen()),
    );
  }

  void _handleTap(BuildContext context, TapUpDetails details, Size screenSize) {
    final tapX = details.localPosition.dx / screenSize.width;
    final tapY = details.localPosition.dy / screenSize.height;

    if (tapX >= 0.00 && tapX < 0.33 && tapY >= 0.00 && tapY < 0.40) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const CafeteriaScreen()),
      );
    }

    else if (tapX >= 0.33 && tapX < 0.43 && tapY >= 0.00 && tapY < 0.40) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MorgueScreen()),
      );
    }

    else if (tapX >= 0.43 && tapX < 0.66 && tapY >= 0.00 && tapY < 0.40) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PatientScreen()),
      );
    }

    else if (tapX >= 0.30 && tapX < 0.60 && tapY >= 0.40 && tapY < 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PharmaceuticalScreen()),
      );
    }

    else if (tapX >= 0.66 && tapX <= 1.00 && tapY >= 0.00 && tapY < 0.60) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MriScreen()),
      );
    }

    else if (tapX >= 0.66 && tapX <= 1.00 && tapY >= 0.60 && tapY <= 1.00) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OperationScreen()),
      );
    }

    else if (tapX >= 0.00 && tapX < 0.30 && tapY >= 0.70 && tapY <= 1.00) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const GameScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.black.withOpacity(0.9),
            title: Text(
              'Exit Game?',
              style: TextStyle(color: Colors.white, fontFamily: '1942report'),
            ),
            content: Text(
              'Are you sure you want to exit? Your progress will be lost.',
              style: TextStyle(color: Colors.white70, fontFamily: '1942report'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('CANCEL', style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('EXIT', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ?? false;

        if (shouldExit) {
          MusicManager().playHomeMusic();
          PlayerKillingManager().stopKilling();
        }
        return shouldExit;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
          onTapUp: (details) => _handleTap(context, details, screenSize),
          child: Stack(
            children: [
              // Map Image
              SizedBox.expand(
                child: Image.asset(
                  "assets/mapfinal.jpeg",
                  fit: BoxFit.fill,
                ),
              ),

              // PLAYER ICONS OVERLAY (Top Left)
              PlayerIconsOverlay(players: killingManager.players,verticalColumn: true),
            ],
          ),
        ),
      ),
    );
  }
}