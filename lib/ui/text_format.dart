/// "1. First\n2. Second" for showing a list of steps in one text.
String numberedList(List<String> items) => [
  for (final (index, item) in items.indexed) '${index + 1}. $item',
].join('\n');
