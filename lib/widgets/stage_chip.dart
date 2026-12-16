import 'package:flutter/material.dart';

import '../models/gtd_stage.dart';
import '../theme/app_spacing.dart';
import '../ui/stage_style.dart';

/// Pill on a task card showing the task's stage.
///
/// While an AI conversation can still move the task forward it shows the
/// action ("Clarify with AI") and [onTap] starts it.
class StageChip extends StatelessWidget {
  const StageChip({super.key, required this.stage, this.onTap});

  final GtdStage stage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _StagePill(
      stage: stage,
      label: stage.isAiActionable ? stage.actionLabel : stage.label,
      onTap: onTap,
    );
  }
}

/// Pill in a page header showing the task's current stage.
class StageBadge extends StatelessWidget {
  const StageBadge({super.key, required this.stage});

  final GtdStage stage;

  @override
  Widget build(BuildContext context) {
    return _StagePill(stage: stage, label: stage.label);
  }
}

class _StagePill extends StatelessWidget {
  const _StagePill({required this.stage, required this.label, this.onTap});

  final GtdStage stage;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = stage.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: colors.border == null
              ? null
              : Border.all(color: colors.border!),
        ),
        child: _PillContent(
          icon: stage.icon,
          label: label,
          color: colors.foreground,
        ),
      ),
    );
  }
}

class _PillContent extends StatelessWidget {
  const _PillContent({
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
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}
