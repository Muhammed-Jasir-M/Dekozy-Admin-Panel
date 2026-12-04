import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Clean circular avatar displaying a network photo when available, or a
/// crisp typographic monogram badge instead of a cartoon placeholder.
class AUserAvatar extends StatelessWidget {
  const AUserAvatar({
    super.key,
    this.imageUrl,
    this.name = '',
    this.size = 40,
    this.darkFallback = false,
    this.fontSize,
    this.borderColor,
  });

  final String? imageUrl;
  final String name;
  final double size;
  final bool darkFallback;
  final double? fontSize;
  final Color? borderColor;

  String _initialsFromName(String raw) {
    final parts = raw
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = (imageUrl ?? '').trim();
    final effectiveBorder = borderColor ?? AColors.borderPrimary;
    final bgColor = darkFallback ? AColors.secondary : AColors.softGrey;
    final fgColor = darkFallback ? AColors.white : AColors.textPrimary;
    final initials = _initialsFromName(name);
    final labelSize = fontSize ?? (size * 0.36).clamp(11.0, 32.0);

    Widget fallbackWidget() {
      return Container(
        width: size,
        height: size,
        color: bgColor,
        alignment: Alignment.center,
        child: initials.isNotEmpty
            ? Text(
                initials,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: labelSize,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: fgColor,
                ),
              )
            : Icon(
                Iconsax.user,
                size: size * 0.44,
                color: darkFallback ? AColors.white : AColors.textSecondary,
              ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor,
        border: Border.all(color: effectiveBorder),
      ),
      child: ClipOval(
        child: trimmedUrl.isNotEmpty
            ? Image.network(
                trimmedUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallbackWidget(),
              )
            : fallbackWidget(),
      ),
    );
  }
}
