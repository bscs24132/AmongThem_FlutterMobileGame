import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const ColorConnectionGame());
}

class ColorConnectionGame extends StatelessWidget {
  const ColorConnectionGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Connection',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const ColorConnectionScreen(),
    );
  }
}

class ColorConnectionScreen extends StatefulWidget {
  const ColorConnectionScreen({Key? key}) : super(key: key);

  @override
  State<ColorConnectionScreen> createState() => _ColorConnectionScreenState();
}

class _ColorConnectionScreenState extends State<ColorConnectionScreen> {
  final List<Color> colorOptions = [
    Color(0xFF8B0000), // Dark Red
    Color(0xFF2F4F4F), // Dark Slate Gray
    Color(0xFF8B4513), // Saddle Brown
    Color(0xFF4B0082), // Indigo
  ];

  final GlobalKey _gameAreaKey = GlobalKey();
  List<GlobalKey> leftKeys = [];
  List<GlobalKey> rightKeys = [];

  List<Color> leftColors = [];
  List<Color> rightColors = [];
  Map<Color, Color?> connections = {};
  Color? selectedLeftColor;
  bool gameCompleted = false;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    leftColors = List.from(colorOptions);
    rightColors = List.from(colorOptions);

    leftColors.shuffle(Random());
    rightColors.shuffle(Random());

    leftKeys = List.generate(colorOptions.length, (_) => GlobalKey());
    rightKeys = List.generate(colorOptions.length, (_) => GlobalKey());

    connections.clear();
    for (var color in colorOptions) {
      connections[color] = null;
    }

    selectedLeftColor = null;
    gameCompleted = false;
  }

  void _handleLeftColorTap(Color color) {
    if (gameCompleted) return;

    setState(() {
      if (selectedLeftColor == color) {
        selectedLeftColor = null;
      } else {
        selectedLeftColor = color;
      }
    });
  }

  void _handleRightColorTap(Color color) {
    if (gameCompleted || selectedLeftColor == null) return;

    if (selectedLeftColor == color) {
      setState(() {
        connections[selectedLeftColor!] = color;
        selectedLeftColor = null;

        if (connections.values.every((v) => v != null)) {
          gameCompleted = true;
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wrong color! Connect matching colors only.'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool _isColorConnected(Color color, bool isLeft) {
    if (isLeft) {
      return connections[color] != null;
    } else {
      return connections.values.contains(color);
    }
  }

  @override
  Widget build(BuildContext context) {
    // LANDSCAPE MODE: Optimized for 800x450
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'COLOR CONNECTION',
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
                      _buildStatusDisplay(),
                    ],
                  ),
                ),
              ),
              // Right side - Connection area
              Expanded(
                child: Stack(
                  key: _gameAreaKey,
                  children: [
                    CustomPaint(
                      painter: ColorConnectionPainter(
                        connections: connections,
                        leftColors: leftColors,
                        rightColors: rightColors,
                        leftKeys: leftKeys,
                        rightKeys: rightKeys,
                        gameAreaKey: _gameAreaKey,
                      ),
                      size: Size.infinite,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceEvenly,
                              children: List.generate(
                                  leftColors.length, (index) {
                                final color = leftColors[index];
                                final isSelected =
                                    selectedLeftColor == color;
                                final isConnected =
                                _isColorConnected(color, true);

                                return GestureDetector(
                                  key: leftKeys[index],
                                  onTap: isConnected
                                      ? null
                                      : () => _handleLeftColorTap(color),
                                  child: Container(
                                    width: 80,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius:
                                      BorderRadius.circular(7),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.transparent,
                                        width: 2.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: color.withOpacity(0.6),
                                          blurRadius:
                                          isSelected ? 16 : 8,
                                          spreadRadius:
                                          isSelected ? 2.5 : 1,
                                        ),
                                        BoxShadow(
                                          color: Colors.black
                                              .withOpacity(0.4),
                                          blurRadius: 4,
                                          offset: Offset(2, 2),
                                        ),
                                      ],
                                    ),
                                    child: isConnected
                                        ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 28,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black
                                              .withOpacity(0.8),
                                          blurRadius: 3,
                                          offset: Offset(1, 1),
                                        ),
                                      ],
                                    )
                                        : null,
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(width: 70),
                          Expanded(
                            child: Column(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceEvenly,
                              children: List.generate(
                                  rightColors.length, (index) {
                                final color = rightColors[index];
                                final isConnected =
                                _isColorConnected(color, false);

                                return GestureDetector(
                                  key: rightKeys[index],
                                  onTap: isConnected
                                      ? null
                                      : () =>
                                      _handleRightColorTap(color),
                                  child: Container(
                                    width: 80,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius:
                                      BorderRadius.circular(7),
                                      boxShadow: [
                                        BoxShadow(
                                          color: color.withOpacity(0.6),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                        BoxShadow(
                                          color: Colors.black
                                              .withOpacity(0.4),
                                          blurRadius: 4,
                                          offset: Offset(2, 2),
                                        ),
                                      ],
                                    ),
                                    child: isConnected
                                        ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 28,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black
                                              .withOpacity(0.8),
                                          blurRadius: 3,
                                          offset: Offset(1, 1),
                                        ),
                                      ],
                                    )
                                        : null,
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF2d4059).withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFe6e6e6).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Text(
        'Connect matching colors.\n\nTap left, then tap right match.',
        style: TextStyle(
          color: Color(0xFFe6e6e6),
          fontSize: 10,
          fontWeight: FontWeight.w500,
          height: 1.3,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildStatusDisplay() {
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
        selectedLeftColor != null
            ? '>> SELECT\nMATCH <<'
            : '>> SELECT\nLEFT <<',
        style: TextStyle(
          color: Color(0xFFe6e6e6),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          fontFamily: 'Courier',
          letterSpacing: 0.8,
          height: 1.2,
        ),
        textAlign: TextAlign.center,
      ),
    );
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
            'CONNECTIONS COMPLETE!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00ff00),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'All wires connected successfully',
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

class ColorConnectionPainter extends CustomPainter {
  final Map<Color, Color?> connections;
  final List<Color> leftColors;
  final List<Color> rightColors;
  final List<GlobalKey> leftKeys;
  final List<GlobalKey> rightKeys;
  final GlobalKey gameAreaKey;

  ColorConnectionPainter({
    required this.connections,
    required this.leftColors,
    required this.rightColors,
    required this.leftKeys,
    required this.rightKeys,
    required this.gameAreaKey,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gameAreaBox =
    gameAreaKey.currentContext?.findRenderObject() as RenderBox?;
    if (gameAreaBox == null) return;

    connections.forEach((leftColor, rightColor) {
      if (rightColor != null) {
        final leftIndex = leftColors.indexOf(leftColor);
        final rightIndex = rightColors.indexOf(rightColor);

        if (leftIndex != -1 && rightIndex != -1) {
          final leftBox =
          leftKeys[leftIndex].currentContext?.findRenderObject()
          as RenderBox?;
          final rightBox =
          rightKeys[rightIndex].currentContext?.findRenderObject()
          as RenderBox?;

          if (leftBox != null && rightBox != null) {
            final leftPos = leftBox.localToGlobal(Offset.zero);
            final rightPos = rightBox.localToGlobal(Offset.zero);
            final gameAreaPos = gameAreaBox.localToGlobal(Offset.zero);

            final leftCenter = Offset(
              leftPos.dx - gameAreaPos.dx + leftBox.size.width,
              leftPos.dy - gameAreaPos.dy + leftBox.size.height / 2,
            );
            final rightCenter = Offset(
              rightPos.dx - gameAreaPos.dx,
              rightPos.dy - gameAreaPos.dy + rightBox.size.height / 2,
            );

            final paint = Paint()
              ..color = leftColor
              ..strokeWidth = 7
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round;

            final glowPaint = Paint()
              ..color = leftColor.withOpacity(0.4)
              ..strokeWidth = 14
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5);

            final path = Path()
              ..moveTo(leftCenter.dx, leftCenter.dy)
              ..cubicTo(
                leftCenter.dx + (rightCenter.dx - leftCenter.dx) * 0.5,
                leftCenter.dy,
                leftCenter.dx + (rightCenter.dx - leftCenter.dx) * 0.5,
                rightCenter.dy,
                rightCenter.dx,
                rightCenter.dy,
              );

            canvas.drawPath(path, glowPaint);
            canvas.drawPath(path, paint);
          }
        }
      }
    });
  }

  @override
  bool shouldRepaint(covariant ColorConnectionPainter oldDelegate) => true;
}