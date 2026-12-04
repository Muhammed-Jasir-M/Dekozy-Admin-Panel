import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../routes/routes.dart';

class ABreadcrumbs extends StatelessWidget {
  const ABreadcrumbs({super.key, required this.breadcrumbItems});

  final List<String> breadcrumbItems;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(4),
            hoverColor: AColors.softGrey,
            onTap: () => Get.offAllNamed(ARoutes.dashboard),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                'Dashboard',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5,
                  color: AColors.darkGrey,
                ),
              ),
            ),
          ),
          for (int i = 0; i < breadcrumbItems.length; i++)
            Row(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Iconsax.arrow_right_3,
                    size: 12,
                    color: AColors.darkGrey,
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(4),
                  hoverColor: i == breadcrumbItems.length - 1
                      ? Colors.transparent
                      : AColors.softGrey,
                  onTap: i == breadcrumbItems.length - 1
                      ? null
                      : () => Get.toNamed(breadcrumbItems[i]),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text(
                      _formatLabel(breadcrumbItems[i]),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        fontWeight: i == breadcrumbItems.length - 1
                            ? FontWeight.w500
                            : FontWeight.w400,
                        color: i == breadcrumbItems.length - 1
                            ? AColors.textSecondary
                            : AColors.darkGrey,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  String _formatLabel(String raw) {
    final cleaned = raw.startsWith('/') ? raw.substring(1) : raw;
    return capitalize(cleaned);
  }

  String capitalize(String s) {
    return s.isEmpty ? '' : s[0].toUpperCase() + s.substring(1);
  }
}
