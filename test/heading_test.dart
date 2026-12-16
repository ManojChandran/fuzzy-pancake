import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/pages/todo_page.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the date under the title is "Weekday, Mon day"', () {
    expect(todayDateLabel(DateTime(2026, 12, 16)), 'Wednesday, Dec 16');
    expect(todayDateLabel(DateTime(2031, 6, 3)), 'Tuesday, Jun 3');
  });

  testWidgets('the header shows "Today" and the date', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const TodoPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text(todayDateLabel()), findsOneWidget);
    // The title and the "Today" tab both say Today.
    expect(find.text('Today'), findsNWidgets(2));
  });
}
