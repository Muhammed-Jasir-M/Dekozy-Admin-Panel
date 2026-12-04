import 'package:aura_kart_admin_panel/features/shop/models/category_model.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BrandModel {
  String id;
  String name;
  String image;
  bool isFeatured;
  int? productsCount;
  DateTime? createdAt;
  DateTime? updatedAt;

  // not mapped
  List<CategoryModel>? brandCategories;

  BrandModel({
    required this.id,
    required this.image,
    required this.name,
    this.isFeatured = false,
    this.productsCount,
    this.createdAt,
    this.updatedAt,
    this.brandCategories,
  });

  String get formattedDate => AFormatter.formatDate(createdAt);

  String get formatUpdatedAtDate => AFormatter.formatDate(updatedAt);

  /// Empty Helper Function
  static BrandModel empty() => BrandModel(id: '', name: '', image: '');

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  /// Convert model to Json structure so that you can store data in FireBase
  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'Name': name,
      'Image': image,
      'CreatedAt': createdAt,
      'IsFeatured': isFeatured,
      'ProductsCount': productsCount ?? 0,
      'UpdatedAt': updatedAt ?? DateTime.now(),
    };
  }

  /// Map Json oriented document snapshot from Firebase to BrandModel
  factory BrandModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();

    if (data != null) {
      return BrandModel(
        id: document.id,
        name: (data['Name'] ?? '').toString(),
        image: (data['Image'] ?? '').toString(),
        isFeatured: data['IsFeatured'] as bool? ?? false,
        productsCount: (data['ProductsCount'] as num?)?.toInt() ??
            int.tryParse((data['ProductsCount'] ?? '').toString()) ??
            0,
        createdAt: _parseDate(data['CreatedAt']),
        updatedAt: _parseDate(data['UpdatedAt']),
      );
    } else {
      return BrandModel.empty();
    }
  }

  /// Map Json oriented map from Firebase to BrandModel
  factory BrandModel.fromJson(Map<String, dynamic> document) {
    final data = document;

    if (data.isNotEmpty) {
      return BrandModel(
        id: (data['Id'] ?? '').toString(),
        name: (data['Name'] ?? '').toString(),
        image: (data['Image'] ?? '').toString(),
        isFeatured: data['IsFeatured'] as bool? ?? false,
        productsCount: (data['ProductsCount'] as num?)?.toInt() ??
            int.tryParse((data['ProductsCount'] ?? '').toString()) ??
            0,
        createdAt: _parseDate(data['CreatedAt']),
        updatedAt: _parseDate(data['UpdatedAt']),
      );
    } else {
      return BrandModel.empty();
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BrandModel) return false;
    return id.isNotEmpty && id == other.id;
  }

  @override
  int get hashCode => id.isNotEmpty ? id.hashCode : super.hashCode;
}
