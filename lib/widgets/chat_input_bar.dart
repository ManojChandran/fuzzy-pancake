import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/pill_input.dart';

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
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Row(
        children: [
          Expanded(child: _field()),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: sending ? null : onSend,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(14),
              shape: const CircleBorder(),
            ),
            child: const Icon(Icons.send, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _field() => TextField(
    controller: controller,
    onSubmitted: (_) => onSend(),
    maxLines: null,
    maxLength: maxReplyLength,
    decoration: pillInputDecoration(
      hintText: 'Reply to AI…',
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      dense: true,
    ),
  );
}
