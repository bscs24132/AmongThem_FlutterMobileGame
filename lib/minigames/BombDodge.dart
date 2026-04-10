import 'package:flutter/material.dart';
import 'dart:math';
//import 'minigame_responsive_frame.dart';

void main() {
  runApp(const BombDodgeGame());
}

class BombDodgeGame extends StatelessWidget {
  const BombDodgeGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bomb Dodge',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF0a0a1a),
      ),
      home: const BombDodgeScreen(),
    );
  }
}

class BombDodgeScreen extends StatefulWidget {
  const BombDodgeScreen({Key? key}) : super(key: key);

  @override
  State<BombDodgeScreen> createState() => _BombDodgeScreenState();
}

class _BombDodgeScreenState extends State<BombDodgeScreen> {
  List<Bomb> bombs = [];
  List<Offset> drawnPath = [];
  bool gameCompleted = false;
  bool isDrawing = false;
  final Random random = Random();

  // Play area dimensions - optimized for landscape phones
  final double playAreaWidth = 500;
  final double playAreaHeight = 280;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final bombCount = 5 + random.nextInt(3); // 5 to 7 bombs
    bombs.clear();
    drawnPath.clear();

    for (int i = 0; i < bombCount; i++) {
      bool validPosition = false;
      int attempts = 0;
      double x = 0, y = 0;

      while (!validPosition && attempts < 50) {
        x = 25 + random.nextDouble() * (playAreaWidth - 50);
        y = 25 + random.nextDouble() * (playAreaHeight - 50);

        final startPoint = Offset(30, playAreaHeight / 2);
        final finishPoint = Offset(playAreaWidth - 30, playAreaHeight / 2);

        final distToStart = sqrt(pow(x - startPoint.dx, 2) + pow(y - startPoint.dy, 2));
        final distToFinish = sqrt(pow(x - finishPoint.dx, 2) + pow(y - finishPoint.dy, 2));

        bool tooCloseToOtherBomb = false;
        for (var bomb in bombs) {
          final distToBomb = sqrt(pow(x - bomb.x, 2) + pow(y - bomb.y, 2));
          if (distToBomb < 40) {
            tooCloseToOtherBomb = true;
            break;
          }
        }

        if (distToStart > 35 && distToFinish > 35 && !tooCloseToOtherBomb) {
          validPosition = true;
        }
        attempts++;
      }

      if (validPosition) {
        bombs.add(Bomb(x: x, y: y));
      }
    }
    gameCompleted = false;
    isDrawing = false;
  }

  bool _checkCollision(Offset point) {
    for (var bomb in bombs) {
      final distance = sqrt(pow(point.dx - bomb.x, 2) + pow(point.dy - bomb.y, 2));
      if (distance < 20) {
        return true;
      }
    }
    return false;
  }

  bool _isNearFinish(Offset point) {
    final finishPoint = Offset(playAreaWidth - 30, playAreaHeight / 2);
    final distance = sqrt(pow(point.dx - finishPoint.dx, 2) + pow(point.dy - finishPoint.dy, 2));
    return distance < 25;
  }

  @override
  Widget build(BuildContext context) {
    final startPoint = Offset(30, playAreaHeight / 2);
    final finishPoint = Offset(playAreaWidth - 30, playAreaHeight / 2);

    // LANDSCAPE MODE: Optimized for 800x450 design size
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'BOMB DODGE',
            style: TextStyle(
              color: Color(0xFFb8b8b8),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 14,
            ),
          ),
          backgroundColor: const Color(0xFF101830),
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
                const Color(0xFF0a0a1a),
                const Color(0xFF101830),
                const Color(0xFF082040),
              ],
            ),
          ),
          child: gameCompleted
              ? _buildCompletionScreen()
              : Row(
            children: [
              // Left side - Instructions (narrower)
              SizedBox(
                width: 140,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: _buildInstructions(),
                ),
              ),
              // Center - Play area
              Expanded(
                child: Center(
                  child: Container(
                    width: playAreaWidth,
                    height: playAreaHeight,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a2435),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF2a2a2a),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.7),
                          blurRadius: 15,
                          spreadRadius: 3,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: GestureDetector(
                      onPanStart: (details) {
                        final localPosition = details.localPosition;
                        final distToStart = sqrt(
                            pow(localPosition.dx - startPoint.dx, 2) +
                                pow(localPosition.dy - startPoint.dy, 2));

                        if (distToStart < 20) {
                          setState(() {
                            isDrawing = true;
                            drawnPath = [localPosition];
                          });
                        }
                      },
                      onPanUpdate: (details) {
                        if (!isDrawing) return;

                        final localPosition = details.localPosition;

                        if (localPosition.dx < 0 ||
                            localPosition.dx > playAreaWidth ||
                            localPosition.dy < 0 ||
                            localPosition.dy > playAreaHeight) {
                          return;
                        }

                        if (_checkCollision(localPosition)) {
                          setState(() {
                            _initializeGame();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bomb hit! Restarting...'),
                              duration: Duration(milliseconds: 800),
                              backgroundColor: Color(0xFF8B0000),
                            ),
                          );
                          return;
                        }

                        setState(() {
                          drawnPath.add(localPosition);
                        });

                        if (_isNearFinish(localPosition)) {
                          setState(() {
                            gameCompleted = true;
                          });
                        }
                      },
                      onPanEnd: (details) {
                        setState(() {
                          isDrawing = false;
                        });
                      },
                      child: CustomPaint(
                        size: Size(playAreaWidth, playAreaHeight),
                        painter: BombDodgePainter(
                          bombs: bombs,
                          drawnPath: drawnPath,
                          startPoint: startPoint,
                          finishPoint: finishPoint,
                        ),
                      ),
                    ),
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
        color: const Color(0xFF1a2435).withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF2a2a2a),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'DRAW SAFE PATH',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFFb8b8b8),
              letterSpacing: 1.0,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Blue → Green\nAvoid maroon bombs',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFFb8b8b8),
              height: 1.3,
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
            Icons.security,
            color: Color(0xFF006400),
            size: 60,
          ),
          const SizedBox(height: 16),
          const Text(
            'PATH SECURED',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF006400),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Successfully navigated the danger zone',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFFb8b8b8),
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

class Bomb {
  final double x;
  final double y;

  Bomb({required this.x, required this.y});
}

class BombDodgePainter extends CustomPainter {
  final List<Bomb> bombs;
  final List<Offset> drawnPath;
  final Offset startPoint;
  final Offset finishPoint;

  BombDodgePainter({
    required this.bombs,
    required this.drawnPath,
    required this.startPoint,
    required this.finishPoint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw bombs with dark maroon color
    for (var bomb in bombs) {
      final glowPaint = Paint()
        ..color = Color(0xFF600000).withOpacity(0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(bomb.x, bomb.y), 22, glowPaint);

      final bombPaint = Paint()
        ..color = Color(0xFF800000)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(bomb.x, bomb.y), 15, bombPaint);

      final highlightPaint = Paint()
        ..color = Color(0xFF700000)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(bomb.x - 3, bomb.y - 3), 5, highlightPaint);
    }

    // Draw start point
    final startPaint = Paint()
      ..color = Color(0xFF0D47A1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(startPoint, 18, startPaint);

    final startText = TextPainter(
      text: TextSpan(
        text: 'START',
        style: TextStyle(
            color: Color(0xFFb8b8b8),
            fontSize: 8,
            fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    );
    startText.layout();
    startText.paint(canvas, Offset(startPoint.dx - 12, startPoint.dy - 4));

    // Draw finish point
    final finishPaint = Paint()
      ..color = Color(0xFF1B5E20)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(finishPoint, 18, finishPaint);

    final finishText = TextPainter(
      text: TextSpan(
        text: 'FINISH',
        style: TextStyle(
            color: Color(0xFFb8b8b8),
            fontSize: 8,
            fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    );
    finishText.layout();
    finishText.paint(canvas, Offset(finishPoint.dx - 13, finishPoint.dy - 4));

    // Draw the path
    if (drawnPath.isNotEmpty) {
      final pathPaint = Paint()
        ..color = Color(0xFF8B8000)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      for (int i = 1; i < drawnPath.length; i++) {
        canvas.drawLine(drawnPath[i - 1], drawnPath[i], pathPaint);
      }

      final dotPaint = Paint()
        ..color = Color(0xFFB8860B)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(drawnPath.last, 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}