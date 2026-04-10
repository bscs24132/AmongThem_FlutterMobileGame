import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const LitterCleanupGame());
}

class LitterCleanupGame extends StatelessWidget {
  const LitterCleanupGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Litter Cleanup',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const LitterCleanupScreen(),
    );
  }
}

class LitterCleanupScreen extends StatefulWidget {
  const LitterCleanupScreen({Key? key}) : super(key: key);

  @override
  State<LitterCleanupScreen> createState() => _LitterCleanupScreenState();
}

class _LitterCleanupScreenState extends State<LitterCleanupScreen> {
  List<LitterItem> litterItems = [];
  Offset trashCanPosition = const Offset(0, 0);
  bool gameCompleted = false;
  final Random random = Random();

  // Landscape dimensions - optimized
  final double screenWidth = 550.0;
  final double screenHeight = 320.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGame();
    });
  }

  void _initializeGame() {
    setState(() {
      litterItems.clear();

      // Place trash can at bottom right of screen
      trashCanPosition = Offset(screenWidth - 70, screenHeight - 70);

      final itemTypes = [
        LitterType.wrapper,
        LitterType.bottle,
        LitterType.can,
        LitterType.paper,
        LitterType.bag,
      ];

      // Generate 4-6 litter items in random positions
      final itemCount = 4 + random.nextInt(3);

      for (int i = 0; i < itemCount; i++) {
        double x = 30 + random.nextDouble() * (screenWidth - 160);
        double y = 30 + random.nextDouble() * (screenHeight - 120);

        litterItems.add(LitterItem(
          id: i,
          type: itemTypes[i % itemTypes.length],
          position: Offset(x, y),
          isInTrash: false,
        ));
      }

      gameCompleted = false;
    });
  }

  void _handleItemDropped(int id) {
    setState(() {
      final index = litterItems.indexWhere((item) => item.id == id);
      if (index == -1) {
        return;
      }

      litterItems[index].isInTrash = true;
      if (litterItems.every((item) => item.isInTrash)) {
        gameCompleted = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // LANDSCAPE MODE: Optimized for 800x450
    return Scaffold(
        backgroundColor: Colors.transparent,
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
              : Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: Row(
                  children: [
                    // Left side - Instructions
                    SizedBox(
                      width: 120,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: _buildInstructions(),
                      ),
                    ),
                    // Right side - Play area
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: screenWidth,
                          height: screenHeight,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Ground with dark green
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: GroundPainter(),
                                ),
                              ),

                              // Trash Can (bottom right)
                              if (trashCanPosition.dx > 0)
                                Positioned(
                                  left: trashCanPosition.dx - 25,
                                  top: trashCanPosition.dy - 50,
                                  child: DragTarget<int>(
                                    onWillAccept: (data) => data != null,
                                    onAccept: _handleItemDropped,
                                    builder: (context, candidateData, _) {
                                      final isHovering =
                                          candidateData.isNotEmpty;
                                      return AnimatedScale(
                                        duration: const Duration(
                                            milliseconds: 150),
                                        scale: isHovering ? 1.08 : 1.0,
                                        child: _buildTrashCan(
                                          isHighlighted: isHovering,
                                        ),
                                      );
                                    },
                                  ),
                                ),

                              // Litter Items
                              ...litterItems
                                  .where((item) => !item.isInTrash)
                                  .map((item) {
                                return Positioned(
                                  left: item.position.dx - 22,
                                  top: item.position.dy - 22,
                                  child: Draggable<int>(
                                    data: item.id,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Opacity(
                                        opacity: 0.7,
                                        child: _buildLitterIcon(item.type),
                                      ),
                                    ),
                                    childWhenDragging: const SizedBox(width: 44, height: 44),
                                    child: _buildLitterIcon(item.type),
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
              Container(
                padding: const EdgeInsets.all(6.0),
                child: Text(
                  'Items cleaned: ${litterItems.where((i) => i.isInTrash).length}/${litterItems.length}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFe6e6e6),
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      height: 32,
      color: const Color(0xFF16213e),
      child: const Center(
        child: Text(
          'LITTER CLEANUP',
          style: TextStyle(
            color: Color(0xFFe6e6e6),
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 13,
          ),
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
            'CLEAN UP LITTER',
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
            'Drag trash to bin',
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

  Widget _buildTrashCan({bool isHighlighted = false}) {
    return SizedBox(
      width: 50,
      height: 70,
      child: CustomPaint(
        painter: TrashCanPainter(isHighlighted: isHighlighted),
      ),
    );
  }

  Widget _buildLitterIcon(LitterType type) {
    Widget trashWidget;

    switch (type) {
      case LitterType.wrapper:
        trashWidget = _buildWrapper();
        break;
      case LitterType.bottle:
        trashWidget = _buildBottle();
        break;
      case LitterType.can:
        trashWidget = _buildCan();
        break;
      case LitterType.paper:
        trashWidget = _buildPaper();
        break;
      case LitterType.bag:
        trashWidget = _buildBag();
        break;
    }

    return SizedBox(
      width: 44,
      height: 44,
      child: trashWidget,
    );
  }

  Widget _buildWrapper() {
    return CustomPaint(
      painter: WrapperPainter(),
    );
  }

  Widget _buildBottle() {
    return CustomPaint(
      painter: BottlePainter(),
    );
  }

  Widget _buildCan() {
    return CustomPaint(
      painter: CanPainter(),
    );
  }

  Widget _buildPaper() {
    return CustomPaint(
      painter: PaperPainter(),
    );
  }

  Widget _buildBag() {
    return CustomPaint(
      painter: BagPainter(),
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
            'MINIGAME COMPLETED!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00ff00),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'All litter cleaned up!',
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

enum LitterType {
  wrapper,
  bottle,
  can,
  paper,
  bag,
}

class LitterItem {
  final int id;
  final LitterType type;
  Offset position;
  bool isInTrash;

  LitterItem({
    required this.id,
    required this.type,
    required this.position,
    required this.isInTrash,
  });
}

// Custom painters for realistic trash items
class WrapperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final wrapperPaint = Paint()
      ..color = Colors.orange.shade400
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(10, 7)
      ..quadraticBezierTo(3, 14, 7, 24)
      ..quadraticBezierTo(5, 31, 14, 35)
      ..quadraticBezierTo(24, 33, 31, 37)
      ..quadraticBezierTo(37, 30, 35, 21)
      ..quadraticBezierTo(38, 12, 31, 5)
      ..quadraticBezierTo(21, 9, 10, 7);

    canvas.drawPath(path, wrapperPaint);

    final crinklePaint = Paint()
      ..color = Colors.orange.shade800
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(10 + i * 5, 10),
        Offset(8 + i * 5, 31),
        crinklePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BottlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bottlePaint = Paint()
      ..color = Colors.blue.shade300
      ..style = PaintingStyle.fill;

    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(14, 14, 14, 24),
      const Radius.circular(3),
    );
    canvas.drawRRect(bodyRect, bottlePaint);

    final neckRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(17, 7, 7, 9),
      const Radius.circular(2),
    );
    canvas.drawRRect(neckRect, bottlePaint);

    final capPaint = Paint()
      ..color = Colors.red.shade500
      ..style = PaintingStyle.fill;
    canvas.drawRect(const Rect.fromLTWH(16, 5, 9, 3), capPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CanPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final canPaint = Paint()
      ..color = Colors.red.shade400
      ..style = PaintingStyle.fill;

    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(12, 10, 18, 24),
      const Radius.circular(3),
    );
    canvas.drawRRect(bodyRect, canPaint);

    final topPaint = Paint()
      ..color = Colors.grey.shade500
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTWH(12, 8, 18, 4), topPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paperPaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(7, 5)
      ..lineTo(9, 31)
      ..lineTo(12, 37)
      ..lineTo(28, 35)
      ..lineTo(33, 30)
      ..lineTo(35, 10)
      ..lineTo(31, 3)
      ..lineTo(10, 7)
      ..close();

    canvas.drawPath(path, paperPaint);

    final linePaint = Paint()
      ..color = Colors.grey.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    for (int i = 0; i < 6; i++) {
      canvas.drawLine(
        Offset(10, 10 + i * 4),
        Offset(31, 8 + i * 4),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bagPaint = Paint()
      ..color = Colors.brown.shade300
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(10, 10)
      ..lineTo(7, 35)
      ..lineTo(35, 35)
      ..lineTo(31, 10)
      ..close();

    canvas.drawPath(path, bagPaint);

    final handlePaint = Paint()
      ..color = Colors.brown.shade500
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    canvas.drawArc(
      const Rect.fromLTWH(14, 3, 16, 10),
      3.14,
      3.14,
      false,
      handlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grassPaint = Paint()
      ..color = const Color(0xFF1a5c1a)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      grassPaint,
    );

    final bladePaint = Paint()
      ..color = const Color(0xFF2a7a2a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final random = Random(42);
    for (int i = 0; i < 50; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawLine(
        Offset(x, y),
        Offset(x, y - 5),
        bladePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TrashCanPainter extends CustomPainter {
  final bool isHighlighted;

  TrashCanPainter({this.isHighlighted = false});

  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()
      ..color = isHighlighted ? Colors.grey.shade500 : Colors.grey.shade800
      ..style = PaintingStyle.fill;

    final bodyPath = Path()
      ..moveTo(10, 21)
      ..lineTo(7, 61)
      ..lineTo(43, 61)
      ..lineTo(40, 21)
      ..close();

    canvas.drawPath(bodyPath, bodyPaint);

    final outlinePaint = Paint()
      ..color = isHighlighted ? Colors.grey.shade200 : Colors.grey.shade900
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    canvas.drawPath(bodyPath, outlinePaint);

    final lidPaint = Paint()
      ..color = isHighlighted ? Colors.grey.shade400 : Colors.grey.shade700
      ..style = PaintingStyle.fill;

    final lidRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3, 14, 43, 10),
      const Radius.circular(2.5),
    );

    canvas.drawRRect(lidRect, lidPaint);
    canvas.drawRRect(lidRect, outlinePaint);

    final handlePaint = Paint()
      ..color = Colors.grey.shade900
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawArc(
      const Rect.fromLTWH(20, 7, 10, 9),
      3.14,
      3.14,
      false,
      handlePaint,
    );

    for (int i = 1; i < 3; i++) {
      final x = 12.5 + (i * 10.0);
      canvas.drawLine(
        Offset(x, 24),
        Offset(x - 1.5, 57),
        Paint()
          ..color = Colors.grey.shade900
          ..strokeWidth = 0.7,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}