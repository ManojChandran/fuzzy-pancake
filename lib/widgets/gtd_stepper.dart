import 'package:flutter/material.dart';
import '../models/gtd_stage.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../ui/stage_style.dart';

/// The five GTD stages in a row with the task's current one highlighted.
/// Read-only: only the AI moves a task between stages.
class GtdStepper extends StatelessWidget {
  const GtdStepper({super.key, required this.stage});

  final GtdStage stage;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final label = Theme.of(context).textTheme.labelMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.gutterXs,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'GTD Lifecycle',
              style: label?.copyWith(color: scheme.onSurfaceVariant),
            ),
            Flexible(
              child: Text(
                stage.meaning,
                overflow: TextOverflow.ellipsis,
                style: label?.copyWith(color: stage.colors(context).foreground),
              ),
            ),
          ],
        ),
        Row(
          spacing: AppSpacing.gutterXs,
          children: [
            for (final step in _steps(stage))
              Expanded(
                child: _Step(step: step, current: step == stage),
              ),
          ],
        ),
      ],
    );
  }
}

/// The five slots of the strip. The last one is Engage, or Delegate for a
/// task that was handed to someone else.
List<GtdStage> _steps(GtdStage current) => [
  GtdStage.capture,
  GtdStage.clarify,
  GtdStage.organize,
  GtdStage.reflect,
  current == GtdStage.delegate ? GtdStage.delegate : GtdStage.engage,
];

class _Step extends StatelessWidget {
  const _Step({required this.step, required this.current});

  final GtdStage step;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final colors = step.colors(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: current ? colors.foreground : scheme.onSurfaceVariant,
    );
    return Semantics(
      selected: current,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.gutterXs),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: current ? colors.background : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(step.label, style: style),
        ),
      ),
    );
  }
}
