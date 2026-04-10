import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const GermTapGame());
}

class GermTapGame extends StatelessWidget {
  const GermTapGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Germ Tap',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const GermTapScreen(),
    );
  }
}

class GermTapScreen extends StatefulWidget {
  const GermTapScreen({Key? key}) : super(key: key);

  @override
  State<GermTapScreen> createState() => _GermTapScreenState();
}

class _GermTapScreenState extends State<GermTapScreen> {
  List<Germ> germs = [];
  bool gameCompleted = false;
  final Random random = Random();

  // Tray dimensions - optimized for landscape
  final double trayWidth = 420;
  final double trayHeight = 260;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final germCount = 5 + random.nextInt(5); // 5 to 9 germs
    germs.clear();

    for (int i = 0; i < germCount; i++) {
      bool validPosition = false;
      double x = 0, y = 0;
      int attempts = 0;

      while (!validPosition && attempts < 50) {
        x = 30 + random.nextDouble() * (trayWidth - 60);
        y = 30 + random.nextDouble() * (trayHeight - 60);

        validPosition = true;
        for (var germ in germs) {
          final distance = sqrt(pow(x - germ.x, 2) + pow(y - germ.y, 2));
          if (distance < 50) {
            validPosition = false;
            break;
          }
        }
        attempts++;
      }

      if (validPosition) {
        germs.add(Germ(id: i, x: x, y: y));
      }
    }
    gameCompleted = false;
  }

  void _tapGerm(int id) {
    setState(() {
      germs.removeWhere((germ) => germ.id == id);
      if (germs.isEmpty) {
        gameCompleted = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // LANDSCAPE MODE: Optimized for 800x450
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'GERM ELIMINATION',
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
                      const SizedBox(height: 16),
                      Text(
                        'Germs left:\n${germs.length}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFe6e6e6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              // Right side - Tray with germs
              Expanded(
                child: Center(
                  child: Container(
                    width: trayWidth,
                    height: trayHeight,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4a4a4a),
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF5a5a5a),
                          const Color(0xFF3a3a3a),
                          const Color(0xFF2a2a2a),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.6),
                          blurRadius: 12,
                          spreadRadius: 2,
                          offset: const Offset(3, 3),
                        ),
                        BoxShadow(
                          color: Colors.white.withOpacity(0.1),
                          blurRadius: 8,
                          spreadRadius: 1,
                          offset: const Offset(-2, -2),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFF6a6a6a),
                        width: 2,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Tray inner bevel
                        Positioned(
                          top: 3,
                          left: 3,
                          right: 3,
                          bottom: 3,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: Colors.black.withOpacity(0.3),
                                width: 1,
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.black.withOpacity(0.2),
                                  Colors.transparent,
                                  Colors.white.withOpacity(0.05),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Tray bottom surface
                        Positioned(
                          top: 8,
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1a1a1a),
                              borderRadius: BorderRadius.circular(9),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  const Color(0xFF2a2a2a),
                                  const Color(0xFF1a1a1a),
                                  const Color(0xFF0a0a0a),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Germs on the tray surface
                        ...germs.map((germ) {
                          return Positioned(
                            left: germ.x - 20,
                            top: germ.y - 20,
                            child: GestureDetector(
                              onTap: () => _tapGerm(germ.id),
                              child: _buildGermBlob(),
                            ),
                          );
                        }).toList(),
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

  Widget _buildGermBlob() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.green.shade400,
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment.topLeft,
          colors: [
            Colors.green.shade300,
            Colors.green.shade600,
            Colors.green.shade800,
          ],
          stops: const [0.1, 0.6, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade800.withOpacity(0.8),
            blurRadius: 8,
            spreadRadius: 1.5,
            offset: const Offset(2, 2),
          ),
          BoxShadow(
            color: Colors.green.shade200.withOpacity(0.4),
            blurRadius: 6,
            spreadRadius: 1,
            offset: const Offset(-1, -1),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 5,
            spreadRadius: 1,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Blob texture
          Positioned(
            top: 7,
            left: 7,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.green.shade200.withOpacity(0.4),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            right: 7,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.green.shade200.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Smaller spikes
          ..._buildSpikes(),
        ],
      ),
    );
  }

  List<Widget> _buildSpikes() {
    const int spikeCount = 8;
    final double centerX = 20;
    final double centerY = 20;
    final double radius = 13;

    List<Widget> spikes = [];

    for (int i = 0; i < spikeCount; i++) {
      final double angle = 2 * pi * i / spikeCount;
      final double spikeX = centerX + radius * cos(angle);
      final double spikeY = centerY + radius * sin(angle);

      spikes.add(
        Positioned(
          left: spikeX - 2.5,
          top: spikeY - 2.5,
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 2,
                  offset: const Offset(1, 1),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return spikes;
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
            'ELIMINATE ALL GERMS',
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
            'Tap each green germ',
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

  Widget _buildCompletionScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.clean_hands,
            color: Color(0xFF00ff00),
            size: 60,
          ),
          const SizedBox(height: 16),
          const Text(
            'TRAY SANITIZED',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00ff00),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'All contaminants eliminated',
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

class Germ {
  final int id;
  final double x;
  final double y;

  Germ({required this.id, required this.x, required this.y});
}