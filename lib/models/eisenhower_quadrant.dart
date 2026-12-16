/// The four Eisenhower matrix quadrants the Reflect stage sorts a task into.
enum EisenhowerQuadrant {
  doNow(
    label: 'Do',
    description: 'Urgent & Important — do this now',
    movesToEngage: true,
  ),
  schedule(
    label: 'Schedule',
    description: 'Not Urgent & Important — plan a time for it',
    movesToEngage: true,
  ),
  delegate(
    label: 'Delegate',
    description: 'Urgent & Not Important — hand it off',
    movesToEngage: false,
  ),
  eliminate(
    label: 'Eliminate',
    description: 'Not Urgent & Not Important — drop it',
    movesToEngage: false,
  );

  const EisenhowerQuadrant({
    required this.label,
    required this.description,
    required this.movesToEngage,
  });

  final String label;
  final String description;

  /// Only Do and Schedule continue to the Engage stage.
  final bool movesToEngage;
}
