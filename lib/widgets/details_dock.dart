import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Bottom bar of the details page: the AI step for the task's stage (when
/// there is one) and a button to finish or re-open the task.
class DetailsDock extends StatelessWidget {
  const DetailsDock({
    super.key,
    required this.task,
    required this.onOpenAi,
    required this.onToggleDone,
  });

  final Task task;
  final VoidCallback onOpenAi;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final label = Theme.of(context).textTheme.labelLarge;
    final showAi = task.stage.isAiActionable && !task.isDone;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.gutterMd,
          ),
          child: Row(
            spacing: AppSpacing.gutterMd,
            children: [
              if (showAi)
                Flexible(
                  child: FilledButton.icon(
                    onPressed: onOpenAi,
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: Text(task.stage.actionLabel, style: label),
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.tertiaryContainer,
                      foregroundColor: scheme.onTertiaryContainer,
                    ),
                  ),
                ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: task.isDone || task.canComplete
                      ? onToggleDone
                      : null,
                  icon: Icon(
                    task.isDone ? Icons.replay : Icons.check,
                    size: 18,
                  ),
                  label: Text(
                    task.isDone ? 'Reopen' : 'Mark complete',
                    style: label,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
