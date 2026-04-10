import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const WoundDressingGame());
}

class WoundDressingGame extends StatelessWidget {
  const WoundDressingGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wound Dressing',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const WoundDressingScreen(),
    );
  }
}

class WoundDressingScreen extends StatefulWidget {
  const WoundDressingScreen({Key? key}) : super(key: key);

  @override
  State<WoundDressingScreen> createState() => _WoundDressingScreenState();
}

class _WoundDressingScreenState extends State<WoundDressingScreen> {
  List<Wound> wounds = [];
  bool gameCompleted = false;
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final woundCount = 3 + random.nextInt(2); // 3 or 4 wounds
    wounds.clear();

    // Define positions on the arm for wounds (adjusted for landscape)
    final positions = [
      const Offset(85, 50),   // Upper arm
      const Offset(100, 120),  // Mid arm
      const Offset(95, 190),  // Lower arm
      const Offset(80, 260),   // Wrist area
    ];

    for (int i = 0; i < woundCount; i++) {
      wounds.add(Wound(
        id: i,
        position: positions[i],
        isBandaged: false,
      ));
    }
    gameCompleted = false;
  }

  void _applyBandage(int id) {
    setState(() {
      final woundIndex = wounds.indexWhere((w) => w.id == id);
      if (woundIndex != -1) {
        wounds[woundIndex].isBandaged = true;

        // Check if all wounds are bandaged
        if (wounds.every((wound) => wound.isBandaged)) {
          gameCompleted = true;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // LANDSCAPE MODE: Optimized for 800x450
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'WOUND DRESSING',
            style: TextStyle(
              color: Color(0xFFe6e6e6),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 13,
            ),
          ),
          backgroundColor: const Color(0xFF16213e),
          elevation: 0,
          centerTitle: true,
          toolbarHeight: 36,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF1a1a2e),
                const Color(0xFF16213e),
                const Color(0xFF0f3460),
              ],
            ),
          ),
          child: gameCompleted
              ? _buildCompletionScreen()
              : Row(
            children: [
              // Left side - Instructions
              SizedBox(
                width: 120,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildInstructions(),
                      const SizedBox(height: 14),
                      _buildProgressCounter(),
                    ],
                  ),
                ),
              ),
              // Right side - Arm with wounds
              Expanded(
                child: Center(
                  child: Stack(
                    children: [
                      // Arm illustration
                      _buildArm(),

                      // Wounds
                      ...wounds.map((wound) {
                        return Positioned(
                          left: wound.position.dx,
                          top: wound.position.dy,
                          child: GestureDetector(
                            onTap: wound.isBandaged
                                ? null
                                : () => _applyBandage(wound.id),
                            child: wound.isBandaged
                                ? _buildBandage()
                                : _buildWound(),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2d4059).withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFe6e6e6).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'TREAT ALL WOUNDS',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFFe6e6e6),
              letterSpacing: 0.8,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tap to bandage',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFFe6e6e6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCounter() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0a0a0a),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: const Color(0xFF4a4a4a),
          width: 1.8,
        ),
      ),
      child: Text(
        'Treated:\n${wounds.where((w) => w.isBandaged).length}/${wounds.length}',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Color(0xFFe6e6e6),
          height: 1.2,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildArm() {
    return CustomPaint(
      size: const Size(220, 330),
      painter: ArmPainter(),
    );
  }

  Widget _buildWound() {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: const Color(0xFF8B0000),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B0000).withOpacity(0.6),
            blurRadius: 6,
            spreadRadius: 1.5,
          ),
        ],
        border: Border.all(
          color: const Color(0xFFA52A2A),
          width: 1.8,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.close,
          color: Color(0xFFe6e6e6),
          size: 18,
        ),
      ),
    );
  }

  Widget _buildBandage() {
    return Container(
      width: 48,
      height: 35,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5DC),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: const Color(0xFF8B7355),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 5,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Bandage cross pattern
          Positioned(
            top: 4,
            bottom: 4,
            left: 16,
            right: 16,
            child: Container(
              color: const Color(0xFF8B7355).withOpacity(0.3),
            ),
          ),
          Positioned(
            left: 4,
            right: 4,
            top: 11,
            bottom: 11,
            child: Container(
              color: const Color(0xFF8B7355).withOpacity(0.3),
            ),
          ),
          // Bandage adhesive ends
          Positioned(
            left: 0,
            top: 11,
            bottom: 11,
            child: Container(
              width: 6,
              decoration: BoxDecoration(
                color: const Color(0xFF8B7355).withOpacity(0.6),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(2),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 11,
            bottom: 11,
            child: Container(
              width: 6,
              decoration: BoxDecoration(
                color: const Color(0xFF8B7355).withOpacity(0.6),
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.medical_services,
            color: Color(0xFF00ff00),
            size: 60,
          ),
          const SizedBox(height: 16),
          const Text(
            'TREATMENT COMPLETE!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00ff00),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'All wounds successfully treated',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFFe6e6e6),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF006400),
              padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'CONTINUE',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Wound {
  final int id;
  final Offset position;
  bool isBandaged;

  Wound({
    required this.id,
    required this.position,
    required this.isBandaged,
  });
}

class ArmPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final skinPaint = Paint()
      ..color = const Color(0xFF8B7355)
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFF6B5B45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final musclePaint = Paint()
      ..color = const Color(0xFF7D6B4F)
      ..style = PaintingStyle.fill;

    // Draw arm shape - smooth forearm without elbow bulge
    final armPath = Path()
      ..moveTo(60, 22) // Shoulder area
      ..quadraticBezierTo(43, 70, 52, 150) // Upper arm curve
      ..quadraticBezierTo(56, 185, 65, 220) // Forearm begins
      ..quadraticBezierTo(73, 255, 82, 290) // Forearm tapers to wrist
      ..quadraticBezierTo(90, 310, 103, 318) // Hand/wrist
    // Other side of arm
      ..quadraticBezierTo(155, 310, 168, 290) // Other side of hand
      ..quadraticBezierTo(177, 255, 185, 220) // Other side forearm
      ..quadraticBezierTo(194, 185, 198, 150) // Other side upper arm transition
      ..quadraticBezierTo(207, 70, 172, 22) // Other side upper arm
      ..close();

    canvas.drawPath(armPath, skinPaint);
    canvas.drawPath(armPath, outlinePaint);

    // Add subtle muscle definition
    final musclePath = Path()
      ..moveTo(78, 57)
      ..quadraticBezierTo(73, 110, 78, 163)
      ..quadraticBezierTo(82, 207, 90, 246)
      ..quadraticBezierTo(100, 277, 112, 290)
    // Other side
      ..quadraticBezierTo(130, 277, 142, 246)
      ..quadraticBezierTo(150, 207, 155, 163)
      ..quadraticBezierTo(160, 110, 155, 57)
      ..close();

    canvas.drawPath(musclePath, musclePaint);

    // Add subtle wrist definition
    final wristPaint = Paint()
      ..color = const Color(0xFF6B5B45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    // Wrist lines
    canvas.drawLine(
      const Offset(86, 302),
      const Offset(103, 306),
      wristPaint,
    );
    canvas.drawLine(
      const Offset(90, 310),
      const Offset(107, 314),
      wristPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}