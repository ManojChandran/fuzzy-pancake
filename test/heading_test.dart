import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/pages/todo_page.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:hello_world/widgets/today_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the date under the title is "Weekday, Mon day"', () {
    expect(todayDateLabel(DateTime(2026, 12, 16)), 'Wednesday, Dec 16');
    expect(todayDateLabel(DateTime(2031, 6, 3)), 'Tuesday, Jun 3');
  });

  test('the greeting follows the hour of the day', () {
    String at(int hour, [int minute = 0]) =>
        greetingFor(DateTime(2031, 6, 3, hour, minute));
    expect(at(5), 'Good morning');
    expect(at(11, 59), 'Good morning');
    expect(at(12), 'Good afternoon');
    expect(at(16, 59), 'Good afternoon');
    expect(at(17), 'Good evening');
    expect(at(23), 'Good evening');
    expect(at(0), 'Good evening');
    expect(at(4, 59), 'Good evening');
  });

  testWidgets('the header shows a greeting and the date', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const TodoPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text(todayDateLabel()), findsOneWidget);
    expect(find.text(greetingFor(DateTime.now())), findsOneWidget);
    // Only the tab says Today now.
    expect(find.text('Today'), findsOneWidget);
  });
}
