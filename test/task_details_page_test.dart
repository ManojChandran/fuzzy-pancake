import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/pages/todo_page.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _engaged =
    '{"title":"Buy groceries","stage":"engage","description":"Weekly shop",'
    '"nextAction":"Make a list","dependencies":"None","priority":"High",'
    '"quadrant":"doNow","clarifyComments":[{"author":"ai","text":"Short trip"}]}';

Future<void> _openDetails(WidgetTester tester, String taskJson) async {
  SharedPreferences.setMockInitialValues({'tasks_v1': '[$taskJson]'});
  await tester.pumpWidget(
    MaterialApp(theme: buildAppTheme(), home: const TodoPage()),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Buy groceries'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tapping a card opens the details page with the AI notes', (
    tester,
  ) async {
    await _openDetails(tester, _engaged);
    expect(find.text('Task Details'), findsOneWidget);
    expect(find.text('Weekly shop'), findsOneWidget);
    expect(find.text('Make a list'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.textContaining('Urgent & Important'), findsOneWidget);
    expect(find.text('AI Coach Context (1 messages)'), findsOneWidget);
    expect(find.text('Short trip'), findsOneWidget);
  });

  testWidgets('the AI Insights card lists the subtasks', (tester) async {
    await _openDetails(
      tester,
      '{"title":"Buy groceries","stage":"engage","subtasks":["Make a list","Go shopping"]}',
    );
    expect(find.text('Subtasks (2)'), findsOneWidget);
    expect(find.text('1. Make a list\n2. Go shopping'), findsOneWidget);
  });

  testWidgets('the card shows who it is delegated to and how to reach them', (
    tester,
  ) async {
    await _openDetails(
      tester,
      '{"title":"Buy groceries","stage":"engage","quadrant":"delegate",'
      '"delegateTo":"Priya","delegateContact":"priya@example.com"}',
    );
    expect(find.text('Delegated to'), findsOneWidget);
    expect(find.text('Priya'), findsOneWidget);
    expect(find.text('Contact'), findsOneWidget);
    expect(find.text('priya@example.com'), findsOneWidget);
    expect(find.text('Hand-off'), findsNothing);
  });

  testWidgets('a delegated task is badged Delegate and the strip ends there', (
    tester,
  ) async {
    await _openDetails(
      tester,
      '{"title":"Buy groceries","stage":"delegate","delegateTo":"Priya"}',
    );
    // The stage badge and the last slot of the strip both say Delegate.
    expect(find.text('Delegate'), findsNWidgets(2));
    expect(find.text('Engage'), findsNothing);
    expect(find.text('Handed to someone else'), findsOneWidget);
  });

  testWidgets('an own task is badged Engage and the strip has no Delegate', (
    tester,
  ) async {
    await _openDetails(tester, _engaged);
    expect(find.text('Engage'), findsNWidgets(2));
    expect(find.text('Delegate'), findsNothing);
  });

  testWidgets('a Delegate task can be marked complete', (tester) async {
    await _openDetails(
      tester,
      '{"title":"Buy groceries","stage":"delegate","delegateTo":"Priya"}',
    );
    await tester.tap(find.text('Mark complete'));
    await tester.pumpAndSettle();
    expect(find.text('Reopen'), findsOneWidget);
  });

  testWidgets('without a contact only the name is shown', (tester) async {
    await _openDetails(
      tester,
      '{"title":"Buy groceries","stage":"engage","delegateTo":"Priya"}',
    );
    expect(find.text('Priya'), findsOneWidget);
    expect(find.text('Contact'), findsNothing);
  });

  testWidgets('the lifecycle strip is read-only: tapping a step does nothing', (
    tester,
  ) async {
    await _openDetails(tester, _engaged);
    await tester.tap(find.text('Capture'));
    await tester.pumpAndSettle();
    expect(find.text('Actively being worked on'), findsOneWidget);
  });

  testWidgets(
    'a captured task offers the AI step and says nothing is recorded',
    (tester) async {
      await _openDetails(tester, '{"title":"Buy groceries","stage":"capture"}');
      expect(find.text('Clarify with AI'), findsWidgets);
      expect(find.textContaining('No insights yet'), findsOneWidget);
      expect(find.textContaining('AI Coach Context'), findsNothing);
    },
  );

  testWidgets('Mark complete finishes the task and the dock offers Reopen', (
    tester,
  ) async {
    await _openDetails(tester, _engaged);
    await tester.tap(find.text('Mark complete'));
    await tester.pumpAndSettle();
    expect(find.text('Reopen'), findsOneWidget);
    expect(find.text('Mark complete'), findsNothing);
  });

  testWidgets('Mark complete is disabled until the task reaches Engage', (
    tester,
  ) async {
    await _openDetails(tester, '{"title":"Buy groceries","stage":"clarify"}');
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Mark complete'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('back returns to the list', (tester) async {
    await _openDetails(tester, _engaged);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Task Details'), findsNothing);
    expect(find.text('Today'), findsWidgets);
  });
}
