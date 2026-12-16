import 'package:flutter/material.dart';

import '../models/eisenhower_quadrant.dart';
import '../ui/stage_style.dart';

/// Small pill naming the quadrant a task was placed in.
class EisenhowerBadge extends StatelessWidget {
  const EisenhowerBadge({super.key, required this.quadrant});

  final EisenhowerQuadrant quadrant;

  @override
  Widget build(BuildContext context) {
    final color = quadrant.color(Theme.of(context).colorScheme);
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(quadrant.icon, size: 12, color: color),
            const SizedBox(width: 5),
            Text(
              quadrant.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '— ${quadrant.description}',
              style: TextStyle(
                fontSize: 11,
                color: color.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
