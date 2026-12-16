import 'package:flutter/material.dart';

import 'pages/todo_page.dart';
import 'services/ai_coach.dart';
import 'services/task_store.dart';
import 'theme/app_theme.dart';

/// The root widget: theme plus the task screen.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.store = const TaskStore(), this.coach});

  final TaskStore store;

  /// The AI coach. Defaults to one that talks to Gemini.
  final AiCoach? coach;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Let's do",
      theme: buildAppTheme(),
      home: TodoPage(store: store, coach: coach),
    );
  }
}
