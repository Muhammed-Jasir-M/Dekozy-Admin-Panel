import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'brand_model.dart';
import 'product_attribute_model.dart';
import 'product_variation_model.dart';

class ProductModel {
  String id;
  int stock;
  String? sku;
  double price;
  String title;
  DateTime? date;
  double salePrice;
  String thumbnail;
  String armodel;
  bool? isFeatured;
  BrandModel? brand;
  String? description;
  String? categoryId;
  List<String>? images;
  String productType;
  int soldQuantity;
  List<ProductAttributeModel>? productAttributes;
  List<ProductVariationModel>? productVariations;

  ProductModel({
    required this.id,
    required this.title,
    required this.stock,
    required this.price,
    required this.thumbnail,
    required this.armodel,
    required this.productType,
    this.soldQuantity = 0,
    this.sku,
    this.brand,
    this.date,
    this.images,
    this.salePrice = 0.0,
    this.isFeatured,
    this.categoryId,
    this.description,
    this.productAttributes,
    this.productVariations,
  });

  String get formattedDate => AFormatter.formatDate(date);

  /// Create Empty func for clean code
  static ProductModel empty() => ProductModel(
        id: '',
        title: '',
        stock: 0,
        price: 0,
        thumbnail: '',
        armodel: '',
        productType: '',
      );

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  /// Json Format
  Map<String, dynamic> toJson() {
    return {
      'SKU': sku,
      'Title': title,
      'Stock': stock,
      'Price': price,
      'Images': images ?? [],
      'Thumbnail': thumbnail,
      'ArModel': armodel,
      'SalePrice': salePrice,
      'IsFeatured': isFeatured,
      'CategoryId': categoryId,
      'Brand': brand?.toJson(),
      'Description': description,
      'ProductType': productType,
      'SoldQuantity': soldQuantity,
      'Date': date,
      'ProductAttributes': productAttributes != null
          ? productAttributes!.map((e) => e.toJson()).toList()
          : [],
      'ProductVariations': productVariations != null
          ? productVariations!.map((e) => e.toJson()).toList()
          : [],
    };
  }

  /// Map Json-oriented document snapshot from Firebase to Model
  factory ProductModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    if (data == null) return ProductModel.empty();
    return ProductModel._fromMap(document.id, data);
  }

  /// Map Json-oriented query snapshot from Firebase to Model
  factory ProductModel.fromQuerySnapshot(
      QueryDocumentSnapshot<Object?> document) {
    final data = document.data() as Map<String, dynamic>? ?? {};
    return ProductModel._fromMap(document.id, data);
  }

  factory ProductModel._fromMap(String id, Map<String, dynamic> data) {
    return ProductModel(
      id: id,
      sku: data['SKU']?.toString() ?? '',
      title: data['Title']?.toString() ?? '',
      stock: (data['Stock'] as num?)?.toInt() ?? 0,
      soldQuantity: (data['SoldQuantity'] as num?)?.toInt() ?? 0,
      isFeatured: data['IsFeatured'] as bool? ?? false,
      price: (data['Price'] as num?)?.toDouble() ??
          double.tryParse((data['Price'] ?? 0.0).toString()) ??
          0.0,
      salePrice: (data['SalePrice'] as num?)?.toDouble() ??
          double.tryParse((data['SalePrice'] ?? 0.0).toString()) ??
          0.0,
      thumbnail: data['Thumbnail']?.toString() ?? '',
      armodel: data['ArModel']?.toString() ?? '',
      categoryId: data['CategoryId']?.toString() ?? '',
      description: data['Description']?.toString() ?? '',
      productType: data['ProductType']?.toString() ?? '',
      date: _parseDate(data['Date']),
      brand: data['Brand'] is Map<String, dynamic>
          ? BrandModel.fromJson(data['Brand'] as Map<String, dynamic>)
          : BrandModel.empty(),
      images: data['Images'] is List
          ? List<String>.from((data['Images'] as List).map((e) => e.toString()))
          : [],
      productAttributes: data['ProductAttributes'] is List
          ? (data['ProductAttributes'] as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .map((e) => ProductAttributeModel.fromJson(e))
              .toList()
          : [],
      productVariations: data['ProductVariations'] is List
          ? (data['ProductVariations'] as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .map((e) => ProductVariationModel.fromJson(e))
              .toList()
          : [],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ProductModel) return false;
    return id.isNotEmpty && id == other.id;
  }

  @override
  int get hashCode => id.isNotEmpty ? id.hashCode : super.hashCode;
}
