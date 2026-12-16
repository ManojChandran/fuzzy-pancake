import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/ai_insights_card.dart';
import '../widgets/coach_snippet.dart';
import '../widgets/details_dock.dart';
import '../widgets/page_header.dart';
import '../widgets/task_hero_card.dart';

/// What the details page can ask the list screen to do. The futures complete
/// when the action is over, so the page can redraw with the new state.
class TaskDetailsActions {
  const TaskDetailsActions({
    required this.onToggleDone,
    required this.onEdit,
    required this.onOpenAi,
    required this.onOpenHistory,
  });

  final VoidCallback onToggleDone;
  final Future<void> Function() onEdit;
  final Future<void> Function() onOpenAi;
  final Future<void> Function() onOpenHistory;
}

/// Full-screen view of one task and everything the AI recorded about it.
class TaskDetailsPage extends StatefulWidget {
  const TaskDetailsPage({super.key, required this.task, required this.actions});

  final Task task;
  final TaskDetailsActions actions;

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  Task get _task => widget.task;

  Future<void> _then(Future<void> action) async {
    await action;
    if (mounted) setState(() {});
  }

  void _toggleDone() {
    widget.actions.onToggleDone();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PageHeader(
              title: 'Task Details',
              actions: [
                IconButton(
                  onPressed: () => _then(widget.actions.onEdit()),
                  tooltip: 'Edit task',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: context.colors.onSurfaceVariant,
                ),
              ],
            ),
            Expanded(child: _content()),
          ],
        ),
      ),
      bottomNavigationBar: DetailsDock(
        task: _task,
        onOpenAi: () => _then(widget.actions.onOpenAi()),
        onToggleDone: _toggleDone,
      ),
    );
  }

  Widget _content() => ListView(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.pageMargin,
      vertical: AppSpacing.gutterLg,
    ),
    children: [
      TaskHeroCard(task: _task, onToggleDone: _toggleDone),
      const SizedBox(height: AppSpacing.gutterLg),
      AiInsightsCard(task: _task),
      const SizedBox(height: AppSpacing.gutterLg),
      CoachSnippet(
        task: _task,
        onOpenThread: () => _then(widget.actions.onOpenHistory()),
      ),
    ],
  );
}
