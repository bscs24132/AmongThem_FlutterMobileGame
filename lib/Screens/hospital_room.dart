// lib/Screens/hospital_room.dart

import 'game_item.dart';

class HospitalRoom {
  final String id;
  final String name;
  GameItem? item;

  HospitalRoom({
    required this.id,
    required this.name,
    this.item,
  });

  bool hasItem() => item != null;
  bool isItemCompleted() => item?.isCompleted ?? false;
}