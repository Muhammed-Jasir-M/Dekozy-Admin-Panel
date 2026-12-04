import 'package:aura_kart_admin_panel/features/authentication/screens/widgets/auth_form_widgets.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ALoginTemplate extends StatelessWidget {
  const ALoginTemplate({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = AHelperFunctions.isDarkMode(context);
    final surface =
        isDark ? AAuthPalette.darkSurface : AAuthPalette.lightSurface;
    final canvas =
        isDark ? AAuthPalette.darkCanvas : AAuthPalette.lightCanvas;
    final border =
        isDark ? AAuthPalette.darkBorder : AAuthPalette.lightBorder;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // Desktop & wide laptop architectural split
        if (width >= 960) {
          return Row(
            children: [
              SizedBox(
                width: (width * 0.42).clamp(360.0, 480.0),
                child: _AuthContextPane(
                  canvas: canvas,
                  surface: surface,
                  border: border,
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: ColoredBox(
                  color: surface,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 40,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        // Tablet & narrow desktop centered surface card
        if (width >= 600) {
          return ColoredBox(
            color: canvas,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: 480,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: border),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ADekozyBrandMark(compact: true),
                      const SizedBox(height: 28),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // Mobile full-bleed workspace
        return ColoredBox(
          color: surface,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ADekozyBrandMark(compact: true),
                  const SizedBox(height: 28),
                  child,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AuthContextPane extends StatelessWidget {
  const _AuthContextPane({
    required this.canvas,
    required this.surface,
    required this.border,
    required this.isDark,
  });

  final Color canvas;
  final Color surface;
  final Color border;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textPrimary =
        isDark ? AAuthPalette.darkTextPrimary : AAuthPalette.lightTextPrimary;
    final textSecondary = isDark
        ? AAuthPalette.darkTextSecondary
        : AAuthPalette.lightTextSecondary;
    final textMuted =
        isDark ? AAuthPalette.darkTextMuted : AAuthPalette.lightTextMuted;

    return Container(
      height: double.infinity,
      decoration: BoxDecoration(
        color: canvas,
        border: Border(right: BorderSide(color: border)),
      ),
      child: LayoutBuilder(
        builder: (context, paneConstraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    (paneConstraints.maxHeight - 72).clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        const ADekozyBrandMark(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: border),
                          ),
                          child: Text(
                            'Operations',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Storefront operations for Dekozy.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.4,
                            height: 1.25,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Manage home furniture catalogs, interactive 3D models, brand collections, and customer orders in one workspace.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 1.6,
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Container(width: 40, height: 1, color: border),
                        const SizedBox(height: 24),
                        _ScopeItem(
                          icon: Iconsax.box,
                          title: 'Catalog & 3D assets',
                          subtitle:
                              'Single and variable products with AR previews',
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        Divider(height: 24, color: border),
                        _ScopeItem(
                          icon: Iconsax.truck,
                          title: 'Order fulfillment',
                          subtitle:
                              'Status updates, customer details, and invoices',
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        Divider(height: 24, color: border),
                        _ScopeItem(
                          icon: Iconsax.setting_2,
                          title: 'Storefront settings',
                          subtitle:
                              'Categories, banners, tax rates, and shipping rules',
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(height: 24, color: border),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text(
                              'dekozy.com',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: textMuted,
                              ),
                            ),
                            Text(
                              'Authorized staff only',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ScopeItem extends StatelessWidget {
  const _ScopeItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.textPrimary,
    required this.textSecondary,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color textPrimary;
  final Color textSecondary;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 17, color: textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
