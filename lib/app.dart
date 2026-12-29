import 'package:flutter/material.dart';
import 'models/theme_choice.dart';
import 'pages/todo_page.dart';
import 'services/ai_coach.dart';
import 'services/local_reminder_backend.dart';
import 'services/stage_reminders.dart';
import 'services/task_store.dart';
import 'services/theme_controller.dart';
import 'theme/app_theme.dart';

/// The root widget: theme plus the task screen.
class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.store = const TaskStore(),
    this.coach,
    this.themeController,
    this.reminders,
  });

  final TaskStore store;

  /// The AI coach. Defaults to one that talks to Gemini.
  final AiCoach? coach;

  /// The chosen theme. Defaults to one saved in shared_preferences.
  final ThemeController? themeController;

  /// Stage reminder notifications. Defaults to the device's notifications.
  final StageReminders? reminders;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ThemeController _theme =
      widget.themeController ?? ThemeController();
  late final StageReminders _reminders =
      widget.reminders ?? StageReminders(LocalReminderBackend());

  @override
  void initState() {
    super.initState();
    if (widget.themeController == null) _theme.load();
  }

  @override
  void dispose() {
    if (widget.themeController == null) _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _theme,
      builder: (context, _) => MaterialApp(
        title: "Let's do",
        theme: buildAppTheme(),
        darkTheme: buildAppTheme(brightness: Brightness.dark),
        themeMode: switch (_theme.choice) {
          AppThemeChoice.light => ThemeMode.light,
          AppThemeChoice.dark => ThemeMode.dark,
          AppThemeChoice.system => ThemeMode.system,
        },
        home: TodoPage(
          store: widget.store,
          coach: widget.coach,
          themeController: _theme,
          reminders: _reminders,
        ),
      ),
    );
  }
}
