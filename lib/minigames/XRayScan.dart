
import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const XRayScanGame());
}

class XRayScanGame extends StatelessWidget {
  const XRayScanGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'X-Ray Scan',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const XRayScanScreen(),
    );
  }
}

class XRayScanScreen extends StatefulWidget {
  const XRayScanScreen({Key? key}) : super(key: key);

  @override
  State<XRayScanScreen> createState() => _XRayScanScreenState();
}

class _XRayScanScreenState extends State<XRayScanScreen> {
  bool isXRayMode = false;
  List<ForeignObject> foreignObjects = [];
  bool gameCompleted = false;
  final Random random = Random();
  final double torsoWidth = 320.0;
  final double torsoHeight = 380.0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final objectCount = 2 + random.nextInt(2); // 2 or 3 objects
    foreignObjects.clear();

    final allObjectTypes = [
      ForeignObjectType.medicineBottle,
      ForeignObjectType.bottle,
      ForeignObjectType.syringe,
      ForeignObjectType.pin,
      ForeignObjectType.pen,
      ForeignObjectType.glove,
      ForeignObjectType.ring,
    ];

    allObjectTypes.shuffle(random);
    final selectedTypes = allObjectTypes.take(objectCount).toList();

    for (int i = 0; i < objectCount; i++) {
      double x = 120.0 + (i * 50.0);
      double y = 160.0 + (i * 65.0);

      bool validPosition = false;
      int attempts = 0;

      while (!validPosition && attempts < 30) {
        x = 65 + random.nextDouble() * (torsoWidth - 130);
        y = 95 + random.nextDouble() * (torsoHeight - 190);

        validPosition = true;
        for (var obj in foreignObjects) {
          final distance =
          sqrt(pow(x - obj.position.dx, 2) + pow(y - obj.position.dy, 2));
          if (distance < 60) {
            validPosition = false;
            break;
          }
        }
        attempts++;
      }

      foreignObjects.add(ForeignObject(
        id: i,
        type: selectedTypes[i],
        position: Offset(x, y),
        isFound: false,
      ));
    }

    gameCompleted = false;
    isXRayMode = false;
  }

  void _toggleXRayMode() {
    setState(() {
      isXRayMode = !isXRayMode;
    });
  }

  void _findObject(int id) {
    if (!isXRayMode) return;

    setState(() {
      final index = foreignObjects.indexWhere((obj) => obj.id == id);
      if (index != -1 && !foreignObjects[index].isFound) {
        foreignObjects[index].isFound = true;

        if (foreignObjects.every((obj) => obj.isFound)) {
          gameCompleted = true;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'X-RAY SCAN',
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
              // Left side - Instructions & Controls
              SizedBox(
                width: 120,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildInstructions(),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _toggleXRayMode,
                        icon: Icon(
                          isXRayMode
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFFe6e6e6),
                          size: 16,
                        ),
                        label: Text(
                          isXRayMode ? 'Normal' : 'X-Ray',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFe6e6e6),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          backgroundColor: isXRayMode
                              ? const Color(0xFF00bcd4)
                              : const Color(0xFF2d4059),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Found:\n${foreignObjects.where((o) => o.isFound).length}/${foreignObjects.length}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFe6e6e6),
                          height: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              // Right side - Body scan area
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: torsoWidth,
                    height: torsoHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CustomPaint(
                          size: Size(torsoWidth, torsoHeight),
                          painter: BodyPainter(isXRayMode: isXRayMode),
                        ),

                        if (isXRayMode)
                          ...foreignObjects
                              .where((obj) => !obj.isFound)
                              .map((obj) {
                            return Positioned(
                              left: obj.position.dx - 25,
                              top: obj.position.dy - 25,
                              child: GestureDetector(
                                onTap: () => _findObject(obj.id),
                                child: _buildForeignObject(obj.type),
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
      child: const Text(
        'SCAN FOR OBJECTS\n\nToggle X-Ray & tap to remove',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Color(0xFFe6e6e6),
          height: 1.3,
        ),
      ),
    );
  }

  Widget _buildForeignObject(ForeignObjectType type) {
    return Container(
      width: 50,
      height: 50,
      child: CustomPaint(
        painter: ForeignObjectPainter(type: type),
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
            'MINIGAME COMPLETED!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00ff00),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'All foreign objects removed!',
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

enum ForeignObjectType {
  medicineBottle,
  bottle,
  syringe,
  pin,
  pen,
  glove,
  ring,
}

class ForeignObject {
  final int id;
  final ForeignObjectType type;
  final Offset position;
  bool isFound;

  ForeignObject({
    required this.id,
    required this.type,
    required this.position,
    required this.isFound,
  });
}

class ForeignObjectPainter extends CustomPainter {
  final ForeignObjectType type;

  ForeignObjectPainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case ForeignObjectType.medicineBottle:
        _drawMedicineBottle(canvas, size);
        break;
      case ForeignObjectType.bottle:
        _drawBottle(canvas, size);
        break;
      case ForeignObjectType.syringe:
        _drawSyringe(canvas, size);
        break;
      case ForeignObjectType.pin:
        _drawPin(canvas, size);
        break;
      case ForeignObjectType.pen:
        _drawPen(canvas, size);
        break;
      case ForeignObjectType.glove:
        _drawGlove(canvas, size);
        break;
      case ForeignObjectType.ring:
        _drawRing(canvas, size);
        break;
    }
  }

  void _drawMedicineBottle(Canvas canvas, Size size) {
    final bottlePaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(13, 9, 26, 34),
      const Radius.circular(4),
    );
    canvas.drawRRect(bodyRect, bottlePaint);
    canvas.drawRRect(bodyRect, outlinePaint);

    final neckRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(19, 4, 14, 7),
      const Radius.circular(1.8),
    );
    canvas.drawRRect(neckRect, bottlePaint);
    canvas.drawRRect(neckRect, outlinePaint);

    final capPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(18, 1.8, 15, 3.5), capPaint);

    final labelPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(16, 21, 21, 13), labelPaint);

    canvas.drawLine(
      Offset(22, 26),
      Offset(30, 26),
      Paint()
        ..color = Colors.black
        ..strokeWidth = 1.3,
    );
    canvas.drawLine(
      Offset(26, 23),
      Offset(26, 29),
      Paint()
        ..color = Colors.black
        ..strokeWidth = 1.3,
    );
    canvas.drawLine(
      Offset(22, 31),
      Offset(30, 31),
      Paint()
        ..color = Colors.black
        ..strokeWidth = 1.3,
    );
  }

  void _drawBottle(Canvas canvas, Size size) {
    final bottlePaint = Paint()
      ..color = const Color(0xFF2196F3)
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFF0D47A1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final bodyPath = Path()
      ..moveTo(17, 38)
      ..lineTo(13, 13)
      ..quadraticBezierTo(17, 4, 21, 4)
      ..lineTo(30, 4)
      ..quadraticBezierTo(34, 4, 38, 13)
      ..lineTo(34, 38)
      ..quadraticBezierTo(30, 43, 26, 43)
      ..quadraticBezierTo(21, 43, 17, 38)
      ..close();

    canvas.drawPath(bodyPath, bottlePaint);
    canvas.drawPath(bodyPath, outlinePaint);

    final liquidPaint = Paint()
      ..color = const Color(0xFF03A9F4).withOpacity(0.6)
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(15, 17, 21, 21), liquidPaint);

    final capPaint = Paint()
      ..color = const Color(0xFF795548)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(19, 1.8, 14, 5), capPaint);
  }

  void _drawSyringe(Canvas canvas, Size size) {
    final barrelPaint = Paint()
      ..color = const Color(0xFFe6e6e6).withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final barrelOutline = Paint()
      ..color = const Color(0xFF888888)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    canvas.drawRect(const Rect.fromLTWH(15, 9, 17, 21), barrelPaint);
    canvas.drawRect(const Rect.fromLTWH(15, 9, 17, 21), barrelOutline);

    final plungerPaint = Paint()
      ..color = const Color(0xFF666666)
      ..style = PaintingStyle.fill;

    canvas.drawRect(const Rect.fromLTWH(21, 4, 5, 9), plungerPaint);

    final liquidPaint = Paint()
      ..color = const Color(0xFF1976d2)
      ..style = PaintingStyle.fill;

    canvas.drawRect(const Rect.fromLTWH(16, 17, 14, 11), liquidPaint);

    final needlePaint = Paint()
      ..color = const Color(0xFF777777)
      ..style = PaintingStyle.fill;

    canvas.drawRect(const Rect.fromLTWH(22, 30, 3.5, 10), needlePaint);

    final tipPath = Path()
      ..moveTo(22, 40)
      ..lineTo(23.5, 43)
      ..lineTo(25.5, 40)
      ..close();
    canvas.drawPath(tipPath, needlePaint);
  }

  void _drawPin(Canvas canvas, Size size) {
    final headPaint = Paint()
      ..color = const Color(0xFFd32f2f)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(24, 10), 5, headPaint);

    final shaftPaint = Paint()
      ..color = const Color(0xFF999999)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawLine(const Offset(24, 15), const Offset(24, 38), shaftPaint);

    final pointPath = Path()
      ..moveTo(22.5, 38)
      ..lineTo(24, 43)
      ..lineTo(25.5, 38)
      ..close();

    final pointPaint = Paint()
      ..color = const Color(0xFF666666)
      ..style = PaintingStyle.fill;

    canvas.drawPath(pointPath, pointPaint);
  }

  void _drawPen(Canvas canvas, Size size) {
    final penPaint = Paint()
      ..color = const Color(0xFF1565c0)
      ..style = PaintingStyle.fill;

    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(17, 7, 13, 33),
      const Radius.circular(1.8),
    );
    canvas.drawRRect(bodyRect, penPaint);

    final clipPaint = Paint()
      ..color = const Color(0xFF999999)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    canvas.drawLine(const Offset(30, 10), const Offset(34, 9), clipPaint);
    canvas.drawLine(const Offset(34, 9), const Offset(34, 17), clipPaint);

    final tipPaint = Paint()
      ..color = const Color(0xFF555555)
      ..style = PaintingStyle.fill;

    final tipPath = Path()
      ..moveTo(20, 40)
      ..lineTo(23.5, 45)
      ..lineTo(27, 40)
      ..close();
    canvas.drawPath(tipPath, tipPaint);

    final capPaint = Paint()
      ..color = const Color(0xFF0d47a1)
      ..style = PaintingStyle.fill;

    canvas.drawRect(const Rect.fromLTWH(17, 7, 13, 4.5), capPaint);
  }

  void _drawGlove(Canvas canvas, Size size) {
    final glovePaint = Paint()
      ..color = const Color(0xFF81d4fa)
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFF1976d2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final palmPath = Path()
      ..moveTo(13, 21)
      ..lineTo(10, 38)
      ..lineTo(36, 38)
      ..lineTo(34, 21)
      ..close();
    canvas.drawPath(palmPath, glovePaint);
    canvas.drawPath(palmPath, outlinePaint);

    final thumbPath = Path()
      ..moveTo(10, 27)
      ..lineTo(7, 25)
      ..lineTo(5, 32)
      ..lineTo(8.5, 34)
      ..close();
    canvas.drawPath(thumbPath, glovePaint);
    canvas.drawPath(thumbPath, outlinePaint);

    for (int i = 0; i < 4; i++) {
      final fingerRect = Rect.fromLTWH(14 + (i * 5.2), 9, 4.5, 15);
      canvas.drawRect(fingerRect, glovePaint);
      canvas.drawRect(fingerRect, outlinePaint);
    }
  }

  void _drawRing(Canvas canvas, Size size) {
    final goldPaint = Paint()
      ..color = const Color(0xFFffb300)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    final innerGoldPaint = Paint()
      ..color = const Color(0xFFffca28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    canvas.drawCircle(const Offset(24, 24), 10, goldPaint);
    canvas.drawCircle(const Offset(24, 24), 7.5, innerGoldPaint);

    final jewelPaint = Paint()
      ..color = const Color(0xFFd32f2f)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(24, 13), 4.5, jewelPaint);

    final highlightPaint = Paint()
      ..color = const Color(0xFFe6e6e6).withOpacity(0.6)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(22.5, 11.5), 1.8, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BodyPainter extends CustomPainter {
  final bool isXRayMode;

  BodyPainter({required this.isXRayMode});

  @override
  void paint(Canvas canvas, Size size) {
    if (isXRayMode) {
      _drawXRayBody(canvas, size);
    } else {
      _drawNormalBody(canvas, size);
    }
  }

  void _drawNormalBody(Canvas canvas, Size size) {
    final skinPaint = Paint()
      ..color = const Color(0xFFd7ccc8)
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFFa1887f)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Head - Connected directly to shoulders
    final headPath = Path()
      ..moveTo(size.width * 0.4, 40)
      ..quadraticBezierTo(size.width * 0.5, 24, size.width * 0.6, 40)
      ..lineTo(size.width * 0.65, 65)
      ..lineTo(size.width * 0.35, 65)
      ..close();

    canvas.drawPath(headPath, skinPaint);
    canvas.drawPath(headPath, outlinePaint);

    // Torso
    final torsoPath = Path()
      ..moveTo(size.width * 0.35, 65)
      ..lineTo(size.width * 0.25, 95)
      ..lineTo(size.width * 0.2, size.height * 0.5)
      ..lineTo(size.width * 0.3, size.height * 0.7)
      ..lineTo(size.width * 0.7, size.height * 0.7)
      ..lineTo(size.width * 0.8, size.height * 0.5)
      ..lineTo(size.width * 0.75, 95)
      ..lineTo(size.width * 0.65, 65)
      ..close();

    canvas.drawPath(torsoPath, skinPaint);
    canvas.drawPath(torsoPath, outlinePaint);

    // Left Arm
    final leftArmPath = Path()
      ..moveTo(size.width * 0.35, 65)
      ..lineTo(size.width * 0.15, 80)
      ..lineTo(size.width * 0.1, 145)
      ..lineTo(size.width * 0.2, 160)
      ..lineTo(size.width * 0.25, 95)
      ..close();

    canvas.drawPath(leftArmPath, skinPaint);
    canvas.drawPath(leftArmPath, outlinePaint);

    // Right Arm
    final rightArmPath = Path()
      ..moveTo(size.width * 0.65, 65)
      ..lineTo(size.width * 0.85, 80)
      ..lineTo(size.width * 0.9, 145)
      ..lineTo(size.width * 0.8, 160)
      ..lineTo(size.width * 0.75, 95)
      ..close();

    canvas.drawPath(rightArmPath, skinPaint);
    canvas.drawPath(rightArmPath, outlinePaint);

    // Shading
    final shadingPaint = Paint()
      ..color = const Color(0xFFbcaaa4)
      ..style = PaintingStyle.fill;

    final shadingPath = Path()
      ..moveTo(size.width * 0.45, 72)
      ..lineTo(size.width * 0.35, 112)
      ..lineTo(size.width * 0.4, size.height * 0.6)
      ..lineTo(size.width * 0.5, size.height * 0.65)
      ..lineTo(size.width * 0.6, size.height * 0.6)
      ..lineTo(size.width * 0.65, 112)
      ..lineTo(size.width * 0.55, 72)
      ..close();

    canvas.drawPath(shadingPath, shadingPaint);
  }

  void _drawXRayBody(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFF121212);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final bonePaint = Paint()
      ..color = const Color(0xFFe6e6e6).withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Spine
    canvas.drawLine(
      Offset(size.width * 0.5, 48),
      Offset(size.width * 0.5, size.height * 0.7),
      bonePaint,
    );

    // Ribs
    for (int i = 0; i < 6; i++) {
      final y = 80.0 + (i * 37.0);
      final ribWidth = 0.35 - (i * 0.03);

      final curve = Path()
        ..moveTo(size.width * 0.5, y)
        ..quadraticBezierTo(size.width * (0.5 - ribWidth * 0.8), y + 12,
            size.width * (0.5 - ribWidth), y + 25)
        ..moveTo(size.width * 0.5, y)
        ..quadraticBezierTo(size.width * (0.5 + ribWidth * 0.8), y + 12,
            size.width * (0.5 + ribWidth), y + 25);
      canvas.drawPath(curve, bonePaint);
    }

    // Shoulder bones
    canvas.drawLine(
      Offset(size.width * 0.35, 65),
      Offset(size.width * 0.5, 72),
      bonePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.65, 65),
      Offset(size.width * 0.5, 72),
      bonePaint,
    );

    // Arm bones
    canvas.drawLine(
      Offset(size.width * 0.35, 68),
      Offset(size.width * 0.18, 128),
      bonePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.18, 128),
      Offset(size.width * 0.22, 176),
      bonePaint,
    );

    canvas.drawLine(
      Offset(size.width * 0.65, 68),
      Offset(size.width * 0.82, 128),
      bonePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.82, 128),
      Offset(size.width * 0.78, 176),
      bonePaint,
    );

    // Pelvis - adjusted to be narrower
    final pelvisPaint = Paint()
      ..color = const Color(0xFFe6e6e6).withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final pelvisPath = Path()
      ..moveTo(size.width * 0.4, size.height * 0.65)
      ..lineTo(size.width * 0.35, size.height * 0.7)
      ..lineTo(size.width * 0.5, size.height * 0.75)
      ..lineTo(size.width * 0.65, size.height * 0.7)
      ..lineTo(size.width * 0.6, size.height * 0.65);

    canvas.drawPath(pelvisPath, pelvisPaint);

    // Body outline in X-Ray (faint) - No neck
    final outlinePaint = Paint()
      ..color = const Color(0xFF00bcd4).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final bodyOutline = Path()
      ..moveTo(size.width * 0.4, 50) // Left head side
      ..quadraticBezierTo(size.width * 0.5, 30, size.width * 0.6, 50) // Head curve
      ..lineTo(size.width * 0.65, 80) // Right shoulder
      ..lineTo(size.width * 0.82, 100) // Right upper arm (adjusted inward)
      ..lineTo(size.width * 0.88, 180) // Right elbow (adjusted inward)
      ..lineTo(size.width * 0.78, 200) // Right forearm (adjusted inward)
      ..lineTo(size.width * 0.75, 120) // Right armpit
      ..lineTo(size.width * 0.8, size.height * 0.5) // Right waist
      ..lineTo(size.width * 0.7, size.height * 0.7) // Right hip
      ..lineTo(size.width * 0.3, size.height * 0.7) // Left hip
      ..lineTo(size.width * 0.2, size.height * 0.5) // Left waist
      ..lineTo(size.width * 0.25, 120) // Left armpit
      ..lineTo(size.width * 0.22, 200) // Left forearm (adjusted inward)
      ..lineTo(size.width * 0.12, 180) // Left elbow (adjusted inward)
      ..lineTo(size.width * 0.18, 100) // Left upper arm (adjusted inward)
      ..lineTo(size.width * 0.35, 80) // Left shoulder
      ..close();

    canvas.drawPath(bodyOutline, outlinePaint);
  }

  @override
  bool shouldRepaint(BodyPainter oldDelegate) =>
      oldDelegate.isXRayMode != isXRayMode;
}