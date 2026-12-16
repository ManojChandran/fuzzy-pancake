import 'package:flutter/material.dart';

import '../models/task_comment.dart';

/// One message in an AI conversation, with an avatar and sender label.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.comment});

  final TaskComment comment;

  bool get _isUser => comment.author == CommentAuthor.user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: _isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!_isUser) ...[_Avatar(isUser: _isUser), const SizedBox(width: 8)],
          Flexible(
            child: _Message(comment: comment, isUser: _isUser),
          ),
          if (_isUser) ...[const SizedBox(width: 8), _Avatar(isUser: _isUser)],
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.isUser});

  final bool isUser;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 14,
      backgroundColor: isUser
          ? scheme.primaryContainer
          : scheme.secondaryContainer,
      child: Icon(
        isUser ? Icons.person : Icons.auto_awesome,
        size: 14,
        color: isUser ? scheme.onPrimaryContainer : scheme.onSecondaryContainer,
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.comment, required this.isUser});

  final TaskComment comment;
  final bool isUser;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          isUser ? 'You' : 'AI Coach',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        _Bubble(text: comment.text, isUser: isUser),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.isUser});

  final String text;
  final bool isUser;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isUser
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isUser ? 16 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 16),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isUser ? scheme.onPrimaryContainer : scheme.onSurface,
        ),
      ),
    );
  }
}
