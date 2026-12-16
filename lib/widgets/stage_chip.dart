import 'package:flutter/material.dart';

import '../models/gtd_stage.dart';
import '../ui/stage_style.dart';

/// Tinted chip on a task card showing the task's stage.
///
/// While an AI conversation can still move the task forward it shows the
/// action ("Clarify with AI") and [onTap] starts it.
class StageChip extends StatelessWidget {
  const StageChip({super.key, required this.stage, this.onTap});

  final GtdStage stage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final actionable = stage.isAiActionable;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: stage.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: _ChipContent(
          icon: actionable ? Icons.auto_awesome : stage.icon,
          label: actionable ? stage.actionLabel : stage.label,
          color: stage.color,
        ),
      ),
    );
  }
}

class _ChipContent extends StatelessWidget {
  const _ChipContent({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Solid badge for a page header showing the task's current stage.
class StageBadge extends StatelessWidget {
  const StageBadge({super.key, required this.stage});

  final GtdStage stage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: stage.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(stage.icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            stage.label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
