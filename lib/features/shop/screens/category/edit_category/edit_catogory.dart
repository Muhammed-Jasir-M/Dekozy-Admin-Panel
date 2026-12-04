import 'package:aura_kart_admin_panel/common/widgets/layouts/templates/site_layout.dart';
import 'package:aura_kart_admin_panel/features/shop/models/category_model.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/category/edit_category/responsive_screens/edit_categories_desktop.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/category/edit_category/responsive_screens/edit_categories_mobile.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/category/edit_category/responsive_screens/edit_categories_tablet.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditCategoryScreen extends StatelessWidget {
  const EditCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final category = Get.arguments;
    if (category is! CategoryModel) {
      final fallback = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Category not found'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Get.offAllNamed(ARoutes.categories),
              child: const Text('Back to Categories'),
            ),
          ],
        ),
      );
      return ASiteTemplate(desktop: fallback, tablet: fallback, mobile: fallback);
    }

    return ASiteTemplate(
      desktop: EditCategoryDesktopScreen(category: category),
      tablet: EditCategoryTabletScreen(category: category),
      mobile: EditCategoryMobileScreen(category: category),
    );
  }
}
