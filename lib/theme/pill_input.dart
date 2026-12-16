import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// A rounded text field style for the capture dock and the AI reply box:
/// soft fill, thin border that turns to the brand colour when focused.
InputDecoration pillInputDecoration(
  ColorScheme scheme, {
  required String hintText,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(color: scheme.onSurfaceVariant),
    counterText: '',
    filled: true,
    fillColor: scheme.surfaceContainerLow,
    border: _border(scheme.outlineVariant),
    enabledBorder: _border(scheme.outlineVariant),
    focusedBorder: _border(scheme.primary),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.gutterLg,
      vertical: 10,
    ),
    isDense: true,
  );
}

OutlineInputBorder _border(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(AppRadius.full),
  borderSide: BorderSide(color: color),
);
