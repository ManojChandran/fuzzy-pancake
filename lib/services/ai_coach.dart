import '../models/task.dart';
import '../models/task_comment.dart';
import 'ai_protocol.dart';
import 'chat_model.dart';
import 'prompts.dart';

/// Runs the three AI conversations (clarify, organize, reflect) for a task.
///
/// Each method returns the AI's next reply for that conversation. Tests give
/// the coach a fake [ChatModel], so no network is needed.
class AiCoach {
  AiCoach(this._model, {DateTime Function() clock = DateTime.now})
    : _clock = clock;

  /// A coach that talks to Google Gemini.
  factory AiCoach.gemini() => AiCoach(GeminiChatModel());

  final ChatModel _model;
  final DateTime Function() _clock;

  Future<String> clarify(Task task) => _model.reply(
    systemPrompt: clarifyPrompt(title: task.title),
    history: _forModel(task.clarifyComments),
    firstMessage: 'Please start clarifying my task.',
  );

  Future<String> organize(Task task) => _model.reply(
    systemPrompt: organizePrompt(
      title: task.title,
      description: task.description,
    ),
    history: _forModel(task.organizeComments),
    firstMessage: 'Please start organizing my task.',
  );

  Future<String> reflect(Task task) => _model.reply(
    systemPrompt: reflectPrompt(
      title: task.title,
      description: task.description,
      nextAction: task.nextAction,
      priority: task.priority,
      now: _clock(),
    ),
    history: _forModel(task.reflectComments),
    firstMessage: 'Please start the reflection on my task.',
  );

  /// The user's own messages are defused so they cannot pose as AI markers.
  List<TaskComment> _forModel(List<TaskComment> comments) => [
    for (final comment in comments)
      comment.author == CommentAuthor.user
          ? TaskComment(
              author: CommentAuthor.user,
              text: AiProtocol.neutralize(comment.text),
              createdAt: comment.createdAt,
            )
          : comment,
  ];
}
