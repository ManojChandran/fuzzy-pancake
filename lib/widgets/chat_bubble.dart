import 'package:flutter/material.dart';
import '../models/task_comment.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// One message in an AI conversation: avatar, sender label and a bubble.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.comment});

  static const _maxWidth = 272.0;

  final TaskComment comment;

  bool get _isUser => comment.author == CommentAuthor.user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterLg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: _isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        spacing: AppSpacing.gutterMd,
        children: [
          if (!_isUser) const _Avatar(isUser: false),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: _Message(text: comment.text, isUser: _isUser),
            ),
          ),
          if (_isUser) const _Avatar(isUser: true),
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
    final scheme = context.colors;
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(top: AppSpacing.gutterXs),
      decoration: BoxDecoration(
        color: isUser ? scheme.primary : scheme.tertiaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isUser ? Icons.person : Icons.auto_awesome,
        size: 17,
        color: isUser ? scheme.onPrimary : scheme.onTertiaryContainer,
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.isUser});

  final String text;
  final bool isUser;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      spacing: AppSpacing.gutterXs,
      children: [
        Text(
          isUser ? 'You' : 'AI Coach',
          style: theme.labelMedium?.copyWith(
            color: isUser ? scheme.onSurfaceVariant : scheme.tertiary,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isUser
                ? scheme.surfaceContainer
                : scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Text(
            text,
            style: theme.bodyMedium?.copyWith(color: scheme.onSurface),
          ),
        ),
      ],
    );
  }
}
