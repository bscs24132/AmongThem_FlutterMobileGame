import 'package:flutter/material.dart';
import 'map_screen.dart';
import 'player_killing_manager.dart';
import 'lose_screen.dart';
import 'music_manager.dart';
import 'UserManager.dart';
import 'game_manager.dart';
import 'evidence_counter.dart';
import 'room_item_widget.dart';
import 'win_screen.dart';
import 'win_screen.dart';
class PharmaceuticalScreen extends StatefulWidget {
  const PharmaceuticalScreen({Key? key}) : super(key: key);

  @override
  _PharmaceuticalScreenState createState() => _PharmaceuticalScreenState();
}

class _PharmaceuticalScreenState extends State<PharmaceuticalScreen> with WidgetsBindingObserver {
  final PlayerKillingManager killingManager = PlayerKillingManager();
  final UserManager _userManager = UserManager();
  final GameManager _gameManager = GameManager();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Set callbacks for this screen
    killingManager.setCallbacks(
      onPlayerKilled: (playerName) {
        setState(() {});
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
        _navigateToLoseScreen();
      },
    );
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

  void _openMap() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MapScreen()),
          (route) => route.isFirst,
    );
  }
  Future<void> _handleItemTap() async {
    var item = _gameManager.getItemInRoom('pharmaceutical');
    if (item == null || item.isCompleted) return;

    final result = await Navigator.pushNamed(
      context,
      item.minigameRoute,
      arguments: {'itemId': item.id, 'itemName': item.name},
    );

    if (result == true) {
      _gameManager.completeMinigame(item.id);
      _userManager.addEvidence();
      setState(() {});

      _showEvidenceDialog();

      if (_gameManager.areAllTasksCompleted()) {
        _showWinDialog();
      }
    }
  }

  void _showEvidenceDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.green, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 80),
              const SizedBox(height: 20),
              Text(
                'TASK DONE!',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontFamily: '1942report',
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Task: ${_gameManager.evidenceCount}/${_gameManager.maxEvidence}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: '1942report',
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: Text(
                  'CONTINUE',
                  style: TextStyle(
                    fontFamily: '1942report',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWinDialog() {
    PlayerKillingManager().stopKilling();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.95),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.amber, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withOpacity(0.6),
                blurRadius: 40,
                spreadRadius: 8,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.stars, color: Colors.amber, size: 100),
              const SizedBox(height: 20),
              Text(
                'ALL TASKS DONE!',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: '1942report',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const WinScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                ),
                child: Text(
                  'CONTINUE',
                  style: TextStyle(fontFamily: '1942report'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _showExitDialog() async {
    return await showDialog(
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
  }
  @override
  Widget build(BuildContext context) {
    var roomItem = _gameManager.getItemInRoom('pharmaceutical');
    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await _showExitDialog();
        if (shouldExit) {
          MusicManager().playHomeMusic();
          PlayerKillingManager().stopKilling();
        }
        return shouldExit;
      },
      child: Scaffold(
        body: Stack(
          children: [
            /// BACKGROUND IMAGE
            SizedBox.expand(
              child: Image.asset(
                "assets/pharamceuticals.jpeg",
                fit: BoxFit.cover,
              ),
            ),

            /// MAP BUTTON
            Positioned(
              top: 20,
              left: 20,
              child: GestureDetector(
                onTap: _openMap,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.map,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
            // ITEM IN CENTER (if exists)
            if (roomItem != null)
              Center(
                child: RoomItemWidget(
                  item: roomItem,
                  onTap: _handleItemTap,
                ),
              ),

// EVIDENCE COUNTER (Top Right)
//             Positioned(
//               top: 80,
//               right: 20,
//               child: EvidenceCounter(
//                 currentEvidence: _gameManager.evidenceCount,
//                 maxEvidence: _gameManager.maxEvidence,
//               ),
//             ),
            /// PLAYER ICONS OVERLAY (Top Left)
            PlayerIconsOverlay(players: killingManager.players),

            /// PLAYER INFO BOX (Bottom Left)
            Positioned(
              bottom: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _userManager.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: '1942report',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.search,
                          color: Colors.amber,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Task: ${_gameManager.evidenceCount}',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontFamily: '1942report',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}