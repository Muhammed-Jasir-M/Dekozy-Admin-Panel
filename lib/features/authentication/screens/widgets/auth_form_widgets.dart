import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AAuthPalette {
  const AAuthPalette._();

  static const Color lightCanvas = Color(0xFFF4F3EE);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightFieldFill = Color(0xFFFAFAFA);
  static const Color lightBorder = Color(0xFFE2E0D8);
  static const Color lightInputBorder = Color(0xFFD4D4D8);
  static const Color lightTextPrimary = Color(0xFF18181B);
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightTextMuted = Color(0xFF71717A);

  static const Color darkCanvas = Color(0xFF111113);
  static const Color darkSurface = Color(0xFF18181B);
  static const Color darkFieldFill = Color(0xFF222225);
  static const Color darkBorder = Color(0xFF2A2A2E);
  static const Color darkInputBorder = Color(0xFF34343A);
  static const Color darkTextPrimary = Color(0xFFF4F4F5);
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkTextMuted = Color(0xFF71717A);
}

/// Flat geometric Dekozy brand mark and wordmark lockup without raster borders.
class ADekozyBrandMark extends StatelessWidget {
  const ADekozyBrandMark({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = AHelperFunctions.isDarkMode(context);
    final emblemFill =
        isDark ? AAuthPalette.darkTextPrimary : AAuthPalette.lightTextPrimary;
    final emblemStroke =
        isDark ? AAuthPalette.darkSurface : AAuthPalette.lightSurface;
    final textPrimary =
        isDark ? AAuthPalette.darkTextPrimary : AAuthPalette.lightTextPrimary;
    final textMuted =
        isDark ? AAuthPalette.darkTextMuted : AAuthPalette.lightTextMuted;

    final badgeSize = compact ? 36.0 : 40.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(badgeSize),
          painter: _DekozyEmblemPainter(
            backgroundColor: emblemFill,
            foregroundColor: emblemStroke,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'DEKOZY',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: compact ? 15 : 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.4,
                height: 1.1,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Admin Console',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                height: 1.2,
                color: textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DekozyEmblemPainter extends CustomPainter {
  const _DekozyEmblemPainter({
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final Color backgroundColor;
  final Color foregroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;

    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawCircle(center, outerRadius, bgPaint);

    final ringPaint = Paint()
      ..color = foregroundColor.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, outerRadius - 4.0, ringPaint);

    // Subtle 4-point star emblem reflecting the Dekozy brand crest
    final starRadius = size.width * 0.22;
    final inner = starRadius * 0.34;
    final starPath = Path()
      ..moveTo(center.dx, center.dy - starRadius)
      ..lineTo(center.dx + inner, center.dy - inner)
      ..lineTo(center.dx + starRadius, center.dy)
      ..lineTo(center.dx + inner, center.dy + inner)
      ..lineTo(center.dx, center.dy + starRadius)
      ..lineTo(center.dx - inner, center.dy + inner)
      ..lineTo(center.dx - starRadius, center.dy)
      ..lineTo(center.dx - inner, center.dy - inner)
      ..close();

    final starPaint = Paint()..color = foregroundColor;
    canvas.drawPath(starPath, starPaint);
  }

  @override
  bool shouldRepaint(covariant _DekozyEmblemPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.foregroundColor != foregroundColor;
  }
}

/// Consistent section header used across all authentication forms.
class AAuthSectionHeader extends StatelessWidget {
  const AAuthSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBackToLogin = false,
    this.backLabel = 'Back',
    this.onBackPressed,
  });

  final String title;
  final String subtitle;
  final bool showBackToLogin;
  final String backLabel;
  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = AHelperFunctions.isDarkMode(context);
    final textPrimary =
        isDark ? AAuthPalette.darkTextPrimary : AAuthPalette.lightTextPrimary;
    final textSecondary = isDark
        ? AAuthPalette.darkTextSecondary
        : AAuthPalette.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBackToLogin) ...[
          TextButton.icon(
            onPressed: onBackPressed ?? () => Get.offAllNamed(ARoutes.login),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: textSecondary,
            ),
            icon: const Icon(Iconsax.arrow_left_2, size: 16),
            label: Text(
              backLabel,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            height: 1.25,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.55,
            color: textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Top-labeled form field tailored for clean desktop/web autofill and uniform alignment.
class AAuthLabeledField extends StatelessWidget {
  const AAuthLabeledField({
    super.key,
    required this.label,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.validator,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onFieldSubmitted,
    this.helperText,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final String? Function(String?)? validator;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onFieldSubmitted;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final isDark = AHelperFunctions.isDarkMode(context);
    final labelColor =
        isDark ? AAuthPalette.darkTextPrimary : AAuthPalette.lightTextPrimary;
    final fillColor =
        isDark ? AAuthPalette.darkFieldFill : AAuthPalette.lightFieldFill;
    final borderColor =
        isDark ? AAuthPalette.darkInputBorder : AAuthPalette.lightInputBorder;
    final hintColor =
        isDark ? AAuthPalette.darkTextMuted : AAuthPalette.lightTextMuted;
    final iconColor =
        isDark ? AAuthPalette.darkTextMuted : AAuthPalette.lightTextMuted;

    OutlineInputBorder buildBorder(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          onFieldSubmitted: onFieldSubmitted,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: labelColor,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: hintColor,
            ),
            helperText: helperText,
            helperMaxLines: 2,
            helperStyle: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: hintColor,
            ),
            filled: true,
            fillColor: fillColor,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            prefixIcon: Icon(prefixIcon, size: 18, color: iconColor),
            suffixIcon: suffixIcon,
            border: buildBorder(borderColor),
            enabledBorder: buildBorder(borderColor),
            focusedBorder: buildBorder(AColors.primary, width: 1.5),
            errorBorder: buildBorder(AColors.error),
            focusedErrorBorder: buildBorder(AColors.error, width: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Primary authentication CTA button matching an 8px control radius and zero glow.
class AAuthPrimaryButton extends StatelessWidget {
  const AAuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AColors.primary,
          foregroundColor: AColors.white,
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Subtle footer link prompt beneath primary auth actions.
class AAuthFooterPrompt extends StatelessWidget {
  const AAuthFooterPrompt({
    super.key,
    required this.prompt,
    required this.actionText,
    required this.onPressed,
  });

  final String prompt;
  final String actionText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = AHelperFunctions.isDarkMode(context);
    final promptColor = isDark
        ? AAuthPalette.darkTextSecondary
        : AAuthPalette.lightTextSecondary;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(
          prompt,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13.5,
            color: promptColor,
          ),
        ),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: AColors.primary,
          ),
          child: Text(
            actionText,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
