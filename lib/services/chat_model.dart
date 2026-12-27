import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/task_comment.dart';
import 'api_key_store.dart';

/// A problem talking to the AI, with a message that is safe to show the user.
class GeminiException implements Exception {
  const GeminiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Sends a conversation to an AI model and returns its next reply.
abstract interface class ChatModel {
  /// [firstMessage] is sent when [history] is still empty.
  Future<String> reply({
    required String systemPrompt,
    required List<TaskComment> history,
    required String firstMessage,
  });
}

/// [ChatModel] backed by Google Gemini, using the key from [ApiKeyStore].
class GeminiChatModel implements ChatModel {
  GeminiChatModel({this.keyStore = const ApiKeyStore()});

  static const _modelName = 'gemini-3.5-flash-lite';

  final ApiKeyStore keyStore;

  @override
  Future<String> reply({
    required String systemPrompt,
    required List<TaskComment> history,
    required String firstMessage,
  }) async {
    final model = GenerativeModel(
      model: _modelName,
      apiKey: await _requireKey(),
      systemInstruction: Content.system(systemPrompt),
    );
    return _generate(model, _toContents(history, firstMessage));
  }

  Future<String> _requireKey() async {
    final String? key;
    try {
      key = await keyStore.read();
    } on Exception catch (e) {
      debugPrint('Could not read the API key: $e');
      throw const GeminiException('Could not read the saved API key.');
    }
    if (key == null || key.isEmpty) {
      throw const GeminiException(
        'No API key set. Add one under Settings > AI API Key in the menu.',
      );
    }
    return key;
  }

  Future<String> _generate(
    GenerativeModel model,
    List<Content> contents,
  ) async {
    try {
      final text = (await model.generateContent(contents)).text;
      if (text == null || text.isEmpty) {
        throw const GeminiException('Gemini returned an empty response.');
      }
      return text.trim();
    } on GenerativeAIException catch (e) {
      throw GeminiException('Gemini error: ${e.message}');
    } on GeminiException {
      rethrow;
    } on Exception catch (e) {
      debugPrint('Gemini request failed: $e');
      throw const GeminiException(
        'Could not reach Gemini. Check your connection and try again.',
      );
    }
  }

  List<Content> _toContents(List<TaskComment> history, String firstMessage) {
    if (history.isEmpty) return [Content.text(firstMessage)];
    return [
      for (final comment in history)
        comment.author == CommentAuthor.ai
            ? Content.model([TextPart(comment.text)])
            : Content.text(comment.text),
    ];
  }
}
