// File: lib/player_killing_manager.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class PlayerKillingManager {
  // Singleton
  static final PlayerKillingManager _instance = PlayerKillingManager._internal();
  factory PlayerKillingManager() => _instance;
  PlayerKillingManager._internal() {
    _initializePlayers();
  }

  List<PlayerStatus> players = [];
  Timer? killingTimer;
  final Random random = Random();
  bool _isPaused = false;

  // Kill sound player (plays on top of music)
  final AudioPlayer _killPlayer = AudioPlayer();

  Function(String)? onPlayerKilled;
  VoidCallback? onGameOver;

  void _initializePlayers() {
    players.clear();
    for (int i = 0; i < 7; i++) {
      players.add(PlayerStatus(
        id: i,
        name: 'Player ${i + 1}',
        isAlive: true,
        imagePath: 'assets/p${i + 1}.jpeg',
      ));
    }
  }

  void setCallbacks({
    required Function(String) onPlayerKilled,
    required VoidCallback onGameOver,
  }) {
    this.onPlayerKilled = onPlayerKilled;
    this.onGameOver = onGameOver;
  }

  void startKilling() {
    if (killingTimer?.isActive ?? false) return;
    _isPaused = false;

    killingTimer = Timer.periodic(const Duration(seconds: 11), (_) {
      _killRandomPlayer();
    });
  }

  void _killRandomPlayer() async {
    if (_isPaused) return;
    final alive = players.where((p) => p.isAlive).toList();

    if (alive.length <= 1) {
      killingTimer?.cancel();
      killingTimer = null;
      onGameOver?.call();
      return;
    }

    final victim = alive[random.nextInt(alive.length)];

    // STEP 1: Kill the player visually FIRST
    players[victim.id].isAlive = false;

    // STEP 2: Trigger UI updates immediately (cross appears)
    onPlayerKilled?.call(victim.name);

    // STEP 3: Wait a tiny bit so player sees the cross → then play scary sound
    await Future.delayed(const Duration(milliseconds: 300)); // ← perfect delay

    // STEP 4: Now play the kill sound
    try {
      await _killPlayer.stop();
      await _killPlayer.setAsset('assets/kill_sound.mp3');
      await _killPlayer.setVolume(0.6);
      await _killPlayer.play();
    } catch (e) {
      print('Kill sound error: $e');
    }

    // Final check for game over
    if (players.where((p) => p.isAlive).length <= 1) {
      Future.delayed(const Duration(milliseconds: 800), () {
        onGameOver?.call();
      });
    }
  }

  void stopKilling() {
    killingTimer?.cancel();
    killingTimer = null;
    _isPaused = false;
  }

  void pauseKilling() {
    if (_isPaused) return;
    _isPaused = true;
    killingTimer?.cancel();
    killingTimer = null;
  }

  void resumeKilling() {
    if (!_isPaused) return;
    _isPaused = false;
    if (players.where((p) => p.isAlive).length > 1) {
      startKilling();
    } else {
      onGameOver?.call();
    }
  }

  void reset() {
    stopKilling();
    _initializePlayers();
    onPlayerKilled = null;
    onGameOver = null;
    _isPaused = false;
  }

  void dispose() {
    stopKilling();
    _killPlayer.dispose();
  }
}

// ────────────────────────────── UI CLASSES ──────────────────────────────

class PlayerStatus {
  final int id;
  final String name;
  bool isAlive;
  final String imagePath;

  PlayerStatus({
    required this.id,
    required this.name,
    required this.isAlive,
    required this.imagePath,
  });
}

class PlayerIconsOverlay extends StatelessWidget {
  final List<PlayerStatus> players;
  final bool verticalColumn;

  const PlayerIconsOverlay({Key? key, required this.players, this.verticalColumn = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: verticalColumn ? 20 : 10,
      left: verticalColumn ? 20 : 80,
      child: Container(
        padding: verticalColumn
            ? const EdgeInsets.symmetric(vertical: 6, horizontal: 8)
            : const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: verticalColumn
            ? SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: players
                      .map(
                        (player) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: _PlayerIcon(player: player, size: 40),
                        ),
                      )
                      .toList(),
                ),
              )
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: players.map((player) => _PlayerIcon(player: player)).toList(),
              ),
      ),
    );
  }
}

class _PlayerIcon extends StatelessWidget {
  final PlayerStatus player;
  final double size;

  const _PlayerIcon({required this.player, this.size = 50});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: player.isAlive ? Colors.grey : const Color(0xFF800000),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              player.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.black,
                child: Center(
                  child: Text(
                    'P${player.id + 1}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!player.isAlive)
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.close, color: const Color(0xFF800000), size: size * 0.8),
          ),
      ],
    );
  }
}