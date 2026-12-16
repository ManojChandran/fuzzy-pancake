import 'package:flutter/material.dart';

import 'app_colors.dart';

ThemeData buildAppTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: _colorScheme,
  scaffoldBackgroundColor: AppColors.canvas,
  appBarTheme: _appBarTheme,
  cardTheme: _cardTheme(),
  dividerTheme: const DividerThemeData(color: AppColors.hairline),
  tabBarTheme: _tabBarTheme,
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: AppColors.brand,
    linearTrackColor: AppColors.fill,
  ),
  dialogTheme: _dialogTheme(),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(shape: _roundedShape(8)),
  ),
  inputDecorationTheme: _inputDecorationTheme(),
);

const _colorScheme = ColorScheme.light(
  primary: AppColors.brand,
  onPrimary: Colors.white,
  primaryContainer: AppColors.brandSoft,
  onPrimaryContainer: AppColors.ink,
  secondary: AppColors.inkMuted,
  onSecondary: Colors.white,
  secondaryContainer: AppColors.brandSoft,
  onSecondaryContainer: AppColors.brand,
  error: AppColors.priorityHigh,
  onError: Colors.white,
  surface: AppColors.canvas,
  onSurface: AppColors.ink,
  onSurfaceVariant: AppColors.inkMuted,
  surfaceContainerHighest: AppColors.fill,
  outline: Color(0xFFC9C4BE),
  outlineVariant: AppColors.hairline,
  inversePrimary: Color(0xFFFFADA4),
);

const _appBarTheme = AppBarTheme(
  backgroundColor: AppColors.canvas,
  foregroundColor: AppColors.ink,
  elevation: 0,
  scrolledUnderElevation: 0,
  surfaceTintColor: Colors.transparent,
  centerTitle: false,
  titleTextStyle: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  ),
);

const _tabBarTheme = TabBarThemeData(
  labelColor: AppColors.brand,
  unselectedLabelColor: AppColors.inkMuted,
  indicatorColor: AppColors.brand,
  dividerColor: AppColors.hairline,
  labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  unselectedLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
);

CardThemeData _cardTheme() => CardThemeData(
  color: Colors.white,
  elevation: 0,
  surfaceTintColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
    side: const BorderSide(color: AppColors.hairline),
  ),
);

DialogThemeData _dialogTheme() => DialogThemeData(
  backgroundColor: Colors.white,
  surfaceTintColor: Colors.transparent,
  shape: _roundedShape(14),
);

InputDecorationTheme _inputDecorationTheme() => InputDecorationTheme(
  border: _outline(AppColors.hairline),
  enabledBorder: _outline(AppColors.hairline),
  focusedBorder: _outline(AppColors.brand, width: 1.5),
);

RoundedRectangleBorder _roundedShape(double radius) =>
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

OutlineInputBorder _outline(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: width),
    );
