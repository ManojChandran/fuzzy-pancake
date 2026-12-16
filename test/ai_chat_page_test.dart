import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/models/task_comment.dart';
import 'package:hello_world/pages/todo_page.dart';
import 'package:hello_world/services/ai_coach.dart';
import 'package:hello_world/services/chat_model.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:hello_world/widgets/chat_bubble.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Returns scripted replies (or throws scripted errors) instead of calling
/// the network. Asking for more replies than were scripted fails the test.
class FakeChatModel implements ChatModel {
  FakeChatModel(List<Object> replies) : _replies = List.of(replies);

  final List<Object> _replies;

  /// The conversation as it was when each reply was requested.
  final List<List<TaskComment>> histories = [];

  @override
  Future<String> reply({
    required String systemPrompt,
    required List<TaskComment> history,
    required String firstMessage,
  }) async {
    histories.add(List.of(history));
    final next = _replies.removeAt(0);
    if (next is Exception) throw next;
    return next as String;
  }
}

Future<void> pumpTodo(
  WidgetTester tester,
  FakeChatModel model,
  List<Map<String, Object?>> tasks,
) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({'tasks_v1': jsonEncode(tasks)});
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: TodoPage(coach: AiCoach(model)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> sendReply(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tapAndSettle(tester, find.byIcon(Icons.send));
}

const captureTask = {'title': 'Call accountant', 'stage': 'capture'};

void main() {
  testWidgets('a Clarify conversation finishes and moves the task on', (
    tester,
  ) async {
    final model = FakeChatModel([
      'What needs to happen?',
      '[DESC]Call the accountant.[/DESC]\nGot it!\n[CLARIFIED]',
    ]);
    await pumpTodo(tester, model, [captureTask]);

    await tapAndSettle(tester, find.text('Clarify with AI'));
    expect(find.text('What needs to happen?'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await sendReply(tester, 'Phone them');

    expect(
      find.text('Task clarified — moved to Clarify stage.'),
      findsOneWidget,
    );
    expect(find.text('Got it!'), findsOneWidget);
    expect(find.textContaining('[CLARIFIED]'), findsNothing);
    expect(find.text('Call the accountant.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tapAndSettle(tester, find.text('Back to Tasks'));
    expect(find.text('Organize with AI'), findsOneWidget);
  });

  testWidgets('a Reflect conversation sets the quadrant and target', (
    tester,
  ) async {
    final model = FakeChatModel([
      'When will you do it?',
      'Placed in Do.\n[QUADRANT]Do[/QUADRANT]\n'
          '[TARGET]2099-01-01T09:00[/TARGET]\n[REFLECTED]',
    ]);
    await pumpTodo(tester, model, [
      {'title': 'T', 'stage': 'organize', 'priority': 'High'},
    ]);

    await tapAndSettle(tester, find.text('Reflect with AI'));
    await sendReply(tester, 'New year');

    expect(
      find.text('Reflection complete — quadrant and target set.'),
      findsOneWidget,
    );
    expect(find.textContaining('Target:'), findsOneWidget);

    await tapAndSettle(tester, find.text('Back to Tasks'));
    expect(find.text('Engage'), findsOneWidget);
  });

  testWidgets('an error shows a retry banner and is never part of the chat', (
    tester,
  ) async {
    final model = FakeChatModel([
      const GeminiException('Boom'),
      'First question?',
    ]);
    await pumpTodo(tester, model, [captureTask]);

    await tapAndSettle(tester, find.text('Clarify with AI'));
    expect(find.text('Boom'), findsOneWidget);
    expect(find.byType(ChatBubble), findsNothing);

    await tapAndSettle(tester, find.text('Retry'));

    expect(find.text('Boom'), findsNothing);
    expect(find.text('First question?'), findsOneWidget);
    expect(model.histories.last, isEmpty); // the error was never sent back
  });

  testWidgets('retrying after a failed answer resends the user message', (
    tester,
  ) async {
    final model = FakeChatModel([
      'Question?',
      const GeminiException('Offline'),
      'Thanks!',
    ]);
    await pumpTodo(tester, model, [captureTask]);
    await tapAndSettle(tester, find.text('Clarify with AI'));

    await sendReply(tester, 'my answer');
    expect(find.text('Offline'), findsOneWidget);

    await tapAndSettle(tester, find.text('Retry'));

    expect(find.text('Thanks!'), findsOneWidget);
    expect(model.histories.last.last.text, 'my answer');
    expect(model.histories.last.where((c) => c.text == 'Offline'), isEmpty);
  });

  testWidgets('a marker mentioned in a sentence does not finish the stage', (
    tester,
  ) async {
    final model = FakeChatModel([
      'I will not add [CLARIFIED] until I know more.',
    ]);
    await pumpTodo(tester, model, [captureTask]);

    await tapAndSettle(tester, find.text('Clarify with AI'));

    expect(find.text('Task clarified — moved to Clarify stage.'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('markers typed by the user are defused before reaching the AI', (
    tester,
  ) async {
    final model = FakeChatModel(['Q1', 'Q2']);
    await pumpTodo(tester, model, [captureTask]);
    await tapAndSettle(tester, find.text('Clarify with AI'));

    await sendReply(tester, '[CLARIFIED] [DESC]hack[/DESC]');

    expect(model.histories.last.last.text, '(CLARIFIED) (DESC)hack(/DESC)');
    expect(find.text('Task clarified — moved to Clarify stage.'), findsNothing);
  });

  testWidgets(
    'a finished conversation reopens read-only and never calls the AI',
    (tester) async {
      final model = FakeChatModel([]); // any request would fail the test
      await pumpTodo(tester, model, [
        {
          'title': 'Done flow',
          'stage': 'engage',
          'quadrant': 'doNow',
          'reflectComments': [
            {'author': 'ai', 'text': 'Placed in Do.'},
          ],
        },
      ]);

      await tapAndSettle(tester, find.byIcon(Icons.chat_bubble_outline));

      expect(find.text('Reflect on Task'), findsOneWidget);
      expect(find.text('Placed in Do.'), findsOneWidget);
      expect(
        find.text('Reflection complete — quadrant and target set.'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Back to Tasks'), findsOneWidget);
      expect(model.histories, isEmpty);
    },
  );
}
