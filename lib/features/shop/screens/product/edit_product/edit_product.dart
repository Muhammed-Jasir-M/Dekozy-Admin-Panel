import 'package:aura_kart_admin_panel/features/shop/controllers/product/edit_product_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/product_image_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/product_model.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/product/edit_product/responsive_screens/edit_product_desktop.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/product/edit_product/responsive_screens/edit_product_mobile.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/product/edit_product/responsive_screens/edit_product_tablet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/widgets/layouts/templates/site_layout.dart';

class EditProductScreen extends StatefulWidget {
  const EditProductScreen({super.key});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late final EditProductController controller;
  ProductModel? _product;

  @override
  void initState() {
    super.initState();
    Get.put(ProductImagesController());
    controller = Get.put(EditProductController());
    final args = Get.arguments;
    if (args is ProductModel) {
      _product = args;
      controller.initProductData(args);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    if (_product == null && args is ProductModel) {
      _product = args;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.initProductData(args);
      });
    }

    final product = _product;
    if (product == null) {
      return ASiteTemplate(
        desktop: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Product not found.'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return ASiteTemplate(
      desktop: EditProductDesktopScreen(product: product),
      tablet: EditProductTabletScreen(product: product),
      mobile: EditProductMobileScreen(product: product),
    );
  }
}
