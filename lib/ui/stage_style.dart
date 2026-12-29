import 'package:flutter/material.dart';

import '../models/eisenhower_quadrant.dart';
import '../models/gtd_stage.dart';
import '../theme/app_colors.dart';

/// Colours of a stage pill: background, text and icon, and an optional border.
class StageColors {
  const StageColors({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}

/// Icon and colours for each GTD stage. Kept out of the model so the model
/// has no Flutter dependency.
extension GtdStageStyle on GtdStage {
  IconData get icon => switch (this) {
    GtdStage.capture => Icons.inbox_outlined,
    GtdStage.clarify => Icons.auto_awesome_outlined,
    GtdStage.organize => Icons.folder_open_outlined,
    GtdStage.reflect => Icons.grid_view_outlined,
    GtdStage.engage => Icons.rocket_launch_outlined,
    GtdStage.delegate => Icons.group_outlined,
  };

  StageColors colors(BuildContext context) {
    final scheme = context.colors;
    final extra = context.extraColors;
    return switch (this) {
      GtdStage.capture => StageColors(
        background: scheme.surfaceContainerHigh,
        foreground: scheme.onSurface,
        border: scheme.outlineVariant,
      ),
      GtdStage.clarify => StageColors(
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
      ),
      GtdStage.organize => StageColors(
        background: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer,
      ),
      GtdStage.reflect => StageColors(
        background: extra.surfaceVariant,
        foreground: scheme.onSurfaceVariant,
      ),
      GtdStage.delegate => StageColors(
        background: scheme.primary.withValues(alpha: 0.12),
        foreground: scheme.primary,
        border: scheme.primary.withValues(alpha: 0.4),
      ),
      GtdStage.engage => StageColors(
        background: extra.successContainer,
        foreground: extra.onSuccessContainer,
      ),
    };
  }
}

/// Icon and colour for each Eisenhower quadrant.
extension EisenhowerQuadrantStyle on EisenhowerQuadrant {
  IconData get icon => switch (this) {
    EisenhowerQuadrant.doNow => Icons.bolt,
    EisenhowerQuadrant.schedule => Icons.calendar_today_outlined,
    EisenhowerQuadrant.delegate => Icons.person_outline,
    EisenhowerQuadrant.eliminate => Icons.block_outlined,
  };

  Color color(ColorScheme scheme) => switch (this) {
    EisenhowerQuadrant.doNow => scheme.primary,
    EisenhowerQuadrant.schedule => scheme.tertiary,
    EisenhowerQuadrant.delegate => scheme.secondary,
    EisenhowerQuadrant.eliminate => scheme.onSurfaceVariant,
  };
}
