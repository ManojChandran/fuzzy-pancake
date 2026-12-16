import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'stage_chip.dart';
import 'task_checkbox.dart';

/// What the user can do from a task card.
class TaskCardActions {
  const TaskCardActions({
    required this.onToggleDone,
    required this.onEdit,
    required this.onOpenAi,
    required this.onOpenHistory,
    required this.onMoveToToday,
    required this.onOpen,
  });

  final VoidCallback onToggleDone;
  final VoidCallback onEdit;
  final VoidCallback onOpenAi;
  final VoidCallback onOpenHistory;
  final VoidCallback onMoveToToday;
  final VoidCallback onOpen;
}

/// One task in a list: title, stage and creation time. Tapping opens the details page.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.canMoveToToday,
    required this.actions,
  });

  final Task task;
  final bool canMoveToToday;
  final TaskCardActions actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      color: task.isDone
          ? context.colors.surfaceContainerLow
          : context.colors.surfaceContainerLowest,
      child: InkWell(
        onTap: actions.onOpen,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TitleRow(task: task, actions: actions),
              const SizedBox(height: AppSpacing.gutterMd),
              _Footer(task: task, actions: actions),
              if (!task.inToday && !task.isDone)
                _MoveToTodayButton(
                  enabled: canMoveToToday,
                  onPressed: actions.onMoveToToday,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.task, required this.actions});

  final Task task;
  final TaskCardActions actions;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final style = Theme.of(context).textTheme.titleMedium;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TaskCheckbox(
          done: task.isDone,
          emphasized: task.priority.toLowerCase() == 'high',
          taskTitle: task.title,
          onTap: actions.onToggleDone,
        ),
        const SizedBox(width: AppSpacing.gutterSm),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(
              task.title,
              style: style?.copyWith(
                color: task.isDone ? scheme.onSurfaceVariant : scheme.onSurface,
                decoration: task.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: actions.onEdit,
          tooltip: 'Edit ${task.title}',
          icon: const Icon(Icons.edit_outlined, size: 18),
          color: scheme.onSurfaceVariant,
          constraints: const BoxConstraints.tightFor(width: 28, height: 28),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

/// Stage pill on the left; creation time and comment count on the right.
/// A finished task shows "Completed" instead of the pill.
class _Footer extends StatelessWidget {
  const _Footer({required this.task, required this.actions});

  final Task task;
  final TaskCardActions actions;

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.labelMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        task.isDone ? _CompletedLabel(style: label) : _stageChip(),
        _TimeAndComments(task: task, onOpenHistory: actions.onOpenHistory),
      ],
    );
  }

  Widget _stageChip() => StageChip(
    stage: task.stage,
    onTap: task.stage.isAiActionable ? actions.onOpenAi : null,
  );
}

class _CompletedLabel extends StatelessWidget {
  const _CompletedLabel({required this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Completed',
      style: style?.copyWith(color: context.extraColors.onSuccessContainer),
    );
  }
}

class _TimeAndComments extends StatelessWidget {
  const _TimeAndComments({required this.task, required this.onOpenHistory});

  final Task task;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final comments = task.allComments.length;
    return Row(
      children: [
        Text(task.createdLabel, style: style),
        if (comments > 0 && !task.isDone) ...[
          const SizedBox(width: AppSpacing.gutterMd),
          GestureDetector(
            onTap: onOpenHistory,
            child: Row(
              children: [
                Icon(Icons.chat_bubble, size: 15, color: muted),
                const SizedBox(width: AppSpacing.gutterXs),
                Text('$comments', style: style),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Lets a Scheduled task be pulled into Today once a slot is free.
class _MoveToTodayButton extends StatelessWidget {
  const _MoveToTodayButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: const Icon(Icons.arrow_upward, size: 16),
        label: const Text('Move to Today'),
      ),
    );
  }
}
