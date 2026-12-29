import 'package:intl/intl.dart';

import 'ai_outcomes.dart';
import 'eisenhower_quadrant.dart';
import 'gtd_stage.dart';
import 'task_comment.dart';

/// A to-do item and the rules for how it moves through the GTD stages.
///
/// The stage can only change through [markClarified], [markOrganized] and
/// [markReflected]. Each moves the task exactly one step forward and refuses
/// to run in any other stage, so a task can never go backwards.
class Task {
  Task({required this.title, DateTime? createdAt})
    : createdAt = createdAt ?? DateTime.now();

  /// Longest title the user can enter.
  static const maxTitleLength = 100;

  /// Tolerant of missing or unknown fields so older saved data keeps loading.
  factory Task.fromJson(Map<String, dynamic> json) {
    final task =
        Task(
            title: _string(json['title']),
            createdAt: DateTime.tryParse(_string(json['createdAt'])),
          )
          ..isDone = json['isDone'] == true
          .._stage = _stageFrom(json['stage'])
          ..description = _string(json['description'])
          ..nextAction = _string(json['nextAction'])
          ..dependencies = _string(json['dependencies'])
          ..priority = _string(json['priority'])
          ..subtasks = _stringList(json['subtasks'])
          ..delegateTo = _string(json['delegateTo'])
          ..delegateContact = _string(json['delegateContact'])
          ..eisenhowerQuadrant = _quadrantFrom(json['quadrant'])
          ..targetAt = DateTime.tryParse(_string(json['targetAt']))
          ..stageChangedAt =
              DateTime.tryParse(_string(json['stageChangedAt'])) ??
              DateTime.tryParse(_string(json['createdAt'])) ??
              DateTime.now()
          ..targetHasTime = json['targetHasTime'] == true
          ..inToday = json['inToday'] != false;
    // Handed-over tasks saved before the Delegate stage existed were in Engage.
    if (task._stage == GtdStage.engage && task.delegateTo.isNotEmpty) {
      task._stage = GtdStage.delegate;
    }
    task.clarifyComments.addAll(_commentsFrom(json['clarifyComments']));
    task.organizeComments.addAll(_commentsFrom(json['organizeComments']));
    task.reflectComments.addAll(_commentsFrom(json['reflectComments']));
    return task;
  }

  String title;
  bool isDone = false;

  /// Set by the Clarify conversation.
  String description = '';

  /// Set by the Organize conversation.
  String nextAction = '';
  String dependencies = '';
  String priority = '';

  /// The steps the task breaks into, agreed in the Organize conversation.
  List<String> subtasks = [];

  /// Set by the Reflect conversation.
  EisenhowerQuadrant? eisenhowerQuadrant;

  /// Who will do the task instead of the user, if anyone. Set by Reflect.
  String delegateTo = '';

  /// How to reach that person. Only stored; the app never contacts them.
  String delegateContact = '';

  /// When the user plans to do, or follow up on, the task.
  DateTime? targetAt;
  bool targetHasTime = false;

  /// Which tab the task lives in. See [TaskBoard] for the capacity rules.
  bool inToday = true;

  GtdStage _stage = GtdStage.capture;
  GtdStage get stage => _stage;

  /// A task can only be finished once it has been through Clarify, Organize
  /// and Reflect and reached an end stage: Engage (the user's own task) or
  /// Delegate (handed to someone else, and marked done by the user).
  bool get canComplete =>
      _stage == GtdStage.engage || _stage == GtdStage.delegate;

  final DateTime createdAt;

  /// When the task entered its current stage. Starts as [createdAt].
  late DateTime stageChangedAt = createdAt;

  /// How long a task may sit in one stage before the app nudges the user.
  static const nudgeAfter = Duration(minutes: 30);

  /// True while the AI can still move the task forward, so a nudge makes
  /// sense. Engage and finished tasks have no next stage to push to.
  bool get awaitsNextStep => !isDone && stage.isAiActionable;

  /// When the nudge for the current stage is due.
  DateTime get nudgeAt => stageChangedAt.add(nudgeAfter);
  final List<TaskComment> clarifyComments = [];
  final List<TaskComment> organizeComments = [];
  final List<TaskComment> reflectComments = [];

  /// Capture → Clarify. Returns false and changes nothing in any other stage.
  bool markClarified(ClarifyOutcome outcome) {
    if (_stage != GtdStage.capture) return false;
    description = outcome.description;
    _stage = GtdStage.clarify;
    stageChangedAt = DateTime.now();
    return true;
  }

  /// Clarify → Organize. Returns false and changes nothing in any other stage.
  bool markOrganized(OrganizeOutcome outcome) {
    if (_stage != GtdStage.clarify) return false;
    nextAction = outcome.nextAction;
    dependencies = outcome.dependencies;
    priority = outcome.priority;
    subtasks = List.of(outcome.subtasks);
    _stage = GtdStage.organize;
    stageChangedAt = DateTime.now();
    return true;
  }

  /// Organize → Engage for the user's own task, or Delegate when someone else
  /// will do it. Returns false and changes nothing in any other stage.
  bool markReflected(ReflectOutcome outcome) {
    if (_stage != GtdStage.organize) return false;
    eisenhowerQuadrant = outcome.quadrant;
    targetAt = outcome.target;
    targetHasTime = outcome.targetHasTime;
    delegateTo = outcome.delegateTo;
    delegateContact = outcome.delegateContact;
    _stage = outcome.delegateTo.isEmpty ? GtdStage.engage : GtdStage.delegate;
    stageChangedAt = DateTime.now();
    return true;
  }

  /// All comments across all conversations, for the comment count badge.
  List<TaskComment> get allComments => [
    ...clarifyComments,
    ...organizeComments,
    ...reflectComments,
  ];

  /// e.g. "Today · 2:00 PM", "Tomorrow", "Fri, Jun 6". Empty when not set.
  String get targetLabel {
    final target = targetAt;
    if (target == null) return '';
    final day = _dayLabel(target, DateTime.now());
    return targetHasTime
        ? '$day · ${DateFormat('h:mm a').format(target)}'
        : day;
  }

  /// When the task was created: just the time for today ("3:58 PM"),
  /// the date and time for any other day ("Dec 10, 3:58 PM").
  String get createdLabel {
    final now = DateTime.now();
    final sameDay =
        createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
    final pattern = sameDay ? 'h:mm a' : 'MMM d, h:mm a';
    return DateFormat(pattern).format(createdAt);
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'isDone': isDone,
    'stage': _stage.name,
    'description': description,
    'nextAction': nextAction,
    'dependencies': dependencies,
    'priority': priority,
    'subtasks': subtasks,
    'delegateTo': delegateTo,
    'delegateContact': delegateContact,
    'quadrant': eisenhowerQuadrant?.name,
    'targetAt': targetAt?.toIso8601String(),
    'targetHasTime': targetHasTime,
    'inToday': inToday,
    'stageChangedAt': stageChangedAt.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'clarifyComments': _commentsToJson(clarifyComments),
    'organizeComments': _commentsToJson(organizeComments),
    'reflectComments': _commentsToJson(reflectComments),
  };
}

String _string(Object? value) => value is String ? value : '';

List<String> _stringList(Object? value) =>
    value is List ? value.whereType<String>().toList() : [];

/// Older versions finished Delegate and Eliminate tasks at Reflect. Those
/// tasks now count as Engage, so they can be re-opened and finished again.
GtdStage _stageFrom(Object? name) => name == GtdStage.reflect.name
    ? GtdStage.engage
    : GtdStage.values.firstWhere(
        (stage) => stage.name == name,
        orElse: () => GtdStage.capture,
      );

EisenhowerQuadrant? _quadrantFrom(Object? name) =>
    EisenhowerQuadrant.values.where((q) => q.name == name).firstOrNull;

List<TaskComment> _commentsFrom(Object? raw) {
  if (raw is! List) return [];
  return raw
      .whereType<Map<String, dynamic>>()
      .map(TaskComment.fromJson)
      .toList();
}

List<Map<String, dynamic>> _commentsToJson(List<TaskComment> comments) =>
    comments.map((c) => c.toJson()).toList();

String _dayLabel(DateTime date, DateTime now) {
  final days = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  final pattern = date.year == now.year ? 'EEE, MMM d' : 'EEE, MMM d, yyyy';
  return DateFormat(pattern).format(date);
}
