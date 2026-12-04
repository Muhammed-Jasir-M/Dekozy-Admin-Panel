import 'package:aura_kart_admin_panel/features/shop/models/product_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:aura_kart_admin_panel/utils/popups/full_screen_loader.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/abstract/base_data_table_controller.dart';
import '../../../../data/repositories/product/product_repository.dart';

class ProductController extends ABaseController<ProductModel> {
  static ProductController get instance => Get.find();

  final _productRepository = Get.put(ProductRepository());

  final RxString selectedFilter = 'all'.obs;
  final RxBool isGridView = false.obs;

  @override
  Future<List<ProductModel>> fetchItems() async {
    return await _productRepository.getAllProducts();
  }

  @override
  bool containsSearchQuery(ProductModel item, String query) {
    final lower = query.toLowerCase();
    return item.title.toLowerCase().contains(lower) ||
        (item.sku ?? '').toLowerCase().contains(lower) ||
        (item.brand?.name ?? '').toLowerCase().contains(lower) ||
        getProductStockCount(item).toString().contains(query) ||
        item.price.toString().contains(query);
  }

  bool _matchesActiveFilter(ProductModel item) {
    switch (selectedFilter.value) {
      case 'featured':
        return item.isFeatured ?? false;
      case 'low_stock':
        final stock = getProductStockCount(item);
        return stock > 0 && stock <= 10;
      case 'out_of_stock':
        return getProductStockCount(item) <= 0;
      default:
        return true;
    }
  }

  @override
  void searchQuery(String query) {
    final trimmed = query.trim();
    filteredItems.assignAll(
      allItems.where((item) {
        final matchesSearch =
            trimmed.isEmpty || containsSearchQuery(item, trimmed);
        return matchesSearch && _matchesActiveFilter(item);
      }),
    );
    selectedRows.assignAll(
      List.generate(filteredItems.length, (_) => false),
    );
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    searchQuery(searchTextController.text);
  }

  void clearAllFilters() {
    searchTextController.clear();
    selectedFilter.value = 'all';
    searchQuery('');
  }

  void toggleViewMode(bool grid) {
    isGridView.value = grid;
  }

  void clearSelection() {
    selectedRows.assignAll(
      List.generate(filteredItems.length, (_) => false),
    );
  }

  int get selectedCount => selectedRows.where((selected) => selected).length;

  int get totalProductsCount => allItems.length;
  int get featuredCount => allItems.where((p) => p.isFeatured ?? false).length;
  int get lowStockCount => allItems.where((p) {
        final s = getProductStockCount(p);
        return s > 0 && s <= 10;
      }).length;
  int get outOfStockCount =>
      allItems.where((p) => getProductStockCount(p) <= 0).length;
  int get totalUnitsInStock =>
      allItems.fold<int>(0, (sum, p) => sum + getProductStockCount(p));
  int get distinctBrandsCount => allItems
      .map((p) => (p.brand?.name ?? '').trim())
      .where((name) => name.isNotEmpty)
      .toSet()
      .length;

  @override
  Future<void> deleteItem(ProductModel item) async {
    await _productRepository.deleteProduct(item);
  }

  Future<void> confirmAndDeleteSelected() async {
    final targets = <ProductModel>[];
    for (int i = 0; i < filteredItems.length && i < selectedRows.length; i++) {
      if (selectedRows[i]) {
        targets.add(filteredItems[i]);
      }
    }
    if (targets.isEmpty) return;

    Get.defaultDialog(
      title: 'Delete selected products',
      middleText:
          'Delete ${targets.length} selected ${targets.length == 1 ? 'product' : 'products'}? This cannot be undone.',
      confirm: ElevatedButton(
        onPressed: () async {
          Get.back();
          try {
            isLoading.value = true;
            for (final item in targets) {
              await deleteItem(item);
              allItems.remove(item);
            }
            searchQuery(searchTextController.text);
            ALoaders.successSnackBar(
              title: 'Products deleted',
              message:
                  '${targets.length} ${targets.length == 1 ? 'product' : 'products'} removed.',
            );
          } catch (e) {
            ALoaders.errorSnackBar(title: 'Delete failed', message: e.toString());
          } finally {
            isLoading.value = false;
            AFullScreenLoader.stopLoading();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        ),
        child: const Text('Delete'),
      ),
      cancel: OutlinedButton(
        onPressed: () => Get.back(),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        ),
        child: const Text('Cancel'),
      ),
    );
  }

  // Sorting related code
  void sortByName(int sortColumnIndex, bool ascending) {
    sortByProperty(
      sortColumnIndex,
      ascending,
      (ProductModel product) => product.title.toLowerCase(),
    );
  }

  void sortByPrice(int sortColumnIndex, bool ascending) {
    sortByProperty(
      sortColumnIndex,
      ascending,
      (ProductModel product) => product.price,
    );
  }

  void sortByStock(int sortColumnIndex, bool ascending) {
    sortByProperty(
      sortColumnIndex,
      ascending,
      (ProductModel product) => getProductStockCount(product),
    );
  }

  void sortBySoldItems(int sortColumnIndex, bool ascending) {
    sortByProperty(
      sortColumnIndex,
      ascending,
      (ProductModel product) => getProductSoldCount(product),
    );
  }

  bool _isSingleProduct(ProductModel product) {
    return product.productType == ProductType.single.toString() ||
        product.productType == ProductType.single.name;
  }

  bool isVariableProduct(ProductModel product) => !_isSingleProduct(product);

  int getProductVariantCount(ProductModel product) =>
      (product.productVariations ?? []).length;

  /// Get the product price or price range for variation
  String getProductPrice(ProductModel product) {
    final variations = product.productVariations ?? [];
    if (_isSingleProduct(product) || variations.isEmpty) {
      return (product.salePrice > 0.0 ? product.salePrice : product.price)
          .toString();
    } else {
      double smallestPrice = double.infinity;
      double largestPrice = 0.0;
      for (var variation in variations) {
        double priceToConsider =
            variation.salePrice > 0.0 ? variation.salePrice : variation.price;
        if (priceToConsider < smallestPrice) smallestPrice = priceToConsider;
        if (priceToConsider > largestPrice) largestPrice = priceToConsider;
      }

      if (smallestPrice == double.infinity) {
        return '0.0';
      }

      if (smallestPrice.isEqual(largestPrice)) {
        return largestPrice.toString();
      } else {
        return '$smallestPrice - \u{20B9}$largestPrice';
      }
    }
  }

  bool hasDiscount(ProductModel product) {
    final variations = product.productVariations ?? [];
    if (_isSingleProduct(product) || variations.isEmpty) {
      return product.salePrice > 0.0 && product.salePrice < product.price;
    }
    return false;
  }

  /// Formatted currency string or range for display in tables and cards.
  String getFormattedProductPrice(ProductModel product) {
    final variations = product.productVariations ?? [];
    if (_isSingleProduct(product) || variations.isEmpty) {
      final effective =
          product.salePrice > 0.0 ? product.salePrice : product.price;
      return AFormatter.formatCurrency(effective);
    }

    double smallestPrice = double.infinity;
    double largestPrice = 0.0;
    for (final variation in variations) {
      final priceToConsider =
          variation.salePrice > 0.0 ? variation.salePrice : variation.price;
      if (priceToConsider < smallestPrice) smallestPrice = priceToConsider;
      if (priceToConsider > largestPrice) largestPrice = priceToConsider;
    }

    if (smallestPrice == double.infinity) {
      return AFormatter.formatCurrency(0.0);
    }
    if (smallestPrice.isEqual(largestPrice)) {
      return AFormatter.formatCurrency(largestPrice);
    }
    return '${AFormatter.formatCurrency(smallestPrice)} - ${AFormatter.formatCurrency(largestPrice)}';
  }

  /// Calculate Discount Percentage
  String? calculateSalePercentage(double originalPrice, double? salePrice) {
    if (salePrice == null || salePrice <= 0.0) return null;
    if (originalPrice <= 0) return null;

    double percentage = ((originalPrice - salePrice) / originalPrice) * 100;
    return percentage.toStringAsFixed(0);
  }

  int getProductStockCount(ProductModel product) {
    final variations = product.productVariations ?? [];
    return _isSingleProduct(product)
        ? product.stock
        : variations.fold<int>(0, (sum, element) => sum + element.stock);
  }

  int getProductSoldCount(ProductModel product) {
    final variations = product.productVariations ?? [];
    return _isSingleProduct(product)
        ? product.soldQuantity
        : variations.fold<int>(0, (sum, element) => sum + element.soldQuantity);
  }

  String getProductStockTotal(ProductModel product) =>
      getProductStockCount(product).toString();

  String getProductSoldQuantity(ProductModel product) =>
      getProductSoldCount(product).toString();

  String getProductStockStatus(ProductModel product) =>
      getProductStockCount(product) > 0 ? 'In Stock' : 'Out of Stock';
}
