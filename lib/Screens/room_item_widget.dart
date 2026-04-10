// lib/widgets/room_item_widget.dart
// FINAL: ZERO OVERFLOW – "TAP TO FIND" badge is now 100% safe

import 'package:flutter/material.dart';
import '../Screens/game_item.dart';

class RoomItemWidget extends StatefulWidget {
  final GameItem item;
  final VoidCallback onTap;

  const RoomItemWidget({
    Key? key,
    required this.item,
    required this.onTap,
  }) : super(key: key);

  @override
  State<RoomItemWidget> createState() => _RoomItemWidgetState();
}

class _RoomItemWidgetState extends State<RoomItemWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1700),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = widget.item.isCompleted;

    final double screenHeight = MediaQuery.of(context).size.height;
    final double itemWidth = screenHeight * 0.36;
    final double itemHeight = screenHeight * 0.50;

    return Align(
      alignment: const Alignment(0.0, 0.22), // Slightly below center
      child: GestureDetector(
        onTap: isCompleted ? null : widget.onTap,
        child: Opacity(
          opacity: isCompleted ? 0.5 : 1.0,
          child: AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: isCompleted ? 1.0 : _scaleAnimation.value,
                child: Container(
                  width: itemWidth,
                  height: itemHeight,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? Colors.green.withOpacity(0.18)
                        : Colors.amber.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isCompleted
                          ? Colors.green.withOpacity(0.7)
                          : Colors.amber.withOpacity(0.85),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isCompleted ? Colors.green : Colors.amber)
                            .withOpacity(0.35),
                        blurRadius: 22,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // ICON – 45% of space
                      Expanded(
                        flex: 45,
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isCompleted
                                  ? Colors.green.withOpacity(0.22)
                                  : Colors.amber.withOpacity(0.18),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isCompleted ? Colors.green : Colors.amber,
                                width: 2.5,
                              ),
                            ),
                            child: Icon(
                              widget.item.icon,
                              color: isCompleted ? Colors.green : Colors.amber,
                              size: 100,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 5),

                      // ITEM NAME – 30% of space
                      Expanded(
                        flex: 30,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Text(
                            widget.item.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              fontFamily: '1942report',
                              height: 1.1,
                              shadows: [
                                Shadow(
                                  color: Colors.black87,
                                  blurRadius: 5,
                                  offset: Offset(1.5, 1.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const Spacer(flex: 5),

                      // BADGE – NOW 100% OVERFLOW-PROOF
                      Flexible(
                        flex: 17,
                        child: Container(
                          width: double.infinity, // Take full width
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? Colors.green.withOpacity(0.35)
                                : Colors.amber.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown, // This is the magic
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isCompleted ? Icons.check_circle : Icons.touch_app,
                                  color: isCompleted ? Colors.green : Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isCompleted ? 'DONE' : 'TAP TO START',
                                  style: TextStyle(
                                    color: isCompleted
                                        ? Colors.green[100]
                                        : Colors.amber[100],
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                    fontFamily: '1942report',
                                  ),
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
            },
          ),
        ),
      ),
    );
  }
}