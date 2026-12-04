import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class ATextFormFieldTheme {
  ATextFormFieldTheme._();

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(width: width, color: color),
    );
  }

  static InputDecorationTheme lightInputDecorationTheme = InputDecorationTheme(
    isDense: true,
    filled: true,
    fillColor: AColors.lightGrey,
    errorMaxLines: 3,
    prefixIconColor: AColors.darkGrey,
    suffixIconColor: AColors.darkGrey,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    labelStyle: const TextStyle(
      fontSize: 13.5,
      color: AColors.textSecondary,
      fontFamily: 'Poppins',
    ),
    hintStyle: const TextStyle(
      fontSize: 13.5,
      color: AColors.darkGrey,
      fontFamily: 'Poppins',
    ),
    errorStyle: const TextStyle(
      fontSize: 12,
      fontStyle: FontStyle.normal,
      fontFamily: 'Poppins',
    ),
    floatingLabelStyle: const TextStyle(
      fontSize: 13,
      color: AColors.textSecondary,
      fontFamily: 'Poppins',
    ),
    border: _border(AColors.borderSecondary),
    enabledBorder: _border(AColors.borderSecondary),
    disabledBorder: _border(AColors.borderPrimary),
    focusedBorder: _border(AColors.primary, width: 1.5),
    errorBorder: _border(AColors.error),
    focusedErrorBorder: _border(AColors.error, width: 1.5),
  );

  static InputDecorationTheme darkInputDecorationTheme = InputDecorationTheme(
    isDense: true,
    filled: true,
    fillColor: const Color(0xFF202024),
    errorMaxLines: 2,
    prefixIconColor: AColors.darkGrey,
    suffixIconColor: AColors.darkGrey,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    labelStyle: const TextStyle(
      fontSize: 13.5,
      color: AColors.white,
      fontFamily: 'Poppins',
    ),
    hintStyle: const TextStyle(
      fontSize: 13.5,
      color: AColors.darkGrey,
      fontFamily: 'Poppins',
    ),
    floatingLabelStyle: TextStyle(
      fontSize: 13,
      color: AColors.white.withValues(alpha: 0.8),
      fontFamily: 'Poppins',
    ),
    border: _border(AColors.darkerGrey),
    enabledBorder: _border(AColors.darkerGrey),
    disabledBorder: _border(AColors.darkerGrey.withValues(alpha: 0.5)),
    focusedBorder: _border(AColors.primary, width: 1.5),
    errorBorder: _border(AColors.error),
    focusedErrorBorder: _border(AColors.error, width: 1.5),
  );
}
