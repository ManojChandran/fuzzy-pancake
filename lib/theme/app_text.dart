import 'package:flutter/material.dart';

/// Headings use the serif Newsreader; everything else uses Lato.
const _headingFont = 'Newsreader';
const _bodyFont = 'Lato';

/// Text styles from the design's type scale. Sizes, line heights and letter
/// spacing are the design's (mobile variants for display and headline).
TextTheme buildTextTheme() => TextTheme(
  displayLarge: _heading(32, 38, -0.4),
  headlineLarge: _heading(28, 34, -0.25),
  headlineMedium: _heading(22, 28, -0.15),
  titleLarge: _body(18, 24, 0, FontWeight.w700),
  titleMedium: _body(16, 22, 0, FontWeight.w600),
  bodyLarge: _body(16, 24, 0, FontWeight.w400),
  bodyMedium: _body(14, 20, 0.1, FontWeight.w400),
  labelLarge: _body(14, 18, 0.2, FontWeight.w700),
  labelMedium: _body(12, 16, 0.25, FontWeight.w600),
  labelSmall: _body(11, 14, 0.3, FontWeight.w500),
);

TextStyle _heading(double size, double lineHeight, double spacing) => TextStyle(
  fontFamily: _headingFont,
  fontSize: size,
  height: lineHeight / size,
  letterSpacing: spacing,
  fontWeight: FontWeight.w500,
  fontVariations: const [FontVariation('wght', 500)],
);

TextStyle _body(
  double size,
  double lineHeight,
  double spacing,
  FontWeight weight,
) => TextStyle(
  fontFamily: _bodyFont,
  fontSize: size,
  height: lineHeight / size,
  letterSpacing: spacing,
  fontWeight: weight,
);
