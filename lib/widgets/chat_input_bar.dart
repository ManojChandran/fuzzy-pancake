import 'package:flutter/material.dart';

import '../theme/pill_input.dart';
import 'dock_bar.dart';

/// The reply box at the bottom of an AI conversation.
class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  /// Longest reply the user can type.
  static const maxReplyLength = 500;

  final TextEditingController controller;

  /// True while the AI is answering, which blocks sending another reply.
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return DockBar(
      actionIcon: Icons.send,
      actionTooltip: 'Send reply',
      onAction: sending ? null : onSend,
      field: TextField(
        controller: controller,
        onSubmitted: (_) => onSend(),
        maxLines: null,
        maxLength: maxReplyLength,
        decoration: pillInputDecoration(
          Theme.of(context).colorScheme,
          hintText: 'Reply to AI…',
        ),
      ),
    );
  }
}
