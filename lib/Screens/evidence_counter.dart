// lib/Screens/evidence_counter.dart

import 'package:flutter/material.dart';

class EvidenceCounter extends StatelessWidget {
  final int currentEvidence;
  final int maxEvidence;

  const EvidenceCounter({
    Key? key,
    required this.currentEvidence,
    required this.maxEvidence,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double progress = currentEvidence / maxEvidence;
    bool isComplete = currentEvidence >= maxEvidence;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isComplete ? Colors.green.withOpacity(0.6) : Colors.red.withOpacity(0.6),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: isComplete
                ? Colors.green.withOpacity(0.4)
                : Colors.red.withOpacity(0.4),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isComplete
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.folder_special,
              color: isComplete ? Colors.green : Colors.red.shade400,
              size: 22,
            ),
          ),

          const SizedBox(width: 10),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'TASK',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontFamily: '1942report',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$currentEvidence / $maxEvidence',
                style: TextStyle(
                  color: isComplete ? Colors.green : Colors.red.shade300,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: '1942report',
                ),
              ),
            ],
          ),

          const SizedBox(width: 12),

          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  fontFamily: '1942report',
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 70,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.grey.shade800,
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isComplete ? Colors.green : Colors.red.shade400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}