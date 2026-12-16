import 'package:flutter/material.dart';

import '../models/task.dart';

/// "3 of 5 completed", a percentage and a progress bar for a list of tasks.
class ProgressSummary extends StatelessWidget {
  const ProgressSummary({super.key, required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox.shrink();
    final completed = tasks.where((task) => task.isDone).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Caption(completed: completed, total: tasks.length),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: completed / tasks.length,
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent = (completed / total * 100).round();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$completed of $total completed',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        Text(
          '$percent%',
          style: TextStyle(fontWeight: FontWeight.bold, color: scheme.primary),
        ),
      ],
    );
  }
}
