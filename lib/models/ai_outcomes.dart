import 'eisenhower_quadrant.dart';

/// What the Clarify conversation produced.
class ClarifyOutcome {
  const ClarifyOutcome({required this.description});

  final String description;
}

/// What the Organize conversation produced.
class OrganizeOutcome {
  const OrganizeOutcome({
    required this.nextAction,
    required this.dependencies,
    required this.priority,
    this.subtasks = const [],
  });

  final String nextAction;
  final String dependencies;
  final String priority;

  /// The steps the AI and the user agreed on. Empty for a single-step task.
  final List<String> subtasks;
}

/// What the Reflect conversation produced.
class ReflectOutcome {
  const ReflectOutcome({
    required this.quadrant,
    required this.target,
    required this.targetHasTime,
    this.delegateTo = '',
    this.delegateContact = '',
  });

  final EisenhowerQuadrant quadrant;

  /// When the user plans to do the task, or follow up on it. Null for
  /// Eliminate, and for Delegate when no follow-up date was given.
  final DateTime? target;

  /// False when only a date was given.
  final bool targetHasTime;

  /// Who will do the task instead of the user. Empty when the user keeps it.
  /// "Not chosen yet" when the task is for someone, but nobody is picked.
  final String delegateTo;

  /// How to reach that person (phone, email or handle), as the user gave it.
  /// Empty when not given. The app never uses it; the user does the follow-up.
  final String delegateContact;
}
