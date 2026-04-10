// lib/main.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Screens/Home_Screen.dart';
import 'Screens/game_manager.dart';
import 'minigames/BombDodge.dart';
import 'minigames/FileTransfer.dart';
import 'minigames/FlaskFill.dart';
import 'minigames/GermTap.dart';
import 'minigames/LitterCleanup.dart';
import 'minigames/MedicineSort.dart';
import 'minigames/NumberKeypad.dart';
import 'minigames/WireConnection.dart';
import 'minigames/WoundDressing.dart';
import 'minigames/XRayScan.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize game and distribute items randomly
  GameManager().distributeItemsRandomly();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
    overlays: [],
  );

  runApp(const MyGame());
}

class MyGame extends StatelessWidget {
  const MyGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const HomeScreen(),

      // UPDATED ROUTES WITH YOUR ACTUAL MINIGAMES
      routes: {
        '/minigame_1': (context) => BombDodgeScreen(),
        '/minigame_2': (context) => FileTransferScreen(),
        '/minigame_3': (context) => FlaskFillScreen(),
        '/minigame_4': (context) => GermTapScreen(),
        '/minigame_5': (context) => LitterCleanupScreen(),
        '/minigame_6': (context) => MedicineSortScreen(),
        '/minigame_7': (context) => NumberSequenceScreen(),
        '/minigame_8': (context) => ColorConnectionScreen(),
        '/minigame_9': (context) => WoundDressingScreen(),
        '/minigame_10': (context) => XRayScanScreen(),
      },
    );
  }
}