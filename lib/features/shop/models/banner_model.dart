import 'package:cloud_firestore/cloud_firestore.dart';

class BannerModel {
  String? id;
  String imageUrl;
  String targetScreen;
  bool active;

  BannerModel({
    this.id,
    required this.imageUrl,
    required this.targetScreen,
    required this.active,
  });

  Map<String, dynamic> toJson() {
    return {
      'ImageUrl': imageUrl,
      'TargetScreen': targetScreen,
      'Active': active,
    };
  }

  factory BannerModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>? ?? {};
    return BannerModel(
      id: snapshot.id,
      imageUrl: (data['ImageUrl'] ?? '').toString(),
      targetScreen: (data['TargetScreen'] ?? '').toString(),
      active: data['Active'] as bool? ?? false,
    );
  }

  static BannerModel empty() =>
      BannerModel(id: '', imageUrl: '', targetScreen: '', active: false);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BannerModel) return false;
    return (id ?? '').isNotEmpty && id == other.id;
  }

  @override
  int get hashCode => (id ?? '').isNotEmpty ? id.hashCode : super.hashCode;
}
