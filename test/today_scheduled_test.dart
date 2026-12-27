import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/models/task_board.dart';
import 'package:hello_world/pages/todo_page.dart';
import 'package:hello_world/services/task_store.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:hello_world/widgets/task_checkbox.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds saved tasks, all in the Engage stage so they can be completed: [open] open + [done] completed tasks in Today, and
/// [scheduled] open tasks in Scheduled.
String savedTasks({int open = 0, int done = 0, int scheduled = 0}) {
  final tasks = <Map<String, dynamic>>[
    for (var i = 1; i <= open; i++)
      {'title': 'Open $i', 'inToday': true, 'stage': 'engage'},
    for (var i = 1; i <= done; i++)
      {'title': 'Done $i', 'inToday': true, 'isDone': true, 'stage': 'engage'},
    for (var i = 1; i <= scheduled; i++)
      {'title': 'Later $i', 'inToday': false},
  ];
  return jsonEncode(tasks);
}

Future<void> pumpTodo(WidgetTester tester, String saved) async {
  // Tall screen so every card is built.
  tester.view.physicalSize = const Size(800, 9000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({'tasks_v1': saved});
  await tester.pumpWidget(
    MaterialApp(theme: buildAppTheme(), home: const TodoPage()),
  );
  await tester.pumpAndSettle();
}

Future<void> openTab(WidgetTester tester, String name) async {
  await tester.tap(find.widgetWithText(Tab, name));
  await tester.pumpAndSettle();
}

Future<void> addTask(WidgetTester tester, String title) async {
  await tester.enterText(find.byType(TextField), title);
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
}

/// Every "Move to Today" button currently on screen.
List<ButtonStyleButton> moveButtons(WidgetTester tester) => tester
    .widgetList<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Move to Today'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    )
    .toList();

Finder checkboxOf(String title) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
  matching: find.byType(TaskCheckbox),
);

void main() {
  testWidgets('has Today and Scheduled tabs, starting on Today', (
    tester,
  ) async {
    await pumpTodo(tester, savedTasks(open: 1, scheduled: 1));

    expect(find.widgetWithText(Tab, 'Today'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Scheduled'), findsOneWidget);
    expect(find.text('Open 1'), findsOneWidget);
    expect(find.text('Later 1'), findsNothing);

    await openTab(tester, 'Scheduled');
    expect(find.text('Later 1'), findsOneWidget);
    expect(find.text('Open 1'), findsNothing);
  });

  testWidgets('a new task goes to Today while there is room', (tester) async {
    await pumpTodo(tester, savedTasks(open: 3));

    await addTask(tester, 'Fresh task');

    expect(find.text('Fresh task'), findsOneWidget);
    await openTab(tester, 'Scheduled');
    expect(find.text('Fresh task'), findsNothing);
  });

  testWidgets('once Today holds 10 open tasks, new ones go to Scheduled', (
    tester,
  ) async {
    await pumpTodo(tester, savedTasks(open: maxTodayTasks));

    await addTask(tester, 'Overflow task');

    expect(find.text('Today is full — added to Scheduled.'), findsOneWidget);
    expect(find.text('Overflow task'), findsNothing); // not in Today
    await openTab(tester, 'Scheduled');
    expect(find.text('Overflow task'), findsOneWidget);
  });

  testWidgets('completed tasks do not use up Today slots', (tester) async {
    await pumpTodo(tester, savedTasks(open: 9, done: 5));

    await addTask(tester, 'Tenth open task');

    expect(find.text('Tenth open task'), findsOneWidget); // still in Today
  });

  testWidgets('Move to Today is disabled while Today is full', (tester) async {
    await pumpTodo(tester, savedTasks(open: maxTodayTasks, scheduled: 1));
    await openTab(tester, 'Scheduled');

    expect(moveButtons(tester).single.onPressed, isNull);
    expect(
      find.text('Today is full. Complete a task to free a slot.'),
      findsOneWidget,
    );
  });

  testWidgets('completing a Today task lets a Scheduled task move up', (
    tester,
  ) async {
    await pumpTodo(tester, savedTasks(open: maxTodayTasks, scheduled: 2));

    // finish one task in Today
    await tester.tap(checkboxOf('Open 1'));
    await tester.pumpAndSettle();

    await openTab(tester, 'Scheduled');
    expect(moveButtons(tester), hasLength(2));
    expect(moveButtons(tester).every((b) => b.onPressed != null), isTrue);

    // moving the first one fills the freed slot ...
    await tester.tap(find.text('Move to Today').first);
    await tester.pumpAndSettle();
    expect(find.text('Moved to Today.'), findsOneWidget);
    expect(find.text('Later 1'), findsNothing);

    // ... so the other one has to wait again
    expect(find.text('Later 2'), findsOneWidget);
    expect(moveButtons(tester).single.onPressed, isNull);

    await openTab(tester, 'Today');
    expect(find.text('Later 1'), findsOneWidget);
  });

  testWidgets('a finished task cannot be re-opened while Today is full', (
    tester,
  ) async {
    await pumpTodo(tester, savedTasks(open: maxTodayTasks, done: 1));

    await tester.tap(checkboxOf('Done 1'));
    await tester.pumpAndSettle();

    expect(
      find.text('Today is full. Complete another task first.'),
      findsOneWidget,
    );
    expect(tester.widget<TaskCheckbox>(checkboxOf('Done 1')).done, isTrue);
  });

  testWidgets('a task that has not reached Engage cannot be completed', (
    tester,
  ) async {
    await pumpTodo(
      tester,
      jsonEncode([
        {'title': 'Fresh', 'stage': 'capture'},
        {'title': 'Midway', 'stage': 'organize'},
      ]),
    );
    for (final title in ['Fresh', 'Midway']) {
      await tester.tap(checkboxOf(title));
      await tester.pumpAndSettle();
      expect(tester.widget<TaskCheckbox>(checkboxOf(title)).done, isFalse);
    }
    expect(
      find.text(
        'Take it through Clarify, Organize and Reflect with the AI first.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the move is saved', (tester) async {
    await pumpTodo(tester, savedTasks(open: 2, scheduled: 1));
    await openTab(tester, 'Scheduled');

    await tester.tap(find.text('Move to Today'));
    await tester.pumpAndSettle();

    final saved = await const TaskStore().load();
    expect(saved.firstWhere((t) => t.title == 'Later 1').inToday, isTrue);
  });
}
