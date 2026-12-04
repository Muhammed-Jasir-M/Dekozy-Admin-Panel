import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class ATextTheme {
  ATextTheme._();

  static const List<String> _fallback = <String>[
    'Roboto',
    'Noto Sans',
    'Segoe UI',
    'Arial',
    'sans-serif',
  ];

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    required Color color,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontFamilyFallback: _fallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Light Text Theme
  static TextTheme lightTextTheme = TextTheme(
    headlineLarge: _base(
      size: 22.0,
      weight: FontWeight.w600,
      color: AColors.textPrimary,
      letterSpacing: -0.3,
      height: 1.25,
    ),
    headlineMedium: _base(
      size: 18.0,
      weight: FontWeight.w600,
      color: AColors.textPrimary,
      letterSpacing: -0.2,
      height: 1.3,
    ),
    headlineSmall: _base(
      size: 15.5,
      weight: FontWeight.w600,
      color: AColors.textPrimary,
      height: 1.35,
    ),
    titleLarge: _base(
      size: 14.5,
      weight: FontWeight.w500,
      color: AColors.textPrimary,
    ),
    titleMedium: _base(
      size: 13.5,
      weight: FontWeight.w500,
      color: AColors.textSecondary,
    ),
    titleSmall: _base(
      size: 13.5,
      weight: FontWeight.w400,
      color: AColors.textSecondary,
    ),
    bodyLarge: _base(
      size: 14.0,
      weight: FontWeight.w500,
      color: AColors.textPrimary,
    ),
    bodyMedium: _base(
      size: 13.5,
      weight: FontWeight.w400,
      color: AColors.textPrimary,
    ),
    bodySmall: _base(
      size: 12.5,
      weight: FontWeight.w400,
      color: AColors.textSecondary,
    ),
    labelLarge: _base(
      size: 12.0,
      weight: FontWeight.w500,
      color: AColors.textPrimary,
    ),
    labelMedium: _base(
      size: 12.0,
      weight: FontWeight.w400,
      color: AColors.darkGrey,
    ),
    labelSmall: _base(
      size: 11.5,
      weight: FontWeight.w400,
      color: AColors.darkGrey,
    ),
  );

  /// Dark Text Theme
  static TextTheme darkTextTheme = TextTheme(
    headlineLarge: _base(
      size: 22.0,
      weight: FontWeight.w600,
      color: AColors.light,
      letterSpacing: -0.3,
      height: 1.25,
    ),
    headlineMedium: _base(
      size: 18.0,
      weight: FontWeight.w600,
      color: AColors.light,
      letterSpacing: -0.2,
      height: 1.3,
    ),
    headlineSmall: _base(
      size: 15.5,
      weight: FontWeight.w600,
      color: AColors.light,
      height: 1.35,
    ),
    titleLarge: _base(
      size: 14.5,
      weight: FontWeight.w500,
      color: AColors.light,
    ),
    titleMedium: _base(
      size: 13.5,
      weight: FontWeight.w500,
      color: AColors.light,
    ),
    titleSmall: _base(
      size: 13.5,
      weight: FontWeight.w400,
      color: AColors.light,
    ),
    bodyLarge: _base(
      size: 14.0,
      weight: FontWeight.w500,
      color: AColors.light,
    ),
    bodyMedium: _base(
      size: 13.5,
      weight: FontWeight.w400,
      color: AColors.light,
    ),
    bodySmall: _base(
      size: 12.5,
      weight: FontWeight.w400,
      color: AColors.light.withValues(alpha: 0.7),
    ),
    labelLarge: _base(
      size: 12.0,
      weight: FontWeight.w500,
      color: AColors.light,
    ),
    labelMedium: _base(
      size: 12.0,
      weight: FontWeight.w400,
      color: AColors.light.withValues(alpha: 0.65),
    ),
    labelSmall: _base(
      size: 11.5,
      weight: FontWeight.w400,
      color: AColors.light.withValues(alpha: 0.65),
    ),
  );
}
