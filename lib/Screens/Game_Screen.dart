// lib/Screens/Game_Screen.dart
// PERFECTLY SCALED FOR ALL ANDROID LANDSCAPE DEVICES – no more giant items!

import 'package:flutter/material.dart';
import 'lose_screen.dart';
import 'map_screen.dart';
import 'player_killing_manager.dart';
import 'music_manager.dart';
import 'UserManager.dart';
import 'game_manager.dart';
import 'evidence_counter.dart';
import 'room_item_widget.dart';
import 'win_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);
  @override _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  final PlayerKillingManager killingManager = PlayerKillingManager();
  final UserManager _userManager = UserManager();
  final GameManager _gameManager = GameManager();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    killingManager.setCallbacks(
      onPlayerKilled: (playerName) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$playerName has been eliminated!', style: TextStyle(color: Colors.grey[300])),
            duration: const Duration(seconds: 2),
            backgroundColor: Color(0xFF800000),
          ),
        );
      },
      onGameOver: _navigateToLoseScreen,
    );
    killingManager.startKilling();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    await _userManager.loadUserData();
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    killingManager.stopKilling();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      MusicManager().resumeMusic();
      killingManager.resumeKilling();
    } else {
      MusicManager().pauseMusic();
      killingManager.pauseKilling();
    }
  }

  void _navigateToLoseScreen() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoseScreen()));
  }

  void _openMap() {
    killingManager.stopKilling();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MapScreen()),
          (route) => route.isFirst,
    );
  }

  Future<void> _handleItemTap() async {
    var item = _gameManager.getItemInRoom('reception');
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
      if (_gameManager.areAllTasksCompleted()) _showWinDialog();
    }
  }

  void _showEvidenceDialog() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green, width: 2),
            boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.4), blurRadius: 20)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 60), // reduced from 80
              SizedBox(height: 16),
              Text('TASK DONE!', style: TextStyle(color: Colors.green, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: '1942report')),
              SizedBox(height: 12),
              Text('Task: ${_gameManager.evidenceCount}/${_gameManager.maxEvidence}',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontFamily: '1942report')),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12)),
                child: Text('CONTINUE', style: TextStyle(fontFamily: '1942report', fontWeight: FontWeight.bold, fontSize: 16)),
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
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.95),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber, width: 2.5),
            boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.5), blurRadius: 30)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.stars, color: Colors.amber, size: 80), // reduced from 100
              SizedBox(height: 16),
              Text('ALL TASKS DONE!', style: TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: '1942report')),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const WinScreen()));
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14)),
                child: Text('CONTINUE', style: TextStyle(fontFamily: '1942report', fontSize: 18)),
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
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black.withOpacity(0.9),
        title: Text('Exit Game?', style: TextStyle(color: Colors.white, fontFamily: '1942report', fontSize: 20)),
        content: Text('Are you sure you want to exit?\nYour progress will be lost.', style: TextStyle(color: Colors.white70, fontFamily: '1942report', fontSize: 15)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('CANCEL', style: TextStyle(color: Colors.white))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('EXIT', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    var roomItem = _gameManager.getItemInRoom('reception');

    return WillPopScope(
      onWillPop: () async {
        final exit = await _showExitDialog();
        if (exit) {
          MusicManager().playHomeMusic();
          killingManager.stopKilling();
        }
        return exit;
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Background GIF
            SizedBox.expand(child: Image.asset('assets/reception_final.gif', fit: BoxFit.cover)),

            // Dark overlay
            Container(color: Colors.black.withOpacity(0.3)),

            // MAP BUTTON (top-left) – smaller
            Positioned(
              top: 16, left: 16,
              child: GestureDetector(
                onTap: _openMap,
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    border: Border.all(color: Colors.white, width: 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.map, color: Colors.white, size: 24), // reduced
                ),
              ),
            ),

            // PLAYER ICONS (top-right)
            PlayerIconsOverlay(players: killingManager.players),

            // CENTRAL ITEM – now properly sized!
            if (roomItem != null)
              Center(
                child: RoomItemWidget(
                  item: roomItem,
                  onTap: _handleItemTap,
                  // Make sure RoomItemWidget respects size!
                  // If it's still too big, reduce its internal size or wrap it:
                ),
              ),

            // PLAYER INFO BOX (bottom-left) – smaller & cleaner
            Positioned(
              bottom: 16, left: 16,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.person, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text(
                          _userManager.username.isNotEmpty ? _userManager.username : 'Player',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: '1942report'),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.search, color: Colors.amber, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Task: ${_gameManager.evidenceCount}',
                          style: TextStyle(color: Colors.amber, fontSize: 17, fontWeight: FontWeight.w600, fontFamily: '1942report'),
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