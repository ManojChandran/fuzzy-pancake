/// The Getting Things Done stages, in the order a task passes through.
///
/// After Reflect a task ends in one of two places: [engage] when the user
/// does it, or [delegate] when someone else does.
enum GtdStage {
  capture(
    label: 'Capture',
    actionLabel: 'Clarify with AI',
    meaning: 'Newly added, not yet processed',
  ),
  clarify(
    label: 'Clarify',
    actionLabel: 'Organize with AI',
    meaning: 'Defining what needs to happen',
  ),
  organize(
    label: 'Organize',
    actionLabel: 'Reflect with AI',
    meaning: 'Assigned a place and priority',
  ),
  reflect(
    label: 'Reflect',
    actionLabel: 'Reflect',
    meaning: 'Placed in the Eisenhower matrix',
  ),
  engage(
    label: 'Engage',
    actionLabel: 'Engage',
    meaning: 'Actively being worked on',
  ),
  delegate(
    label: 'Delegate',
    actionLabel: 'Delegate',
    meaning: 'Handed to someone else',
  );

  const GtdStage({
    required this.label,
    required this.actionLabel,
    required this.meaning,
  });

  final String label;

  /// One line saying what the stage means.
  final String meaning;

  /// Text for the chip when the next step is an AI conversation.
  final String actionLabel;

  /// True while an AI conversation can still move the task forward.
  bool get isAiActionable => index <= GtdStage.organize.index;

  /// True when this stage comes at or after [other].
  bool isAtLeast(GtdStage other) => index >= other.index;
}
