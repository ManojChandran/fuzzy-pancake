import 'package:flutter/material.dart';

import '../models/ai_outcomes.dart';
import '../models/gtd_stage.dart';
import '../models/task.dart';
import '../services/ai_coach.dart';
import '../services/ai_protocol.dart';
import '../ui/text_format.dart';
import '../widgets/metadata_panel.dart';
import '../widgets/reflect_summary.dart';
import 'ai_chat_page.dart';

/// Capture → Clarify: the AI asks what the task really is.
class ClarifyPage extends StatelessWidget {
  const ClarifyPage({
    super.key,
    required this.task,
    required this.coach,
    required this.onChanged,
  });

  final Task task;
  final AiCoach coach;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return AiChatPage<ClarifyOutcome>(
      task: task,
      onChanged: onChanged,
      session: AiSession<ClarifyOutcome>(
        title: 'Clarify Task',
        stage: GtdStage.clarify,
        completionText: 'Task clarified — moved to Clarify stage.',
        comments: task.clarifyComments,
        ask: () => coach.clarify(task),
        parse: AiProtocol.parseClarify,
        apply: task.markClarified,
        isFinished: () => task.stage.isAtLeast(GtdStage.clarify),
        summary: () => MetadataPanel(
          items: [
            if (task.description.isNotEmpty)
              MetaItem(
                icon: Icons.description_outlined,
                label: 'Description',
                value: task.description,
              ),
          ],
        ),
      ),
    );
  }
}

/// Clarify → Organize: the AI asks for the next action, dependencies and
/// priority.
class OrganizePage extends StatelessWidget {
  const OrganizePage({
    super.key,
    required this.task,
    required this.coach,
    required this.onChanged,
  });

  final Task task;
  final AiCoach coach;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return AiChatPage<OrganizeOutcome>(
      task: task,
      onChanged: onChanged,
      session: AiSession<OrganizeOutcome>(
        title: 'Organize Task',
        stage: GtdStage.organize,
        completionText: 'Task organised — moved to Organize stage.',
        comments: task.organizeComments,
        ask: () => coach.organize(task),
        parse: AiProtocol.parseOrganize,
        apply: task.markOrganized,
        isFinished: () => task.stage.isAtLeast(GtdStage.organize),
        summary: () => MetadataPanel(items: _organizeItems(task)),
      ),
    );
  }
}

List<MetaItem> _organizeItems(Task task) => [
  if (task.nextAction.isNotEmpty)
    MetaItem(
      icon: Icons.arrow_right_alt,
      label: 'Next Action',
      value: task.nextAction,
    ),
  if (task.dependencies.isNotEmpty)
    MetaItem(
      icon: Icons.link_outlined,
      label: 'Dependencies',
      value: task.dependencies,
    ),
  if (task.subtasks.isNotEmpty)
    MetaItem(
      icon: Icons.checklist,
      label: 'Subtasks',
      value: numberedList(task.subtasks),
    ),
  if (task.priority.isNotEmpty)
    MetaItem(
      icon: Icons.flag_outlined,
      label: 'Priority',
      value: task.priority,
    ),
];

/// Organize → Engage or Reflect: the AI sorts the task into the Eisenhower
/// matrix and sets a target date.
class ReflectPage extends StatelessWidget {
  const ReflectPage({
    super.key,
    required this.task,
    required this.coach,
    required this.onChanged,
  });

  final Task task;
  final AiCoach coach;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return AiChatPage<ReflectOutcome>(
      task: task,
      onChanged: onChanged,
      session: AiSession<ReflectOutcome>(
        title: 'Reflect on Task',
        stage: GtdStage.reflect,
        completionText: 'Reflection complete — quadrant and target set.',
        comments: task.reflectComments,
        ask: () => coach.reflect(task),
        parse: AiProtocol.parseReflect,
        apply: task.markReflected,
        isFinished: () => task.stage.isAtLeast(GtdStage.reflect),
        summary: () => ReflectSummary(task: task),
      ),
    );
  }
}
