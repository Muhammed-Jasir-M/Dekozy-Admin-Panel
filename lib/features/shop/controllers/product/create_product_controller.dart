import 'package:aura_kart_admin_panel/data/repositories/product/product_repository.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/product_attributes_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/product_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/product_image_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/product_variations_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/category_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/product_category_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/product_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/image_strings.dart';
import 'package:aura_kart_admin_panel/utils/helpers/network_manager.dart';
import 'package:aura_kart_admin_panel/utils/popups/full_screen_loader.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../../utils/constants/sizes.dart';
import '../../models/brand_model.dart';

class CreateProductController extends GetxController {
  static CreateProductController get instance => Get.find();

  // Observables for loading state and product details
  final isLoading = false.obs;
  final productType = ProductType.single.obs;
  final productVisibility = ProductVisibility.published.obs;

  // Controllers and keys
  final stockPriceFormKey = GlobalKey<FormState>();
  final titleDescriptionFormKey = GlobalKey<FormState>();

  final productRepository = Get.put(ProductRepository());

  // Text editing controllers for input fields
  TextEditingController title = TextEditingController();
  TextEditingController stock = TextEditingController();
  TextEditingController price = TextEditingController();
  TextEditingController salePrice = TextEditingController();
  TextEditingController description = TextEditingController();
  TextEditingController brandTextField = TextEditingController();

  // Rx observables for selected brand and categories
  final Rx<BrandModel?> selectedBrand = Rx<BrandModel?>(null);
  final RxList<CategoryModel> selectedCategories = <CategoryModel>[].obs;

  // Flags for tracing different tasks
  RxBool thumbnailUploader = false.obs;
  RxBool additionalImagesUploader = false.obs;
  RxBool productDataUploader = false.obs;
  RxBool categoriesRelationshipUploader = false.obs;

  @override
  void onClose() {
    title.dispose();
    stock.dispose();
    price.dispose();
    salePrice.dispose();
    description.dispose();
    brandTextField.dispose();
    super.onClose();
  }

  // Functions for creating a new product
  Future<void> createProduct() async {
    try {
      // Show Progress Dialog
      showProgressDialog();

      // Check Internet Connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        AFullScreenLoader.stopLoading();
        return;
      }

      // Validate title & description form
      if (!titleDescriptionFormKey.currentState!.validate()) {
        AFullScreenLoader.stopLoading();
        return;
      }

      // Validate stock & price form if ProductType is Single
      if (productType.value == ProductType.single &&
          !stockPriceFormKey.currentState!.validate()) {
        AFullScreenLoader.stopLoading();
        return;
      }

      // Check if a brand is selected
      if (selectedBrand.value == null) throw 'Select Brand for this product';

      final variationController = Get.put(ProductVariationController());
      final attributesController = Get.put(ProductAttributesController());
      final imagesController = Get.put(ProductImagesController());

      // Check variation data if ProductType = Variable
      if (productType.value == ProductType.variable &&
          variationController.productVariations.isEmpty) {
        throw 'There are no variations for the Product Type Variable. Create some variations or change the Product Type';
      }

      if (productType.value == ProductType.variable) {
        final variationCheckFailed =
            variationController.productVariations.any((e) =>
                e.price.isNaN ||
                e.stock.isNaN ||
                e.price < 0 ||
                e.salePrice.isNaN ||
                e.salePrice < 0 ||
                e.stock < 0 ||
                e.image.value.isEmpty);

        if (variationCheckFailed) {
          throw 'Invalid Variation Data. Check the variation data and try again';
        }
      }

      // Upload Product Thumbnail Image
      thumbnailUploader.value = true;
      if (imagesController.selectedThumbnailImageUrl.value == null ||
          imagesController.selectedThumbnailImageUrl.value!.isEmpty) {
        throw 'Select a Thumbnail Image for the Product';
      }

      // Additional Product Images
      additionalImagesUploader.value = true;

      // Product Variation Images
      final variations = variationController.productVariations.toList();
      if (productType.value == ProductType.single && variations.isNotEmpty) {
        // If admin added variations & then changed the Product Type, remove all variations
        variationController.resetAllValues();
        variations.clear();
      }

      // Map Product Data to ProductModel
      final newRecord = ProductModel(
        id: '',
        sku: '',
        productAttributes: attributesController.productAttributes.toList(),
        date: DateTime.now(),
        isFeatured: productVisibility.value == ProductVisibility.published,
        title: title.text.trim(),
        brand: selectedBrand.value,
        productVariations: variations,
        stock: int.tryParse(stock.text.trim()) ?? 0,
        price: double.tryParse(price.text.trim()) ?? 0,
        images: imagesController.additionalProductImageUrls.toList(),
        salePrice: double.tryParse(salePrice.text.trim()) ?? 0,
        thumbnail: imagesController.selectedThumbnailImageUrl.value ?? '',
        armodel: imagesController.selectedArModelUrl.value ?? '',
        productType: productType.value.toString(),
        description: description.text.trim(),
      );

      // Call repository to create new Product
      productDataUploader.value = true;
      newRecord.id = await productRepository.createProduct(newRecord);

      // Register product categories if any
      if (selectedCategories.isNotEmpty) {
        if (newRecord.id.isEmpty) throw 'Error storing data. Try again';

        // Loop through selected categories and add them to the product
        categoriesRelationshipUploader.value = true;
        for (var category in selectedCategories) {
          // Map Data
          final productCategory = ProductCategoryModel(
              productId: newRecord.id, categoryId: category.id);

          await productRepository.createProductCategory(productCategory);
        }
      }

      // Update Product List
      if (Get.isRegistered<ProductController>()) {
        ProductController.instance.addItemToLists(newRecord);
      }

      // Reset Form Values
      resetValues();

      // Close the Loader
      AFullScreenLoader.stopLoading();

      // Show Success Message
      showCompletionDialog();
    } catch (e) {
      AFullScreenLoader.stopLoading();
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    }
  }

  // Function to reset form values & flags
  void resetValues() {
    isLoading.value = false;
    productType.value = ProductType.single;
    productVisibility.value = ProductVisibility.published;
    stockPriceFormKey.currentState?.reset();
    titleDescriptionFormKey.currentState?.reset();
    title.clear();
    description.clear();
    stock.clear();
    price.clear();
    salePrice.clear();
    selectedBrand.value = null;
    brandTextField.clear();
    selectedCategories.clear();
    Get.put(ProductAttributesController()).resetProductAttributes();
    Get.put(ProductVariationController()).resetAllValues();
    final imagesController = Get.put(ProductImagesController());
    imagesController.selectedThumbnailImageUrl.value = null;
    imagesController.selectedArModelUrl.value = null;
    imagesController.additionalProductImageUrls.clear();

    // Reset Upload Flags
    thumbnailUploader.value = false;
    additionalImagesUploader.value = false;
    productDataUploader.value = false;
    categoriesRelationshipUploader.value = false;
  }

  // Function to show progress dialog
  void showProgressDialog() {
    Get.dialog(
      PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Uploading Product'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 200,
                width: 200,
                child: kIsWeb
                    ? const Center(child: CircularProgressIndicator())
                    : Lottie.asset(AImages.uploadingAnimation,
                        height: 200, width: 200),
              ),
              const SizedBox(height: ASizes.spaceBtwItems),

              // Checkboxes
              Obx(() => buildCheckbox('Thumbnail Image', thumbnailUploader)),
              const SizedBox(height: ASizes.spaceBtwItems),
              Obx(
                () => buildCheckbox(
                    'Additional Images', additionalImagesUploader),
              ),
              const SizedBox(height: ASizes.spaceBtwItems),
              Obx(
                () => buildCheckbox('Product Data, Attributes & Variations',
                    productDataUploader),
              ),
              const SizedBox(height: ASizes.spaceBtwItems),
              Obx(
                () => buildCheckbox(
                    'Product Categories', categoriesRelationshipUploader),
              ),

              const SizedBox(height: ASizes.spaceBtwItems),
              Text('Sit Tight, Your product is uploading'),
            ],
          ),
        ),
      ),
    );
  }

  // Build a checkbox widget
  Widget buildCheckbox(
    String label,
    RxBool value,
  ) {
    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: value.value
              ? const Icon(
                  CupertinoIcons.checkmark_alt_circle_fill,
                  key: ValueKey('filled'),
                  color: Colors.green,
                  size: 24,
                )
              : const Icon(
                  CupertinoIcons.checkmark_alt_circle,
                  key: ValueKey('outlined'),
                  color: Colors.blue,
                  size: 24,
                ),
        ),
        const SizedBox(width: ASizes.spaceBtwItems),
        Expanded(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
              color: value.value ? Colors.green : Colors.black,
              fontWeight: value.value ? FontWeight.bold : FontWeight.normal,
            ),
            child: Text(label),
          ),
        ),
      ],
    );
  }

  // Function to show completion dialog
  void showCompletionDialog() {
    Get.dialog(
      barrierDismissible: false,
      AlertDialog(
        title: const Text('Congratulations!'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.back();
            },
            child: const Text('Go to Products'),
          )
        ],
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 200,
              width: 200,
              child: kIsWeb
                  ? const Icon(Icons.check_circle,
                      color: Colors.green, size: 120)
                  : Lottie.asset(AImages.uploadingCompletedAnimation,
                      height: 200, width: 200),
            ),
            const SizedBox(height: ASizes.spaceBtwItems),
            Text(
              'Congratulations!',
              style: Theme.of(Get.context!).textTheme.headlineSmall,
            ),
            const SizedBox(height: ASizes.spaceBtwItems),
            const Center(
                child: Text('Your product has been successfully created')),
          ],
        ),
      ),
    );
  }
}
