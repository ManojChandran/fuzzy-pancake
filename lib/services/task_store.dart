import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

/// Saves tasks on the device as one JSON string in shared_preferences.
class TaskStore {
  const TaskStore();

  static const _key = 'tasks_v1';
  static const _corruptKey = 'tasks_v1_corrupt';

  Future<List<Task>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      return _decode(raw);
    } on FormatException {
      // Keep the unreadable data aside instead of silently overwriting it.
      await prefs.setString(_corruptKey, raw);
      return [];
    }
  }

  /// Never throws: a failed write is logged and the app keeps working.
  Future<void> save(List<Task> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(tasks.map((task) => task.toJson()).toList());
      await prefs.setString(_key, json);
    } on Exception catch (e) {
      debugPrint('Could not save tasks: $e');
    }
  }

  List<Task> _decode(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) throw const FormatException('Expected a list.');
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Task.fromJson)
        .toList();
  }
}
