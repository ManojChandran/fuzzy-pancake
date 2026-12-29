import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../ui/text_format.dart';
import 'eisenhower_badge.dart';

/// Everything the AI has recorded about a task: description, next action,
/// dependencies, priority, target and Eisenhower quadrant.
class AiInsightsCard extends StatelessWidget {
  const AiInsightsCard({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final quadrant = task.eisenhowerQuadrant;
    final sections = <Widget>[
      if (task.description.isNotEmpty)
        _Field(
          icon: Icons.description_outlined,
          label: 'Description',
          value: task.description,
        ),
      if (task.nextAction.isNotEmpty)
        _Field(
          icon: Icons.arrow_forward,
          label: 'Next Action',
          value: task.nextAction,
          accent: scheme.tertiary,
        ),
      if (task.subtasks.isNotEmpty)
        _Field(
          icon: Icons.checklist,
          label: 'Subtasks (${task.subtasks.length})',
          value: numberedList(task.subtasks),
        ),
      if (task.dependencies.isNotEmpty || task.priority.isNotEmpty)
        _Pair(
          first: task.dependencies.isEmpty
              ? null
              : _Field(
                  icon: Icons.link,
                  label: 'Dependencies',
                  value: task.dependencies,
                ),
          second: task.priority.isEmpty
              ? null
              : _Field(
                  icon: Icons.flag_outlined,
                  label: 'Priority',
                  value: task.priority,
                  accent: scheme.primary,
                ),
        ),
      if (task.targetAt != null)
        _Field(
          icon: Icons.calendar_today_outlined,
          label: 'Target',
          value: task.targetLabel,
        ),
      if (task.delegateTo.isNotEmpty) ..._delegation(task),
      if (quadrant != null) EisenhowerBadge(quadrant: quadrant),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.gutterMd,
          children: [
            const _Title(),
            Divider(height: 1, color: scheme.outlineVariant),
            if (sections.isEmpty)
              Text(
                'No insights yet. Start the AI session to fill these in.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              ...sections,
          ],
        ),
      ),
    );
  }
}

/// Who the task is handed to, and how to reach them. Only recorded: the app
/// never contacts them.
List<Widget> _delegation(Task task) => [
  _Field(
    icon: Icons.person_outline,
    label: 'Delegated to',
    value: task.delegateTo,
  ),
  if (task.delegateContact.isNotEmpty)
    _Field(
      icon: Icons.contact_phone_outlined,
      label: 'Contact',
      value: task.delegateContact,
    ),
];

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Row(
      spacing: AppSpacing.gutterSm,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.auto_awesome,
            size: 16,
            color: scheme.onTertiaryContainer,
          ),
        ),
        Text('AI Insights', style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

/// Two fields side by side; either may be missing.
class _Pair extends StatelessWidget {
  const _Pair({this.first, this.second});

  final Widget? first;
  final Widget? second;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.gutterMd,
      children: [
        Expanded(child: first ?? const SizedBox.shrink()),
        Expanded(child: second ?? const SizedBox.shrink()),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final theme = Theme.of(context).textTheme;
    final muted = scheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.gutterSm,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: accent ?? muted),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.labelMedium?.copyWith(color: accent ?? muted),
              ),
              Text(value, style: theme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
