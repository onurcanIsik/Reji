import 'package:flutter/material.dart';

abstract final class AppTypography {
  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
  }) {
    TextStyle style(
      double size,
      FontWeight weight,
      double height, {
      double spacing = 0,
      Color? color,
    }) => TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
      color: color ?? primary,
    );

    return TextTheme(
      displayLarge: style(48, FontWeight.w800, 1.05, spacing: -1.2),
      displayMedium: style(40, FontWeight.w800, 1.1, spacing: -1),
      displaySmall: style(32, FontWeight.w700, 1.15, spacing: -0.6),
      headlineLarge: style(28, FontWeight.w700, 1.2, spacing: -0.4),
      headlineMedium: style(24, FontWeight.w700, 1.2, spacing: -0.3),
      headlineSmall: style(20, FontWeight.w700, 1.25, spacing: -0.2),
      titleLarge: style(17, FontWeight.w600, 1.3),
      titleMedium: style(15, FontWeight.w600, 1.35),
      titleSmall: style(13, FontWeight.w600, 1.4),
      bodyLarge: style(15, FontWeight.w400, 1.5),
      bodyMedium: style(13, FontWeight.w400, 1.45),
      bodySmall: style(12, FontWeight.w400, 1.4, color: secondary),
      labelLarge: style(13, FontWeight.w600, 1.2),
      labelMedium: style(12, FontWeight.w500, 1.2, color: secondary),
      labelSmall: style(11, FontWeight.w500, 1.2, color: secondary),
    );
  }
}
