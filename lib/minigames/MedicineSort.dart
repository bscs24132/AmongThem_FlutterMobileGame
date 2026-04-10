import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MedicineSortGame());
}

class MedicineSortGame extends StatelessWidget {
  const MedicineSortGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medicine Sort',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const MedicineSortScreen(),
    );
  }
}

class MedicineSortScreen extends StatefulWidget {
  const MedicineSortScreen({Key? key}) : super(key: key);

  @override
  State<MedicineSortScreen> createState() => _MedicineSortScreenState();
}

class _MedicineSortScreenState extends State<MedicineSortScreen> {
  List<Medicine> medicines = [];
  List<int> slots = [];
  bool gameCompleted = false;
  final Random random = Random();

  final List<String> medicineNames = [
    'Aspirin',
    'Ibuprofen',
    'Paracetamol',
    'Amoxicillin',
    'Lisinopril',
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    medicines.clear();
    slots.clear();

    // Select 4 medicines
    final selectedNames = List<String>.from(medicineNames);
    selectedNames.shuffle(random);
    final gameMedicines = selectedNames.take(4).toList();

    // Create medicines
    for (int i = 0; i < gameMedicines.length; i++) {
      medicines.add(Medicine(
        id: i,
        name: gameMedicines[i],
        slotIndex: -1,
      ));
    }

    // Initialize slots
    slots = List<int>.filled(4, -1);
    gameCompleted = false;
  }

  void _placeMedicineInSlot(int medicineId, int slotIndex) {
    setState(() {
      // Remove medicine from previous slot if it was placed
      final prevSlot = medicines[medicineId].slotIndex;
      if (prevSlot != -1) {
        slots[prevSlot] = -1;
      }

      // If slot was occupied, return that medicine to unplaced area
      if (slots[slotIndex] != -1) {
        final prevMedicine = slots[slotIndex];
        medicines[prevMedicine].slotIndex = -1;
      }

      // Place medicine in new slot
      medicines[medicineId].slotIndex = slotIndex;
      slots[slotIndex] = medicineId;

      // Check if all medicines are placed
      if (medicines.every((m) => m.slotIndex != -1)) {
        _checkOrder();
      }
    });
  }

  void _checkOrder() {
    // Get the names in current slot order
    final orderedNames = <String>[];
    for (int i = 0; i < slots.length; i++) {
      final medicineId = slots[i];
      orderedNames.add(medicines[medicineId].name);
    }

    // Check if alphabetically sorted
    final sortedNames = List<String>.from(orderedNames)..sort();
    final isCorrect = orderedNames.toString() == sortedNames.toString();

    if (isCorrect) {
      setState(() {
        gameCompleted = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // LANDSCAPE MODE: Optimized for 800x450
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'MEDICINE SORT',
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
              // Right side - Game area
              Expanded(
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // Shelf with slots
                    const Text(
                      'Alphabetical Order (A → Z):',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFe6e6e6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildShelf(),
                    const SizedBox(height: 16),
                    const Divider(
                      thickness: 2,
                      color: Color(0xFF4a4a4a),
                      indent: 30,
                      endIndent: 30,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Drag medicines to shelf:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFe6e6e6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Unplaced medicines
                    Expanded(
                      child: Center(
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: medicines
                              .where((m) => m.slotIndex == -1)
                              .map((medicine) =>
                              _buildMedicineBottle(medicine))
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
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
            'SORT MEDICINES',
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
            'Arrange A-Z on shelf',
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

  Widget _buildShelf() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30.0),
      child: Column(
        children: [
          // Shelf slots
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) {
              return _buildShelfSlot(index);
            }),
          ),
          const SizedBox(height: 6),
          // Shelf wood
          Container(
            height: 10,
            decoration: BoxDecoration(
              color: const Color(0xFF5d4037),
              borderRadius: BorderRadius.circular(3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          // Shelf support
          Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF3e2723),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShelfSlot(int slotIndex) {
    final medicineId = slots[slotIndex];
    final hasMedicine = medicineId != -1;

    return DragTarget<int>(
      onWillAccept: (data) => true,
      onAccept: (medicineId) {
        _placeMedicineInSlot(medicineId, slotIndex);
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 58,
          height: 90,
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty
                ? const Color(0xFF2d4059).withOpacity(0.7)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: candidateData.isNotEmpty
                  ? const Color(0xFF00bcd4)
                  : const Color(0xFF4a4a4a),
              width: 2,
              style: BorderStyle.solid,
            ),
          ),
          child: hasMedicine
              ? Draggable<int>(
            data: medicineId,
            feedback: Material(
              color: Colors.transparent,
              child: Opacity(
                opacity: 0.7,
                child: _buildBottleWidget(medicines[medicineId].name),
              ),
            ),
            childWhenDragging: Container(
              width: 58,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFF4a4a4a).withOpacity(0.3),
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            onDragEnd: (details) {
              if (!details.wasAccepted) {
                setState(() {
                  medicines[medicineId].slotIndex = -1;
                  slots[slotIndex] = -1;
                });
              }
            },
            child: _buildBottleWidget(medicines[medicineId].name),
          )
              : Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${slotIndex + 1}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFe6e6e6).withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 3),
                Icon(
                  Icons.arrow_downward,
                  size: 12,
                  color: const Color(0xFFe6e6e6).withOpacity(0.5),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMedicineBottle(Medicine medicine) {
    return Draggable<int>(
      data: medicine.id,
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: 0.7,
          child: _buildBottleWidget(medicine.name),
        ),
      ),
      childWhenDragging: Container(
        width: 58,
        height: 90,
      ),
      child: _buildBottleWidget(medicine.name),
    );
  }

  Widget _buildBottleWidget(String name) {
    return Container(
      width: 58,
      height: 90,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFF2d4059),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFF00bcd4), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 5,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomPaint(
            size: const Size(22, 40),
            painter: BottlePainter(),
          ),
          const SizedBox(height: 5),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 7,
              fontWeight: FontWeight.bold,
              color: Color(0xFFe6e6e6),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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
            'All medicines sorted correctly!',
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

class Medicine {
  final int id;
  final String name;
  int slotIndex;

  Medicine({
    required this.id,
    required this.name,
    required this.slotIndex,
  });
}

class BottlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Bottle body
    final bottlePaint = Paint()
      ..color = const Color(0xFF1976d2)
      ..style = PaintingStyle.fill;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(5, 10, size.width - 10, size.height - 12),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(bodyRect, bottlePaint);

    // Bottle neck
    final neckRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width / 2 - 3.5, 3, 7, 9),
      const Radius.circular(1.5),
    );
    canvas.drawRRect(neckRect, bottlePaint);

    // Cap
    final capPaint = Paint()
      ..color = const Color(0xFFe6e6e6)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(size.width / 2 - 4.5, 1.5, 9, 2.5),
      capPaint,
    );

    // Label
    final labelPaint = Paint()
      ..color = const Color(0xFFe6e6e6)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(7.5, 17, size.width - 15, 10),
      labelPaint,
    );

    // Outline
    final outlinePaint = Paint()
      ..color = const Color(0xFF0d47a1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawRRect(bodyRect, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}