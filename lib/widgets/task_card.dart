import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import 'stage_chip.dart';
import 'task_details.dart';

/// What the user can do from a task card.
class TaskCardActions {
  const TaskCardActions({
    required this.onToggleDone,
    required this.onEdit,
    required this.onOpenAi,
    required this.onOpenHistory,
    required this.onMoveToToday,
    required this.onToggleExpanded,
  });

  final VoidCallback onToggleDone;
  final VoidCallback onEdit;
  final VoidCallback onOpenAi;
  final VoidCallback onOpenHistory;
  final VoidCallback onMoveToToday;
  final VoidCallback onToggleExpanded;
}

/// One task in a list: title, stage, creation time, and expandable details.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.expanded,
    required this.canMoveToToday,
    required this.actions,
  });

  final Task task;
  final bool expanded;
  final bool canMoveToToday;
  final TaskCardActions actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: actions.onToggleExpanded,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TitleRow(task: task, actions: actions),
              _StatusRow(task: task, actions: actions),
              if (!task.inToday && !task.isDone)
                _MoveToTodayButton(
                  enabled: canMoveToToday,
                  onPressed: actions.onMoveToToday,
                ),
              _ExpandableDetails(task: task, expanded: expanded),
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
    final scheme = Theme.of(context).colorScheme;
    final priority = priorityColor(task.priority);
    return Row(
      children: [
        Checkbox(
          value: task.isDone,
          shape: const CircleBorder(),
          activeColor: priority,
          side: BorderSide(color: priority, width: 2),
          onChanged: (_) => actions.onToggleDone(),
        ),
        Expanded(
          child: Text(
            task.title,
            style: TextStyle(
              fontSize: 15,
              decoration: task.isDone ? TextDecoration.lineThrough : null,
              color: task.isDone ? scheme.onSurfaceVariant : scheme.onSurface,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit_outlined, size: 20),
          onPressed: actions.onEdit,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.task, required this.actions});

  final Task task;
  final TaskCardActions actions;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final commentCount = task.allComments.length;
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 4),
      child: Row(
        children: [
          StageChip(
            stage: task.stage,
            onTap: task.stage.isAiActionable ? actions.onOpenAi : null,
          ),
          const SizedBox(width: 8),
          Text(
            task.formattedDate,
            style: TextStyle(fontSize: 11, color: muted),
          ),
          const Spacer(),
          if (commentCount > 0)
            _CommentBadge(count: commentCount, onTap: actions.onOpenHistory),
        ],
      ),
    );
  }
}

class _CommentBadge extends StatelessWidget {
  const _CommentBadge({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          children: [
            Icon(Icons.chat_bubble_outline, size: 13, color: muted),
            const SizedBox(width: 4),
            Text('$count', style: TextStyle(fontSize: 11, color: muted)),
          ],
        ),
      ),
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
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: enabled ? onPressed : null,
          icon: const Icon(Icons.arrow_upward, size: 16),
          label: const Text('Move to Today'),
        ),
      ),
    );
  }
}

class _ExpandableDetails extends StatelessWidget {
  const _ExpandableDetails({required this.task, required this.expanded});

  final Task task;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: expanded
          ? TaskDetails(task: task)
          : const SizedBox(width: double.infinity),
    );
  }
}
