import '../models/gtd_stage.dart';
import '../models/task.dart';

/// One notification to show at [at].
class ReminderRequest {
  const ReminderRequest({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;

  /// Comes back when the user taps the notification. See [reminderPayload].
  final String payload;
}

/// Shows and cancels notifications. The real one talks to the operating
/// system; tests use a fake.
abstract interface class ReminderBackend {
  /// Replaces any notification with the same id.
  Future<void> schedule(ReminderRequest request);

  /// Removes the pending or already shown notification with this id.
  Future<void> cancel(int id);

  /// Payloads of notifications the user tapped while the app was running.
  Stream<String> get taps;

  /// Payload of the notification that started the app, if one did.
  Future<String?> launchPayload();
}

/// A backend that does nothing, for platforms and tests without notifications.
class SilentReminderBackend implements ReminderBackend {
  const SilentReminderBackend();

  @override
  Future<void> schedule(ReminderRequest request) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Stream<String> get taps => const Stream.empty();

  @override
  Future<String?> launchPayload() async => null;
}

/// Identifies a task inside a notification.
String reminderPayload(Task task) => task.createdAt.toIso8601String();

/// Notification id for a task: stable across launches, so a later schedule
/// replaces the earlier one.
int reminderIdFor(Task task) =>
    task.createdAt.millisecondsSinceEpoch & 0x7fffffff;

/// Keeps one notification per waiting task: "this task has been in its stage
/// for 30 minutes, move it on".
///
/// Call [sync] after the tasks change. It schedules a notification for every
/// task that can still be moved forward, replaces it when the task changes
/// stage, and cancels it when the task is finished, reaches Engage or is
/// deleted. A task that is already past its time when first seen is left
/// alone, so opening the app never fires a burst of old reminders.
class StageReminders {
  StageReminders(this._backend, {DateTime Function() clock = DateTime.now})
    : _clock = clock;

  final ReminderBackend _backend;
  final DateTime Function() _clock;

  /// Notification id to the time it was scheduled for.
  final Map<int, DateTime> _scheduled = {};
  bool _cleaned = false;

  Stream<String> get taps => _backend.taps;

  Future<String?> launchPayload() => _backend.launchPayload();

  /// The task a notification payload points to, or null if it is gone.
  Task? taskFor(String payload, Iterable<Task> tasks) {
    for (final task in tasks) {
      if (reminderPayload(task) == payload) return task;
    }
    return null;
  }

  Future<void> sync(Iterable<Task> tasks) async {
    final waiting = {
      for (final task in tasks)
        if (task.awaitsNextStep) reminderIdFor(task): task,
    };
    if (!_cleaned) {
      _cleaned = true;
      // Leftovers from an earlier run for tasks that have since moved on.
      for (final task in tasks) {
        if (!task.awaitsNextStep) await _backend.cancel(reminderIdFor(task));
      }
    }
    for (final id in _scheduled.keys.toList()) {
      if (waiting.containsKey(id)) continue;
      await _backend.cancel(id);
      _scheduled.remove(id);
    }
    for (final entry in waiting.entries) {
      await _syncOne(entry.key, entry.value);
    }
  }

  Future<void> _syncOne(int id, Task task) async {
    final due = task.nudgeAt;
    if (_scheduled[id] == due) return;
    if (_scheduled.containsKey(id)) await _backend.cancel(id);
    _scheduled.remove(id);
    if (!due.isAfter(_clock())) {
      // Too late to schedule. Remember it anyway: its notification may already
      // be showing, and it should go away when the task moves on or is deleted.
      _scheduled[id] = due;
      return;
    }
    await _backend.schedule(
      ReminderRequest(
        id: id,
        at: due,
        title: '"${task.title}" is waiting',
        body: _body(task.stage),
        payload: reminderPayload(task),
      ),
    );
    _scheduled[id] = due;
  }

  String _body(GtdStage stage) {
    final minutes = Task.nudgeAfter.inMinutes;
    final next = switch (stage) {
      GtdStage.capture => 'Tap to clarify it with the AI.',
      GtdStage.clarify => 'Tap to organize it with the AI.',
      _ => 'Tap to reflect on it with the AI.',
    };
    return 'It has been in ${stage.label} for $minutes minutes. $next';
  }
}
