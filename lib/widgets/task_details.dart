import 'package:flutter/material.dart';

import '../models/task.dart';
import 'eisenhower_badge.dart';
import 'metadata_panel.dart';

/// The part of a task card that opens when it is tapped: everything the AI
/// has recorded about the task.
class TaskDetails extends StatelessWidget {
  const TaskDetails({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final items = _detailItems(task);
    final quadrant = task.eisenhowerQuadrant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 12),
          if (items.isEmpty && quadrant == null) const _NoDetailsHint(),
          for (final item in items) _DetailRow(item: item),
          if (quadrant != null) EisenhowerBadge(quadrant: quadrant),
        ],
      ),
    );
  }
}

/// The details worth showing: every field the AI has filled in.
List<MetaItem> _detailItems(Task task) => [
  for (final (icon, label, value) in [
    (Icons.description_outlined, 'Description', task.description),
    (Icons.arrow_right_alt, 'Next Action', task.nextAction),
    (Icons.link_outlined, 'Dependencies', task.dependencies),
    (Icons.flag_outlined, 'Priority', task.priority),
    (Icons.event_outlined, 'Target', task.targetLabel),
  ])
    if (value.isNotEmpty) MetaItem(icon: icon, label: label, value: value),
];

class _NoDetailsHint extends StatelessWidget {
  const _NoDetailsHint();

  @override
  Widget build(BuildContext context) {
    return Text(
      'No details yet. Use the stage chip to start the AI session.',
      style: TextStyle(
        fontSize: 12,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.item});

  final MetaItem item;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, size: 18, color: muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(item.value, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
