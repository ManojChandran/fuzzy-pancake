import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text.dart';

/// The app theme for [brightness]: the design's light or dark token set.
ThemeData buildAppTheme({Brightness brightness = Brightness.light}) {
  final dark = brightness == Brightness.dark;
  final scheme = dark ? darkColorScheme : lightColorScheme;
  final textTheme = buildTextTheme();
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Lato',
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [dark ? AppExtraColors.dark : AppExtraColors.light],
    appBarTheme: _appBarTheme(scheme, textTheme),
    cardTheme: _cardTheme(scheme),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
    ),
    dialogTheme: _dialogTheme(scheme),
    inputDecorationTheme: _inputDecorationTheme(scheme),
  );
}

AppBarTheme _appBarTheme(ColorScheme scheme, TextTheme text) => AppBarTheme(
  backgroundColor: scheme.surface,
  foregroundColor: scheme.onSurface,
  elevation: 0,
  scrolledUnderElevation: 0,
  surfaceTintColor: Colors.transparent,
  centerTitle: false,
  titleTextStyle: text.headlineMedium?.copyWith(color: scheme.onSurface),
);

CardThemeData _cardTheme(ColorScheme scheme) => CardThemeData(
  color: scheme.surfaceContainerLowest,
  elevation: 0,
  margin: EdgeInsets.zero,
  surfaceTintColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
    side: BorderSide(color: scheme.outlineVariant),
  ),
);

DialogThemeData _dialogTheme(ColorScheme scheme) => DialogThemeData(
  backgroundColor: scheme.surfaceContainerLowest,
  surfaceTintColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.lg),
  ),
);

InputDecorationTheme _inputDecorationTheme(ColorScheme scheme) =>
    InputDecorationTheme(
      border: _outline(scheme.outlineVariant),
      enabledBorder: _outline(scheme.outlineVariant),
      focusedBorder: _outline(scheme.primary, width: 1.5),
    );

OutlineInputBorder _outline(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.base),
      borderSide: BorderSide(color: color, width: width),
    );
