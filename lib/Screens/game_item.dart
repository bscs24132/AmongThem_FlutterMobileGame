// lib/Screens/game_item.dart

import 'package:flutter/material.dart';

class GameItem {
  final String id;
  final String name;
  final IconData icon;
  final String minigameRoute;
  bool isCompleted;

  GameItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.minigameRoute,
    this.isCompleted = false,
  });
}