import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/checklist.dart';

const _cardIcons = [
  Icons.beach_access,
  Icons.flight,
  Icons.luggage,
  Icons.map,
  Icons.photo_camera,
  Icons.sailing,
  Icons.hiking,
  Icons.snowboarding,
];

class ChecklistCard extends StatelessWidget {
  final Checklist checklist;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ChecklistCard({
    super.key,
    required this.checklist,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final total = checklist.items.length;
    final checked = checklist.checkedCount;
    final progress = total == 0 ? 0.0 : checked / total;
    final icon = _cardIcons[index % _cardIcons.length];
    final isComplete = total > 0 && checked == total;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: InkWell(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(40),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withAlpha(60)),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: Colors.white.withAlpha(200), size: 28),
                      const Spacer(),
                      if (isComplete)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(50),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text('Ready!',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onDelete,
                        child: Icon(Icons.delete_outline,
                            color: Colors.white.withAlpha(180), size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    checklist.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.white.withAlpha(60),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    total == 0
                        ? 'No items yet'
                        : '$checked of $total items packed',
                    style: TextStyle(
                      color: Colors.white.withAlpha(200),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
