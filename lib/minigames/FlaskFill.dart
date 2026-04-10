import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const FlaskFillGame());
}

class FlaskFillGame extends StatelessWidget {
  const FlaskFillGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flask Fill',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const FlaskFillScreen(),
    );
  }
}

class FlaskFillScreen extends StatefulWidget {
  const FlaskFillScreen({Key? key}) : super(key: key);

  @override
  State<FlaskFillScreen> createState() => _FlaskFillScreenState();
}

class _FlaskFillScreenState extends State<FlaskFillScreen> {
  List<double> flaskLevels = [0.0, 0.0, 0.0];
  bool gameCompleted = false;
  final Random random = Random();

  void _fillFlask(int index) {
    if (gameCompleted) return;

    setState(() {
      // Increase flask level by random amount (0.15 to 0.35)
      double increment = 0.15 + random.nextDouble() * 0.2;
      flaskLevels[index] += increment;

      // Cap at 1.0 (100%)
      if (flaskLevels[index] > 1.0) {
        flaskLevels[index] = 1.0;
      }

      // Check if all flasks are at the same level (within small tolerance)
      _checkWinCondition();
    });
  }

  void _checkWinCondition() {
    if (flaskLevels.every((level) => level > 0)) {
      double maxDiff = 0.0;
      for (int i = 0; i < flaskLevels.length - 1; i++) {
        for (int j = i + 1; j < flaskLevels.length; j++) {
          double diff = (flaskLevels[i] - flaskLevels[j]).abs();
          if (diff > maxDiff) {
            maxDiff = diff;
          }
        }
      }

      // If all flasks are within 5% of each other, win!
      if (maxDiff < 0.05) {
        gameCompleted = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // LANDSCAPE MODE: Optimized for 800x450
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'FLASK FILL',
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
                  child: _buildInstructions(),
                ),
              ),
              // Right side - Flasks
              Expanded(
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(3, (index) {
                      return GestureDetector(
                        onTap: () => _fillFlask(index),
                        child: _buildFlask(index),
                      );
                    }),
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
            'TAP TO FILL FLASKS',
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
            'Fill all three to same level',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFFe6e6e6),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlask(int index) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 160,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF4a4a4a), width: 3),
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF2d4059),
          ),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Liquid fill - PURPLE
              Container(
                height: 160 * flaskLevels[index],
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF8A2BE2).withOpacity(0.8),
                      const Color(0xFF4B0082),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(5),
                    bottomRight: Radius.circular(5),
                  ),
                ),
              ),
              // Flask measurement markings
              ..._buildMeasurementMarkings(),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${(flaskLevels[index] * 100).toInt()}%',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFFe6e6e6),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildMeasurementMarkings() {
    List<Widget> markings = [];
    for (int i = 1; i <= 4; i++) {
      double position = i * 0.2;
      markings.add(
        Positioned(
          left: 0,
          right: 0,
          bottom: 160 * position,
          child: Container(
            height: 1,
            color: const Color(0xFF4a4a4a).withOpacity(0.5),
            margin: const EdgeInsets.symmetric(horizontal: 6),
          ),
        ),
      );
    }
    return markings;
  }

  Widget _buildCompletionScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle,
            color: Color(0xFF00ff00),
            size: 60,
          ),
          const SizedBox(height: 16),
          const Text(
            'EXPERIMENT COMPLETE!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00ff00),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'All flasks calibrated to equal levels',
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