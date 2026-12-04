import 'package:aura_kart_admin_panel/common/widgets/layouts/templates/site_layout.dart';
import 'package:aura_kart_admin_panel/features/shop/models/brand_model.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/brand/edit_brand/responsive_screens/edit_brand_desktop.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/brand/edit_brand/responsive_screens/edit_brand_mobile.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/brand/edit_brand/responsive_screens/edit_brand_tablet.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditBrandScreen extends StatelessWidget {
  const EditBrandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brand = Get.arguments;
    if (brand is! BrandModel) {
      final fallback = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Brand not found'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Get.offAllNamed(ARoutes.brands),
              child: const Text('Back to Brands'),
            ),
          ],
        ),
      );
      return ASiteTemplate(desktop: fallback, tablet: fallback, mobile: fallback);
    }

    return ASiteTemplate(
      desktop: EditBrandDesktopScreen(brand: brand),
      tablet: EditBrandTabletScreen(brand: brand),
      mobile: EditBrandMobileScreen(brand: brand),
    );
  }
}
