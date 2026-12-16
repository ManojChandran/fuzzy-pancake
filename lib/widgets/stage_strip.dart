import 'package:flutter/material.dart';
import '../models/gtd_stage.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'stage_chip.dart';

/// Thin band under a header: the stage a conversation works on and what
/// that stage means.
class StageStrip extends StatelessWidget {
  const StageStrip({super.key, required this.stage});

  final GtdStage stage;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: AppSpacing.gutterSm,
        children: [
          StageBadge(stage: stage),
          Flexible(
            child: Text(
              stage.meaning,
              textAlign: TextAlign.end,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
