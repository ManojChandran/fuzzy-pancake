import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/gtd_stage.dart';
import '../models/task.dart';
import '../models/task_board.dart';
import '../services/ai_coach.dart';
import '../services/stage_reminders.dart';
import '../services/task_store.dart';
import '../services/theme_controller.dart';
import '../theme/app_spacing.dart';
import '../widgets/add_task_bar.dart';
import '../widgets/edit_task_dialog.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/slot_banner.dart';
import '../widgets/task_card.dart';
import '../widgets/task_list_view.dart';
import '../widgets/today_header.dart';
import '../widgets/todo_drawer.dart';
import 'ai_stage_pages.dart';
import 'settings_page.dart';
import 'task_details_page.dart';

/// The date under the "Today" title, e.g. "Wednesday, Dec 16".
String todayDateLabel([DateTime? now]) =>
    DateFormat('EEEE, MMM d').format(now ?? DateTime.now());

/// The main screen: a Today tab and a Scheduled tab.
class TodoPage extends StatefulWidget {
  const TodoPage({
    super.key,
    this.store = const TaskStore(),
    this.coach,
    this.themeController,
    this.reminders,
  });

  final TaskStore store;

  /// The AI coach. Defaults to one that talks to Gemini.
  final AiCoach? coach;

  /// The chosen theme. Defaults to a private one, which only matters in tests.
  final ThemeController? themeController;

  /// Stage reminder notifications. Defaults to none, which keeps tests quiet.
  final StageReminders? reminders;

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> with WidgetsBindingObserver {
  final _board = TaskBoard();
  final _addController = TextEditingController();
  late final AiCoach _coach = widget.coach ?? AiCoach.gemini();
  late final ThemeController _theme =
      widget.themeController ?? ThemeController();
  late final StageReminders _reminders =
      widget.reminders ?? StageReminders(const SilentReminderBackend());
  StreamSubscription<String>? _reminderTaps;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reminderTaps = _reminders.taps.listen(_openFromReminder);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reminderTaps?.cancel();
    _addController.dispose();
    super.dispose();
  }

  /// Saves when the app leaves the foreground, so a half-finished AI
  /// conversation is kept. Refreshes the date when it comes back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
    } else {
      _save();
    }
  }

  Future<void> _load() async {
    final saved = await widget.store.load();
    if (!mounted) return;
    setState(() {
      _board.replaceAll(saved);
      _loaded = true;
    });
    unawaited(_reminders.sync(_board.all));
    final launchedBy = await _reminders.launchPayload();
    if (launchedBy != null && mounted) _openFromReminder(launchedBy);
  }

  void _save() {
    if (_loaded) unawaited(widget.store.save(_board.all));
  }

  /// Call after the tasks changed: rebuilds the screen and saves.
  void _tasksChanged() {
    setState(() {});
    _save();
    unawaited(_reminders.sync(_board.all));
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _addTask() {
    final title = _addController.text.trim();
    if (title.isEmpty || !_loaded) return;
    final task = _board.add(title);
    _addController.clear();
    _tasksChanged();
    if (!task.inToday) _notify('Today is full — added to Upcoming.');
  }

  void _toggleDone(Task task) {
    final blocker = _board.blockerFor(task);
    if (blocker != null) {
      _notify(switch (blocker) {
        DoneBlock.stageNotReached =>
          'Take it through Clarify, Organize and Reflect with the AI first.',
        DoneBlock.todayFull => 'Today is full. Complete another task first.',
      });
      return;
    }
    _board.toggleDone(task);
    _tasksChanged();
  }

  void _moveToToday(Task task) {
    if (task.inToday) return;
    if (!_board.moveToToday(task)) {
      _notify('Today is full. Complete a task to free a slot.');
      return;
    }
    _tasksChanged();
    _notify('Moved to Today.');
  }

  void _deleteTask(Task task) {
    _board.remove(task);
    _tasksChanged();
  }

  Future<void> _editTitle(Task task) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => EditTaskDialog(initialTitle: task.title),
    );
    if (title == null || !mounted) return;
    task.title = title;
    _tasksChanged();
  }

  /// The conversation that moves the task to its next stage, if any.
  Widget? _nextConversation(Task task) => switch (task.stage) {
    GtdStage.capture => ClarifyPage(
      task: task,
      coach: _coach,
      onChanged: _tasksChanged,
    ),
    GtdStage.clarify => OrganizePage(
      task: task,
      coach: _coach,
      onChanged: _tasksChanged,
    ),
    GtdStage.organize => ReflectPage(
      task: task,
      coach: _coach,
      onChanged: _tasksChanged,
    ),
    _ => null,
  };

  /// The most recent conversation, for reading back what was said.
  Widget _latestConversation(Task task) => switch (task.stage) {
    GtdStage.capture || GtdStage.clarify => ClarifyPage(
      task: task,
      coach: _coach,
      onChanged: _tasksChanged,
    ),
    GtdStage.organize => OrganizePage(
      task: task,
      coach: _coach,
      onChanged: _tasksChanged,
    ),
    GtdStage.reflect || GtdStage.engage || GtdStage.delegate => ReflectPage(
      task: task,
      coach: _coach,
      onChanged: _tasksChanged,
    ),
  };

  Future<void> _openConversation(Widget? page) async {
    if (page == null) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) _tasksChanged();
  }

  /// A stage reminder was tapped: go to the AI step the task is waiting for,
  /// or to its details if it has none.
  void _openFromReminder(String payload) {
    if (!mounted) return;
    final task = _reminders.taskFor(payload, _board.all);
    if (task == null) return;
    final conversation = _nextConversation(task);
    if (conversation == null) {
      _openDetails(task);
    } else {
      _openConversation(conversation);
    }
  }

  void _openDetails(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetailsPage(
          task: task,
          actions: TaskDetailsActions(
            onToggleDone: () => _toggleDone(task),
            onEdit: () => _editTitle(task),
            onOpenAi: () => _openConversation(_nextConversation(task)),
            onOpenHistory: () => _openConversation(_latestConversation(task)),
          ),
        ),
      ),
    ).then((_) {
      if (mounted) _tasksChanged();
    });
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SettingsPage(themeController: _theme)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        drawer: TodoDrawer(onOpenSettings: _openSettings),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _header(),
              Expanded(
                child: TabBarView(children: [_todayTab(), _scheduledTab()]),
              ),
              AddTaskBar(
                controller: _addController,
                hintText: _board.hasTodaySlot
                    ? 'Capture a new task…'
                    : 'Today is full · adds to Upcoming',
                onSubmit: _addTask,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.pageMargin,
      AppSpacing.gutterXl,
      AppSpacing.pageMargin,
      AppSpacing.gutterLg,
    ),
    child: Column(
      spacing: AppSpacing.gutterLg,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Builder(
          builder: (context) => TodayHeader(
            greeting: greetingFor(DateTime.now()),
            dateLabel: todayDateLabel(),
            progress: _board.todayProgress,
            onMenu: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        const SegmentedTabs(),
      ],
    ),
  );

  Widget _todayTab() => _taskList(
    _board.today,
    emptyText: 'Nothing for today.\nAdd a task below!',
  );

  Widget _scheduledTab() => _taskList(
    _board.scheduled,
    emptyText: 'Nothing upcoming.\nTasks added while Today is full wait here.',
    header: SlotBanner(freeSlots: _board.freeTodaySlots),
  );

  Widget _taskList(
    List<Task> tasks, {
    required String emptyText,
    Widget? header,
  }) {
    if (!_loaded) return const Center(child: CircularProgressIndicator());
    return TaskListView(
      tasks: tasks,
      emptyText: emptyText,
      header: header,
      onDelete: _deleteTask,
      itemBuilder: _card,
    );
  }

  Widget _card(Task task) => TaskCard(
    task: task,
    canMoveToToday: _board.hasTodaySlot,
    actions: TaskCardActions(
      onToggleDone: () => _toggleDone(task),
      onEdit: () => _editTitle(task),
      onOpenAi: () => _openConversation(_nextConversation(task)),
      onOpenHistory: () => _openConversation(_latestConversation(task)),
      onMoveToToday: () => _moveToToday(task),
      onOpen: () => _openDetails(task),
    ),
  );
}
