import 'dart:typed_data';
import 'package:universal_html/html.dart';

import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ImageModel {
  String id;
  final String url;
  final String folder;
  final int? sizeBytes;
  String mediaCategory;
  final String filename;
  final String? publicId;
  // final String? fullPath;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? contentType;
  final String? mimeType;
  final String? format;

  // Not Mapped
  final File? file;
  final Uint8List? localImageToDisplay;
  RxBool isSelected = false.obs;

  /// Constructor
  ImageModel({
    this.id = '',
    this.mediaCategory = '',
    required this.url,
    required this.folder,
    this.publicId,
    this.sizeBytes,
    required this.filename,
    // this.fullPath,
    this.createdAt,
    this.updatedAt,
    this.contentType,
    this.file,
    this.localImageToDisplay,
    this.mimeType,
    this.format,
  });

  /// Static function to create an empty user model.
  static ImageModel empty() => ImageModel(url: '', folder: '', filename: '');

  String get createdAtFormatted => AFormatter.formatDate(createdAt);
  String get updatedAtFormatted => AFormatter.formatDate(updatedAt);

  bool get isImage {
    final type = (contentType ?? '').toLowerCase();
    final mime = (mimeType ?? '').toLowerCase();
    if (type == 'image' || type.startsWith('image/') || mime.startsWith('image/')) {
      return true;
    }
    if (type == 'raw' || type.startsWith('model/') || mime.startsWith('model/')) {
      return false;
    }
    final lowerName = filename.toLowerCase();
    return !(lowerName.endsWith('.glb') || lowerName.endsWith('.gltf'));
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  /// Convert to Json to Store in DB
  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'folder': folder,
      'publicId': publicId,
      'filename': filename,
      'sizeBytes': sizeBytes,
      // 'fullPath': fullPath,
      'createdAt': createdAt?.toUtc(),
      'contentType': contentType,
      'mediaCategory': mediaCategory,
      'mimeType': mimeType,
      'format': format,
    };
  }

  /// Convert Firestore Json and Map on Model
  factory ImageModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    if (data != null) {
      // Map Json to Model
      return ImageModel(
        id: document.id,
        url: data['url'] ?? '',
        folder: data['folder'] ?? '',
        publicId: data['publicId'] ?? '',
        filename: data['filename'] ?? '',
        sizeBytes: (data['sizeBytes'] as num?)?.toInt() ?? 0,
        createdAt: _parseDate(data['createdAt']),
        updatedAt: _parseDate(data['updatedAt']),
        contentType: data['contentType'] ?? '',
        mediaCategory: data['mediaCategory'] ?? '',
        mimeType: data['mimeType'] ?? '',
        format: data['format'] ?? '',
      );
    } else {
      return ImageModel.empty();
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ImageModel) return false;
    if (id.isNotEmpty && other.id.isNotEmpty) return id == other.id;
    return url.isNotEmpty && url == other.url;
  }

  @override
  int get hashCode => id.isNotEmpty ? id.hashCode : url.hashCode;

  // Map Cloudinary Storage Data
  factory ImageModel.fromCloudinaryResponse(
    Map<String, dynamic> response,
    String folder,
    String imageName,
    mimeType,
  ) {
    return ImageModel(
      url: response['secure_url'] ?? '',
      publicId: response['public_id'] ?? '',
      folder: folder,
      filename: imageName,
      sizeBytes: response['bytes'] ?? 0,
      contentType: response['resource_type'] ?? '',
      createdAt: DateTime.now(),
      format: response['format'] ?? '',
      mimeType: mimeType ?? '',
    );
  }
}
