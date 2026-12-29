import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/app.dart';
import 'package:hello_world/models/theme_choice.dart';
import 'package:hello_world/services/stage_reminders.dart';
import 'package:hello_world/services/theme_controller.dart';
import 'package:hello_world/theme/app_colors.dart';
import 'package:hello_world/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
}

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

void main() {
  test('an unknown saved name falls back to System', () {
    expect(AppThemeChoice.fromName('dark'), AppThemeChoice.dark);
    expect(AppThemeChoice.fromName('neon'), AppThemeChoice.system);
    expect(AppThemeChoice.fromName(null), AppThemeChoice.system);
  });

  test('the choice is saved and loaded again', () async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController().select(AppThemeChoice.dark);
    final reloaded = ThemeController();
    await reloaded.load();
    expect(reloaded.choice, AppThemeChoice.dark);
  });

  test('the dark theme uses the dark scheme and its own green set', () {
    final theme = buildAppTheme(brightness: Brightness.dark);
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.surface, darkColorScheme.surface);
    expect(theme.extension<AppExtraColors>(), AppExtraColors.dark);
  });

  testWidgets('picking Dark in Settings switches the app and is remembered', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MyApp(reminders: StageReminders(const SilentReminderBackend())),
    );
    await tester.pumpAndSettle();
    await _openSettings(tester);
    expect(find.text('Appearance'), findsOneWidget);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.light);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_v1'), 'dark');
  });

  testWidgets('a saved Dark choice is applied when the app starts', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'theme_v1': 'dark'});
    await tester.pumpWidget(
      MyApp(reminders: StageReminders(const SilentReminderBackend())),
    );
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.dark);
  });
}
