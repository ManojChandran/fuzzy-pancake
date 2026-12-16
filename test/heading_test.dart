import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/pages/todo_page.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('heading is "ToDo: dd/MM/yyyy" with zero-padded day and month', () {
    expect(todoHeading(DateTime(2031, 6, 3)), 'ToDo: 03/06/2031');
    expect(todoHeading(DateTime(2030, 12, 10)), 'ToDo: 10/12/2030');
    expect(todoHeading(DateTime(2030, 1, 31)), 'ToDo: 31/01/2030');
  });

  testWidgets('the app bar shows the heading for today', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const TodoPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text(todoHeading()), findsOneWidget);
  });
}
