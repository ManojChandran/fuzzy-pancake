import 'package:flutter/material.dart';

import '../models/eisenhower_quadrant.dart';
import '../models/task.dart';
import '../ui/stage_style.dart';
import 'metadata_panel.dart';

/// What Reflect decided: the quadrant, and the target date if there is one.
class ReflectSummary extends StatelessWidget {
  const ReflectSummary({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final quadrant = task.eisenhowerQuadrant;
    if (quadrant == null) return const SizedBox.shrink();
    return Column(
      children: [
        _QuadrantBanner(quadrant: quadrant),
        if (task.targetAt != null) _TargetRow(label: task.targetLabel),
        if (task.delegateTo.isNotEmpty) MetadataPanel(items: _delegation(task)),
      ],
    );
  }
}

List<MetaItem> _delegation(Task task) => [
  MetaItem(
    icon: Icons.person_outline,
    label: 'Delegated to',
    value: task.delegateTo,
  ),
  if (task.delegateContact.isNotEmpty)
    MetaItem(
      icon: Icons.contact_phone_outlined,
      label: 'Contact',
      value: task.delegateContact,
    ),
];

class _QuadrantBanner extends StatelessWidget {
  const _QuadrantBanner({required this.quadrant});

  final EisenhowerQuadrant quadrant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = quadrant.color(scheme);
    final muted = scheme.onSurfaceVariant;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: color.withValues(alpha: 0.08),
      child: Row(
        children: [
          Icon(quadrant.icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quadrant.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: color,
                  ),
                ),
                Text(
                  quadrant.description,
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      color: scheme.surfaceContainerHighest,
      child: Row(
        children: [
          Icon(Icons.event_outlined, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Text(
            'Target: $label',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
