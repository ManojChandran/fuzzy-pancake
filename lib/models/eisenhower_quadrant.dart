/// The four Eisenhower matrix quadrants the Reflect stage sorts a task into.
enum EisenhowerQuadrant {
  doNow(
    label: 'Do',
    description: 'Urgent & Important — do this now',
    needsTarget: true,
  ),
  schedule(
    label: 'Schedule',
    description: 'Not Urgent & Important — plan a time for it',
    needsTarget: true,
  ),
  delegate(
    label: 'Delegate',
    description: 'Urgent & Not Important — hand it off',
    needsTarget: false,
  ),
  eliminate(
    label: 'Eliminate',
    description: 'Not Urgent & Not Important — drop it',
    needsTarget: false,
  );

  const EisenhowerQuadrant({
    required this.label,
    required this.description,
    required this.needsTarget,
  });

  final String label;
  final String description;

  /// Do and Schedule need a date to act on; Delegate may have a follow-up
  /// date; Eliminate has none.
  final bool needsTarget;
}
