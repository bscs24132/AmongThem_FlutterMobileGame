// lib/Screens/game_manager.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'game_item.dart';
import 'hospital_room.dart';

class GameManager {
  static final GameManager _instance = GameManager._internal();
  factory GameManager() => _instance;
  GameManager._internal();

  int evidenceCount = 0;
  final int maxEvidence = 7;

  List<HospitalRoom> rooms = [];
  List<GameItem> allItems = [];

  // All 10 possible items (hospital-themed minigames)
  void initializeItems() {
    allItems = [
      GameItem(
        id: 'item_1',
        name: 'Bomb Detector',
        icon: Icons.gps_fixed,
        minigameRoute: '/minigame_1', // BombDodge
      ),
      GameItem(
        id: 'item_2',
        name: 'File Server',
        icon: Icons.storage,
        minigameRoute: '/minigame_2', // FileTransfer
      ),
      GameItem(
        id: 'item_3',
        name: 'Chemical Flask',
        icon: Icons.science,
        minigameRoute: '/minigame_3', // FlaskFill
      ),
      GameItem(
        id: 'item_4',
        name: 'Petri Dish',
        icon: Icons.biotech,
        minigameRoute: '/minigame_4', // GermTap
      ),
      GameItem(
        id: 'item_5',
        name: 'Trash Bin',
        icon: Icons.delete,
        minigameRoute: '/minigame_5', // LitterCleanup
      ),
      GameItem(
        id: 'item_6',
        name: 'Medicine Cabinet',
        icon: Icons.medication,
        minigameRoute: '/minigame_6', // MedicineSort
      ),
      GameItem(
        id: 'item_7',
        name: 'Security Keypad',
        icon: Icons.dialpad,
        minigameRoute: '/minigame_7', // NumberKeypad
      ),
      GameItem(
        id: 'item_8',
        name: 'Wire Panel',
        icon: Icons.cable,
        minigameRoute: '/minigame_8', // WireConnection
      ),
      GameItem(
        id: 'item_9',
        name: 'First Aid Kit',
        icon: Icons.healing,
        minigameRoute: '/minigame_9', // WoundDressing
      ),
      GameItem(
        id: 'item_10',
        name: 'X-Ray Machine',
        icon: Icons.medical_services,
        minigameRoute: '/minigame_10', // XRayScan
      ),
    ];
  }

  // Exactly 7 rooms in the game
  void initializeRooms() {
    rooms = [
      HospitalRoom(id: 'reception', name: 'Reception'),
      HospitalRoom(id: 'cafeteria', name: 'Cafeteria'),
      HospitalRoom(id: 'morgue', name: 'Morgue'),
      HospitalRoom(id: 'patient', name: 'Patient Room'),
      HospitalRoom(id: 'pharmaceutical', name: 'Pharmaceutical'),
      HospitalRoom(id: 'mri', name: 'MRI Room'),
      HospitalRoom(id: 'operation', name: 'Operation Theatre'),
    ];
  }

  /// Assigns 7 unique random items to the 7 rooms
  void distributeItemsRandomly() {
    initializeItems();
    initializeRooms();

    // Clear previous assignments
    for (var room in rooms) {
      room.item = null;
    }

    // Shuffle all 10 items and pick first 7 to ensure uniqueness
    final List<GameItem> availableItems = List.from(allItems);
    availableItems.shuffle(Random());

    final List<GameItem> selectedItems = availableItems.sublist(0, 7);

    // Assign one unique item to each room
    for (int i = 0; i < rooms.length; i++) {
      rooms[i].item = selectedItems[i];
      rooms[i].item!.isCompleted = false; // Reset completion status
    }

    print('Items distributed: 7 unique minigames across ${rooms.length} rooms');
  }

  void completeMinigame(String itemId) {
    for (var room in rooms) {
      final item = room.item;
      if (item != null && item.id == itemId && !item.isCompleted) {
        item.isCompleted = true;
        addEvidence();
        print('Completed: ${item.name} - Task: $evidenceCount/$maxEvidence');
        return;
      }
    }
  }

  void addEvidence() {
    if (evidenceCount < maxEvidence) {
      evidenceCount++;
    }
  }

  void resetGame() {
    evidenceCount = 0;
    distributeItemsRandomly();
    print('Game reset - New unique minigames assigned');
  }

  GameItem? getItemInRoom(String roomId) {
    return rooms.firstWhereOrNull((room) => room.id == roomId)?.item;
  }

  HospitalRoom? getRoomById(String roomId) {
    return rooms.firstWhereOrNull((room) => room.id == roomId);
  }

  bool areAllTasksCompleted() => evidenceCount >= maxEvidence;

  double getCompletionPercentage() => evidenceCount / maxEvidence;
}

// Helper extension for cleaner null-safe find
extension IterableX<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}