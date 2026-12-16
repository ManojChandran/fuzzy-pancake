enum CommentAuthor { ai, user }

/// One message in a task's AI conversation.
class TaskComment {
  TaskComment({required this.author, required this.text, DateTime? createdAt})
    : createdAt = createdAt ?? DateTime.now();

  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
    author: CommentAuthor.values.firstWhere(
      (a) => a.name == json['author'],
      orElse: () => CommentAuthor.ai,
    ),
    text: (json['text'] as String?) ?? '',
    createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? ''),
  );

  final CommentAuthor author;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'author': author.name,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };
}
