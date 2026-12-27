/// Which theme the user picked. [system] follows the device setting.
enum AppThemeChoice {
  light('Light'),
  dark('Dark'),
  system('System');

  const AppThemeChoice(this.label);

  final String label;

  /// The saved choice with this name; [system] for anything unknown.
  static AppThemeChoice fromName(String? name) => AppThemeChoice.values
      .firstWhere((c) => c.name == name, orElse: () => AppThemeChoice.system);
}
