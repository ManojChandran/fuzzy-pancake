import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/pages/todo_page.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpTodo(WidgetTester tester, {required String title}) async {
  SharedPreferences.setMockInitialValues({
    'tasks_v1': '[{"title":"$title","stage":"capture"}]',
  });
  await tester.pumpWidget(
    MaterialApp(theme: buildAppTheme(), home: const TodoPage()),
  );
  await tester.pumpAndSettle();
}

Finder dialogField() => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.byType(TextField),
);

void main() {
  testWidgets('saving the edit dialog renames the task without errors', (
    tester,
  ) async {
    await pumpTodo(tester, title: 'Old title');

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(dialogField(), 'New title');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('New title'), findsOneWidget);
    expect(find.text('Old title'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('cancelling the edit dialog keeps the title', (tester) async {
    await pumpTodo(tester, title: 'Keep me');

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(dialogField(), 'Changed');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Keep me'), findsOneWidget);
  });

  testWidgets('an empty title is ignored', (tester) async {
    await pumpTodo(tester, title: 'Stay');

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(dialogField(), '   ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Stay'), findsOneWidget);
  });
}
