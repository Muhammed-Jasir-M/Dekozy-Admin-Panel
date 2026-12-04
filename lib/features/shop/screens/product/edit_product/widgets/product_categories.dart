import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/shimmers/shimmer.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/category/category_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/edit_product_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/category_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

import '../../../../../../utils/constants/sizes.dart';
import '../../../../models/product_model.dart';

class ProductCategories extends StatefulWidget {
  const ProductCategories({super.key, required this.product});

  final ProductModel product;

  @override
  State<ProductCategories> createState() => _ProductCategoriesState();
}

class _ProductCategoriesState extends State<ProductCategories> {
  final productController = EditProductController.instance;
  final categoryController = Get.put(CategoryController());
  late Future<List<CategoryModel>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture =
        productController.loadSelectedCategories(widget.product.id);
    if (categoryController.allItems.isEmpty &&
        !categoryController.isLoading.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        categoryController.fetchData();
      });
    }
  }

  @override
  void didUpdateWidget(covariant ProductCategories oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _categoriesFuture =
          productController.loadSelectedCategories(widget.product.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ARoundedContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Categories label
          Text('Categories', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: ASizes.spaceBtwItems),

          // MultiSelectDialogField for selecting categories
          FutureBuilder<List<CategoryModel>>(
            future: _categoriesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const AShimmerEffect(width: double.infinity, height: 50);
              }
              if (snapshot.hasError) {
                return const Text('Failed to load categories.');
              }

              return Obx(() {
                if (categoryController.isLoading.value &&
                    categoryController.allItems.isEmpty) {
                  return const AShimmerEffect(
                    width: double.infinity,
                    height: 50,
                  );
                }

                return MultiSelectDialogField<CategoryModel>(
                  buttonText: const Text('Select Categories'),
                  title: const Text('Categories'),
                  initialValue: List<CategoryModel>.from(
                    productController.selectedCategories,
                  ),
                  items: categoryController.allItems
                      .map((category) => MultiSelectItem(category, category.name))
                      .toList(),
                  listType: MultiSelectListType.CHIP,
                  onConfirm: (values) {
                    productController.selectedCategories.assignAll(values);
                  },
                );
              });
            },
          ),
        ],
      ),
    );
  }
}
