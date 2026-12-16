import 'package:flutter/material.dart';

import 'app_colors.dart';

/// A borderless, rounded, filled text field style used by the add-task bar
/// and the AI chat reply box.
InputDecoration pillInputDecoration({
  required String hintText,
  required EdgeInsets contentPadding,
  bool dense = false,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(24),
    borderSide: BorderSide.none,
  );
  return InputDecoration(
    hintText: hintText,
    counterText: '',
    filled: true,
    fillColor: AppColors.fill,
    border: border,
    enabledBorder: border,
    disabledBorder: border,
    focusedBorder: border,
    contentPadding: contentPadding,
    isDense: dense,
  );
}
