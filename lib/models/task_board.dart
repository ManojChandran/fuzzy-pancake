import 'task.dart';

/// How many open (not completed) tasks Today can hold.
const int maxTodayTasks = 10;

/// How much of Today is done.
class TodayProgress {
  const TodayProgress({required this.completed, required this.total});

  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : completed / total;
  int get percent => (fraction * 100).round();
}

/// All tasks, and the rules for which tab each one lives in.
///
/// Completed tasks do not use up a Today slot, so finishing a task frees one.
class TaskBoard {
  TaskBoard([Iterable<Task> tasks = const []]) : _tasks = List.of(tasks);

  final List<Task> _tasks;

  List<Task> get all => List.unmodifiable(_tasks);
  List<Task> get today => _tasks.where((t) => t.inToday).toList();
  List<Task> get scheduled => _tasks.where((t) => !t.inToday).toList();

  TodayProgress get todayProgress {
    final tasks = today;
    return TodayProgress(
      completed: tasks.where((t) => t.isDone).length,
      total: tasks.length,
    );
  }

  int get openTodayCount => _tasks.where((t) => t.inToday && !t.isDone).length;
  int get freeTodaySlots => maxTodayTasks - openTodayCount;
  bool get hasTodaySlot => freeTodaySlots > 0;

  void replaceAll(Iterable<Task> tasks) {
    _tasks
      ..clear()
      ..addAll(tasks);
  }

  /// Adds a task to Today when there is room, otherwise to Scheduled.
  Task add(String title) {
    final task = Task(title: title)..inToday = hasTodaySlot;
    _tasks.add(task);
    return task;
  }

  void remove(Task task) => _tasks.remove(task);

  /// Moves a Scheduled task into Today. False if it is already there or
  /// Today has no free slot.
  bool moveToToday(Task task) {
    if (task.inToday || !hasTodaySlot) return false;
    task.inToday = true;
    return true;
  }

  /// Re-opening a finished Today task takes a slot, so it needs one free.
  bool canToggleDone(Task task) =>
      !(task.isDone && task.inToday && !hasTodaySlot);

  /// Flips the done state. False when re-opening is not allowed.
  bool toggleDone(Task task) {
    if (!canToggleDone(task)) return false;
    task.isDone = !task.isDone;
    return true;
  }
}
