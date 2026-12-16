import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A scrolling list of tasks. Swiping a task left deletes it.
///
/// [header] scrolls with the list, above the first task.
class TaskListView extends StatelessWidget {
  const TaskListView({
    super.key,
    required this.tasks,
    required this.emptyText,
    required this.itemBuilder,
    required this.onDelete,
    this.header,
  });

  /// Space left under the last card so it is not hidden behind the dock.
  static const _bottomPadding = AppSpacing.gutterXl;

  final List<Task> tasks;
  final String emptyText;
  final Widget Function(Task task) itemBuilder;
  final void Function(Task task) onDelete;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return _EmptyState(header: header, text: emptyText);
    final headerCount = header == null ? 0 : 1;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        0,
        AppSpacing.pageMargin,
        _bottomPadding,
      ),
      itemCount: tasks.length + headerCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gutterMd),
      itemBuilder: (_, index) {
        if (header != null && index == 0) return header!;
        final task = tasks[index - headerCount];
        return _SwipeToDelete(
          task: task,
          onDelete: () => onDelete(task),
          child: itemBuilder(task),
        );
      },
    );
  }
}

class _SwipeToDelete extends StatelessWidget {
  const _SwipeToDelete({
    required this.task,
    required this.onDelete,
    required this.child,
  });

  final Task task;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Dismissible(
      key: ValueKey(task),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.gutterXl),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(Icons.delete, color: scheme.onError),
      ),
      onDismissed: (_) => onDelete(),
      child: child,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text, this.header});

  final String text;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Column(
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            child: header,
          ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: scheme.outlineVariant,
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
