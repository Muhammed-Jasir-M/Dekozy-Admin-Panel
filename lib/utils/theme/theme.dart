import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/theme/widget_themes/appbar_theme.dart';
import 'package:aura_kart_admin_panel/utils/theme/widget_themes/bottom_sheet_theme.dart';
import 'package:aura_kart_admin_panel/utils/theme/widget_themes/checkbox_theme.dart';
import 'package:aura_kart_admin_panel/utils/theme/widget_themes/chip_theme.dart';
import 'package:aura_kart_admin_panel/utils/theme/widget_themes/elevated_button_theme.dart';
import 'package:aura_kart_admin_panel/utils/theme/widget_themes/outlined_button_theme.dart';
import 'package:aura_kart_admin_panel/utils/theme/widget_themes/text_field_theme.dart';
import 'package:aura_kart_admin_panel/utils/theme/widget_themes/text_theme.dart';
import 'package:flutter/material.dart';

class AAppTheme {
  AAppTheme._();

  static const List<String> fontFallback = <String>[
    'Roboto',
    'Noto Sans',
    'Segoe UI',
    'Arial',
    'sans-serif',
  ];

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    fontFamilyFallback: fontFallback,
    disabledColor: AColors.grey,
    brightness: Brightness.light,
    primaryColor: AColors.primary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AColors.primary,
      brightness: Brightness.light,
      surface: AColors.white,
    ),
    dividerTheme: const DividerThemeData(
      color: AColors.borderPrimary,
      thickness: 1,
      space: 1,
    ),
    textTheme: ATextTheme.lightTextTheme,
    chipTheme: AChipTheme.lightChipTheme,
    appBarTheme: AAppBarTheme.lightAppBarTheme,
    checkboxTheme: ACheckboxTheme.lightCheckboxTheme,
    scaffoldBackgroundColor: AColors.primaryBackground,
    bottomSheetTheme: ABottomSheetTheme.lightBottomSheetTheme,
    elevatedButtonTheme: AElevatedButtonTheme.lightElevatedButtonTheme,
    outlinedButtonTheme: AOutlinedButtonTheme.lightOutlinedButtonTheme,
    inputDecorationTheme: ATextFormFieldTheme.lightInputDecorationTheme,
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    fontFamilyFallback: fontFallback,
    disabledColor: AColors.darkerGrey,
    brightness: Brightness.dark,
    primaryColor: AColors.primary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AColors.primary,
      brightness: Brightness.dark,
    ),
    dividerTheme: DividerThemeData(
      color: Colors.white.withValues(alpha: 0.1),
      thickness: 1,
      space: 1,
    ),
    textTheme: ATextTheme.darkTextTheme,
    chipTheme: AChipTheme.darkChipTheme,
    appBarTheme: AAppBarTheme.darkAppBarTheme,
    checkboxTheme: ACheckboxTheme.darkCheckboxTheme,
    scaffoldBackgroundColor: const Color(0xFF141415),
    bottomSheetTheme: ABottomSheetTheme.darkBottomSheetTheme,
    elevatedButtonTheme: AElevatedButtonTheme.darkElevatedButtonTheme,
    outlinedButtonTheme: AOutlinedButtonTheme.darkOutlinedButtonTheme,
    inputDecorationTheme: ATextFormFieldTheme.darkInputDecorationTheme,
  );
}
