import 'package:flutter/material.dart';

/// The light colour scheme from the "Clarity Todo" design.
const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF962313),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFB83B28),
  onPrimaryContainer: Color(0xFFFFDFD9),
  secondary: Color(0xFF8F4B40),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFFEA899),
  onSecondaryContainer: Color(0xFF793B30),
  tertiary: Color(0xFF005572),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFE2F3FF),
  onTertiaryContainer: Color(0xFF003548),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF93000A),
  surface: Color(0xFFFFF8F4),
  onSurface: Color(0xFF1E1B18),
  surfaceDim: Color(0xFFE0D9D3),
  surfaceBright: Color(0xFFFFF8F4),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFFAF2ED),
  surfaceContainer: Color(0xFFF4ECE7),
  surfaceContainerHigh: Color(0xFFEEE7E1),
  surfaceContainerHighest: Color(0xFFE9E1DC),
  onSurfaceVariant: Color(0xFF59413D),
  outline: Color(0xFF8C716C),
  outlineVariant: Color(0xFFE0BFB9),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFF33302C),
  onInverseSurface: Color(0xFFF7EFEA),
  inversePrimary: Color(0xFFFFB4A6),
);

/// Colours from the design that Flutter's [ColorScheme] has no slot for:
/// the green "success" set, and the peach surface-variant tone.
class AppExtraColors extends ThemeExtension<AppExtraColors> {
  const AppExtraColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.surfaceVariant,
  });

  static const light = AppExtraColors(
    success: Color(0xFF1E6B43),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFE2F3E9),
    onSuccessContainer: Color(0xFF114228),
    surfaceVariant: Color(0xFFFEDBD5),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color surfaceVariant;

  @override
  AppExtraColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? surfaceVariant,
  }) => AppExtraColors(
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    surfaceVariant: surfaceVariant ?? this.surfaceVariant,
  );

  @override
  AppExtraColors lerp(AppExtraColors? other, double t) {
    if (other == null) return this;
    return AppExtraColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
    );
  }
}

/// Short access to the theme's colours from any widget.
extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  AppExtraColors get extraColors => Theme.of(this).extension<AppExtraColors>()!;
}
