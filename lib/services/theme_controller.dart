import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/theme_choice.dart';

/// Holds the chosen theme, tells listeners when it changes, and saves it in
/// shared_preferences. A failed read or write is logged and the app keeps
/// working with the choice in memory.
class ThemeController extends ChangeNotifier {
  ThemeController({AppThemeChoice initial = AppThemeChoice.system})
    : _choice = initial;

  static const _key = 'theme_v1';

  AppThemeChoice _choice;

  AppThemeChoice get choice => _choice;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _choice = AppThemeChoice.fromName(prefs.getString(_key));
      notifyListeners();
    } on Exception catch (e) {
      debugPrint('Could not load the theme: $e');
    }
  }

  Future<void> select(AppThemeChoice choice) async {
    if (choice == _choice) return;
    _choice = choice;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, choice.name);
    } on Exception catch (e) {
      debugPrint('Could not save the theme: $e');
    }
  }
}
