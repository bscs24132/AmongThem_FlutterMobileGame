import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const NumberSequenceGame());
}

class NumberSequenceGame extends StatelessWidget {
  const NumberSequenceGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Number Sequence',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const NumberSequenceScreen(),
    );
  }
}

class NumberSequenceScreen extends StatefulWidget {
  const NumberSequenceScreen({Key? key}) : super(key: key);

  @override
  State<NumberSequenceScreen> createState() => _NumberSequenceScreenState();
}

class _NumberSequenceScreenState extends State<NumberSequenceScreen> {
  List<int> numbers = [];
  Set<int> clickedNumbers = {};
  int nextExpected = 1;
  bool gameCompleted = false;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    // Create list with numbers 1-10 and shuffle them
    List<int> tempNumbers = List.generate(10, (index) => index + 1);
    tempNumbers.shuffle(Random());
    numbers = tempNumbers;
    clickedNumbers.clear();
    nextExpected = 1;
    gameCompleted = false;
  }

  void _handleNumberTap(int number) {
    if (gameCompleted) return;

    if (number == nextExpected) {
      setState(() {
        clickedNumbers.add(number);
        nextExpected++;

        if (nextExpected > 10) {
          gameCompleted = true;
        }
      });
    } else {
      // Wrong number tapped - reset the game
      setState(() {
        clickedNumbers.clear();
        nextExpected = 1;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WRONG SEQUENCE! RESETTING...'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildKeypadButton(int number) {
    final isClicked = clickedNumbers.contains(number);
    final isActive = !gameCompleted && !isClicked;

    return Container(
      margin: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
          if (isActive)
            BoxShadow(
              color: const Color(0xFF4a4a4a).withOpacity(0.3),
              blurRadius: 1,
              offset: const Offset(0, -1),
            ),
        ],
      ),
      child: Material(
        borderRadius: BorderRadius.circular(5),
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(5),
          onTap: isActive ? () => _handleNumberTap(number) : null,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isClicked
                  ? const Color(0xFF2d4059).withOpacity(0.7)
                  : const Color(0xFF2d4059),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: isClicked
                    ? const Color(0xFF4a4a4a).withOpacity(0.5)
                    : const Color(0xFF4a4a4a),
                width: 1.0,
              ),
            ),
            child: Stack(
              children: [
                // Worn effect overlay
                if (!isClicked && isActive)
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.05),
                          Colors.transparent,
                          Colors.black.withOpacity(0.1),
                        ],
                      ),
                    ),
                  ),
                // Number
                Center(
                  child: Text(
                    number.toString(),
                    style: TextStyle(
                      fontSize: number == 10 ? 15 : 16,
                      fontWeight: FontWeight.w700,
                      color: isClicked || !isActive
                          ? const Color(0xFFe6e6e6).withOpacity(0.5)
                          : const Color(0xFFe6e6e6),
                      fontFamily: 'Courier',
                      letterSpacing: 0.8,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.8),
                          blurRadius: 2,
                          offset: const Offset(1, 1),
                        ),
                      ],
                    ),
                  ),
                ),
                // Top wear highlight
                if (!isClicked && isActive)
                  Positioned(
                    top: 1,
                    left: 2.5,
                    right: 2.5,
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.1),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // LANDSCAPE MODE: Optimized for 800x450
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'SECURITY KEYPAD',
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
              // Right side - Keypad
              Expanded(
                child: Center(
                  child: Container(
                    width: 210,
                    height: 280,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a1a2e).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: const Color(0xFF4a4a4a),
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Row 1: numbers[0], numbers[1], numbers[2]
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildKeypadButton(numbers[0]),
                            _buildKeypadButton(numbers[1]),
                            _buildKeypadButton(numbers[2]),
                          ],
                        ),
                        const SizedBox(height: 5),
                        // Row 2: numbers[3], numbers[4], numbers[5]
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildKeypadButton(numbers[3]),
                            _buildKeypadButton(numbers[4]),
                            _buildKeypadButton(numbers[5]),
                          ],
                        ),
                        const SizedBox(height: 5),
                        // Row 3: numbers[6], numbers[7], numbers[8]
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildKeypadButton(numbers[6]),
                            _buildKeypadButton(numbers[7]),
                            _buildKeypadButton(numbers[8]),
                          ],
                        ),
                        const SizedBox(height: 5),
                        // Row 4: empty, numbers[9] (10), empty
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                                width: 52,
                                height: 52,
                                margin: const EdgeInsets.all(2.5)),
                            _buildKeypadButton(numbers[9]),
                            Container(
                                width: 52,
                                height: 52,
                                margin: const EdgeInsets.all(2.5)),
                          ],
                        ),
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
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF2d4059).withOpacity(0.8),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: const Color(0xFFe6e6e6).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 6,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      child: Text(
        'ENTER CODE:\n1-10 IN\nSEQUENCE',
        style: TextStyle(
          color: const Color(0xFFe6e6e6).withOpacity(0.9),
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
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
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: const Color(0xFF4a4a4a),
          width: 1.3,
        ),
      ),
      child: Text(
        '>> NEXT:\n$nextExpected <<',
        style: TextStyle(
          color: Color(0xFFe6e6e6),
          fontSize: 13,
          fontWeight: FontWeight.bold,
          fontFamily: 'Courier',
          letterSpacing: 1.0,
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
          Icon(
            Icons.lock_open,
            color: Color(0xFF00ff00),
            size: 60,
          ),
          const SizedBox(height: 16),
          Text(
            'ACCESS GRANTED!',
            style: TextStyle(
              color: Color(0xFF00ff00),
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Courier',
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'System unlocked successfully',
            style: TextStyle(
              color: Color(0xFFe6e6e6).withOpacity(0.8),
              fontSize: 12,
              fontFamily: 'Courier',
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