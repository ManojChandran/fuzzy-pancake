import 'package:flutter/material.dart';

import '../models/eisenhower_quadrant.dart';
import '../models/gtd_stage.dart';

/// Icon and colour for each GTD stage. Kept out of the model so the model
/// has no Flutter dependency.
extension GtdStageStyle on GtdStage {
  IconData get icon => switch (this) {
    GtdStage.capture => Icons.inbox_outlined,
    GtdStage.clarify => Icons.help_outline,
    GtdStage.organize => Icons.sort_outlined,
    GtdStage.reflect => Icons.visibility_outlined,
    GtdStage.engage => Icons.rocket_launch_outlined,
  };

  Color get color => switch (this) {
    GtdStage.capture => Colors.blueGrey.shade600,
    GtdStage.clarify => Colors.orange.shade800,
    GtdStage.organize => Colors.blue.shade700,
    GtdStage.reflect => Colors.purple.shade600,
    GtdStage.engage => Colors.green.shade700,
  };
}

/// Icon and colour for each Eisenhower quadrant.
extension EisenhowerQuadrantStyle on EisenhowerQuadrant {
  IconData get icon => switch (this) {
    EisenhowerQuadrant.doNow => Icons.bolt,
    EisenhowerQuadrant.schedule => Icons.calendar_today_outlined,
    EisenhowerQuadrant.delegate => Icons.person_outline,
    EisenhowerQuadrant.eliminate => Icons.block_outlined,
  };

  Color get color => switch (this) {
    EisenhowerQuadrant.doNow => Colors.red.shade600,
    EisenhowerQuadrant.schedule => Colors.blue.shade600,
    EisenhowerQuadrant.delegate => Colors.amber.shade700,
    EisenhowerQuadrant.eliminate => Colors.grey.shade600,
  };
}
