/// The five Getting Things Done stages, in the order a task passes through.
enum GtdStage {
  capture(label: 'Capture', actionLabel: 'Clarify with AI'),
  clarify(label: 'Clarify', actionLabel: 'Organize with AI'),
  organize(label: 'Organize', actionLabel: 'Reflect with AI'),
  reflect(label: 'Reflect', actionLabel: 'Reflect'),
  engage(label: 'Engage', actionLabel: 'Engage');

  const GtdStage({required this.label, required this.actionLabel});

  final String label;

  /// Text for the chip when the next step is an AI conversation.
  final String actionLabel;

  /// True while an AI conversation can still move the task forward.
  bool get isAiActionable => index <= GtdStage.organize.index;

  /// True when this stage comes at or after [other].
  bool isAtLeast(GtdStage other) => index >= other.index;
}
