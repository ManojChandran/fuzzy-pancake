import 'package:flutter/material.dart';

import '../models/task.dart';
import '../models/task_comment.dart';
import '../services/ai_protocol.dart';
import '../services/chat_model.dart';
import '../widgets/chat_banners.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/stage_chip.dart';

/// How one AI conversation works: how to ask, how to read the reply, and how
/// to apply the result to the task. [T] is what the conversation produces.
class AiSession<T> {
  const AiSession({
    required this.title,
    required this.completionText,
    required this.comments,
    required this.ask,
    required this.parse,
    required this.apply,
    required this.isFinished,
    required this.summary,
  });

  final String title;
  final String completionText;
  final List<TaskComment> comments;

  /// Sends the conversation so far and returns the AI's next reply.
  final Future<String> Function() ask;

  /// Reads a reply. Null means the conversation is not finished yet.
  final T? Function(String reply) parse;

  /// Applies a finished result to the task. False if the task refused it.
  final bool Function(T outcome) apply;

  /// Derived from the task, so a finished conversation is read-only.
  final bool Function() isFinished;

  /// What was recorded on the task, shown once the conversation is finished.
  final Widget Function() summary;
}

/// A full-screen conversation between the user and the AI coach about one
/// task. The AI decides when it is finished; the user cannot change the stage.
class AiChatPage<T> extends StatefulWidget {
  const AiChatPage({
    super.key,
    required this.task,
    required this.session,
    required this.onChanged,
  });

  final Task task;
  final AiSession<T> session;

  /// Called after the task itself changed, so the caller can refresh.
  final VoidCallback onChanged;

  @override
  State<AiChatPage<T>> createState() => _AiChatPageState<T>();
}

class _AiChatPageState<T> extends State<AiChatPage<T>> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _loading = false;
  String? _error;

  AiSession<T> get _session => widget.session;

  @override
  void initState() {
    super.initState();
    if (_session.comments.isEmpty && !_session.isFinished()) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _askAi());
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _askAi() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _handleReply(await _session.ask());
    } on GeminiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    _scrollToBottom();
  }

  void _handleReply(String reply) {
    _session.comments.add(
      TaskComment(
        author: CommentAuthor.ai,
        text: AiProtocol.displayText(reply),
      ),
    );
    final outcome = _session.parse(reply);
    if (outcome != null && _session.apply(outcome)) widget.onChanged();
  }

  Future<void> _sendReply() async {
    final text = _input.text.trim();
    if (text.isEmpty || _loading || _session.isFinished()) return;
    _session.comments.add(TaskComment(author: CommentAuthor.user, text: text));
    _input.clear();
    setState(() {});
    _scrollToBottom();
    await _askAi();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final finished = _session.isFinished();
    return Scaffold(
      appBar: _appBar(context),
      body: Column(
        children: [
          if (finished) ...[
            CompletionBanner(text: _session.completionText),
            _session.summary(),
          ],
          Expanded(child: _thread()),
          if (_loading) const TypingIndicator(),
          if (_error != null) ErrorBanner(message: _error!, onRetry: _askAi),
          if (finished)
            const _BackToTasksButton()
          else
            ChatInputBar(
              controller: _input,
              sending: _loading,
              onSend: _sendReply,
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _appBar(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_session.title, style: const TextStyle(fontSize: 16)),
          Text(
            widget.task.title,
            style: TextStyle(fontSize: 12, color: muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(child: StageBadge(stage: widget.task.stage)),
        ),
      ],
    );
  }

  Widget _thread() {
    final comments = _session.comments;
    if (comments.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      itemCount: comments.length,
      itemBuilder: (_, index) => ChatBubble(comment: comments[index]),
    );
  }
}

class _BackToTasksButton extends StatelessWidget {
  const _BackToTasksButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: FilledButton.icon(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back),
        label: const Text('Back to Tasks'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      ),
    );
  }
}
