import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  String id;
  String name;
  String image;
  String parentId;
  bool isFeatured;
  DateTime? createdAt;
  DateTime? updatedAt;

  CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    this.isFeatured = false,
    this.parentId = '',
    this.createdAt,
    this.updatedAt,
  });

  String get formattedDate => AFormatter.formatDate(createdAt);
  String get formattedUpdatedAtDate => AFormatter.formatDate(updatedAt);

  /// Empty helper function
  static CategoryModel empty() =>
      CategoryModel(id: '', image: '', name: '', isFeatured: false);

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  /// Convert Model to Json structure so that you can store data in Firebase
  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Image': image,
      'ParentId': parentId,
      'IsFeatured': isFeatured,
      'CreatedAt': createdAt,
      'UpdatedAt': updatedAt ?? DateTime.now(),
    };
  }

  /// Map Json oriented document snapshot from Firebase to CategoryModel
  factory CategoryModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    if (data != null) {
      return CategoryModel(
        id: document.id,
        name: (data['Name'] ?? '').toString(),
        image: (data['Image'] ?? '').toString(),
        parentId: (data['ParentId'] ?? '').toString(),
        isFeatured: data['IsFeatured'] as bool? ?? false,
        createdAt: _parseDate(data['CreatedAt']),
        updatedAt: _parseDate(data['UpdatedAt']),
      );
    } else {
      return CategoryModel.empty();
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CategoryModel) return false;
    return id.isNotEmpty && id == other.id;
  }

  @override
  int get hashCode => id.isNotEmpty ? id.hashCode : super.hashCode;
}
