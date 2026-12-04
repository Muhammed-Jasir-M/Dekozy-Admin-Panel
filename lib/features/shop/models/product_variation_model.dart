import 'package:get/get_rx/src/rx_types/rx_types.dart';

class ProductVariationModel {
  final String id;
  String sku;
  Rx<String> image;
  String? description;
  double price;
  double salePrice;
  int stock;
  int soldQuantity;
  Map<String, String> attributeValues;

  ProductVariationModel({
    required this.id,
    this.sku = '',
    String image = '',
    this.description = '',
    this.price = 0.0,
    this.salePrice = 0.0,
    this.stock = 0,
    this.soldQuantity = 0,
    required this.attributeValues,
  }) : image = image.obs;

  /// Create Empty function for clean code
  static ProductVariationModel empty() =>
      ProductVariationModel(id: '', attributeValues: {});

  /// Json format
  toJson() {
    return {
      'Id': id,
      'Image': image.value,
      'Description': description,
      'Price': price,
      'SalePrice': salePrice,
      'SKU': sku,
      'Stock': stock,
      'SoldQuantity': soldQuantity,
      'AttributeValues': attributeValues,
    };
  }

  /// Map Json oriented document snapshot from Firebase to Model
  factory ProductVariationModel.fromJson(Map<String, dynamic> document) {
    final data = document;

    if (data.isEmpty) return ProductVariationModel.empty();

    return ProductVariationModel(
      id: data['Id']?.toString() ?? '',
      price: (data['Price'] as num?)?.toDouble() ??
          double.tryParse((data['Price'] ?? 0.0).toString()) ??
          0.0,
      sku: data['SKU']?.toString() ?? '',
      description: data['Description']?.toString() ?? '',
      stock: (data['Stock'] as num?)?.toInt() ?? 0,
      soldQuantity: (data['SoldQuantity'] as num?)?.toInt() ?? 0,
      salePrice: (data['SalePrice'] as num?)?.toDouble() ??
          double.tryParse((data['SalePrice'] ?? 0.0).toString()) ??
          0.0,
      image: data['Image']?.toString() ?? '',
      attributeValues: data['AttributeValues'] is Map
          ? Map<String, String>.from(
              (data['AttributeValues'] as Map)
                  .map((k, v) => MapEntry(k.toString(), v.toString())),
            )
          : {},
    );
  }
}
