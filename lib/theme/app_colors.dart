import 'package:flutter/material.dart';

/// The app's colour palette: warm, flat neutrals with a Todoist-style red.
abstract final class AppColors {
  static const brand = Color(0xFFE44332);
  static const brandSoft = Color(0xFFFFEFE5);
  static const ink = Color(0xFF25221E);
  static const inkMuted = Color(0xFF6B655F);
  static const canvas = Color(0xFFFEFDFC);

  /// Inputs, progress tracks and AI chat bubbles.
  static const fill = Color(0xFFF2EFED);

  /// Borders and dividers.
  static const hairline = Color(0xFFEAE6E2);

  static const priorityHigh = Color(0xFFD1453B);
  static const priorityMedium = Color(0xFFEB8909);
  static const priorityLow = Color(0xFF246FE0);
  static const priorityNone = Color(0xFF9A948E);
}

/// Colour of the round checkbox for a priority such as "High".
Color priorityColor(String priority) => switch (priority.trim().toLowerCase()) {
  'high' => AppColors.priorityHigh,
  'medium' => AppColors.priorityMedium,
  'low' => AppColors.priorityLow,
  _ => AppColors.priorityNone,
};
