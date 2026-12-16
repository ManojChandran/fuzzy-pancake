import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'gtd_stepper.dart';
import 'stage_chip.dart';
import 'task_checkbox.dart';

/// Top card of the details page: checkbox, title, time, comment count,
/// stage, and the GTD lifecycle strip.
class TaskHeroCard extends StatelessWidget {
  const TaskHeroCard({
    super.key,
    required this.task,
    required this.onToggleDone,
  });

  final Task task;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.gutterMd,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.gutterMd,
              children: [
                TaskCheckbox(
                  done: task.isDone,
                  emphasized: task.priority.toLowerCase() == 'high',
                  taskTitle: task.title,
                  onTap: onToggleDone,
                ),
                Expanded(child: _TitleAndMeta(task: task)),
                StageBadge(stage: task.stage),
              ],
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            GtdStepper(stage: task.stage),
          ],
        ),
      ),
    );
  }
}

class _TitleAndMeta extends StatelessWidget {
  const _TitleAndMeta({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final theme = Theme.of(context).textTheme;
    final meta = theme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final comments = task.allComments.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.gutterXs,
      children: [
        Text(
          task.title,
          style: theme.titleLarge?.copyWith(
            color: task.isDone ? scheme.onSurfaceVariant : scheme.onSurface,
            decoration: task.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        Wrap(
          spacing: AppSpacing.gutterMd,
          children: [
            _IconText(Icons.schedule, task.createdLabel, meta),
            if (comments > 0) _IconText(Icons.chat_bubble, '$comments', meta),
          ],
        ),
      ],
    );
  }
}

class _IconText extends StatelessWidget {
  const _IconText(this.icon, this.text, this.style);

  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.gutterXs,
      children: [
        Icon(icon, size: 15, color: style?.color),
        Text(text, style: style),
      ],
    );
  }
}
