import 'dart:convert';
import 'dart:typed_data';
import 'package:aura_kart_admin_panel/utils/constants/api_constants.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../features/media/models/image_model.dart';
import '../exceptions/cloudinary_exceptions.dart';

/// Helper functions for cloud-related operations.
class ACloudHelperFunctions {
  /// Helper function to check the state of a single database record.
  ///
  /// Returns a Widget based on the state of the snapshot.
  /// If data is still loading, it returns a CircularProgressIndicator.
  /// If no data is found, it returns a generic "No Data Found" message.
  /// If an error occurs, it returns a generic error message.
  /// Otherwise, it returns null.
  static Widget? checkSingleRecordState<T>(AsyncSnapshot<T> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return const Center(child: Text('Something went wrong.'));
    }

    if (!snapshot.hasData || snapshot.data == null) {
      return const Center(child: Text('No Data Found!'));
    }

    return null;
  }

  /// Helper function to check the state of multiple (list) database records.
  ///
  /// Returns a Widget based on the state of the snapshot.
  /// If data is still loading, it returns a CircularProgressIndicator.
  /// If no data is found, it returns a generic "No Data Found" message or a custom nothingFoundWidget if provided.
  /// If an error occurs, it returns a generic error message.
  /// Otherwise, it returns null.
  static Widget? checkMultiRecordState<T>({
    required AsyncSnapshot<List<T>> snapshot,
    Widget? loader,
    Widget? error,
    Widget? nothingFound,
  }) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      if (loader != null) return loader;
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      if (error != null) return error;
      return const Center(child: Text('Something went wrong.'));
    }

    if (!snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
      if (nothingFound != null) return nothingFound;
      return const Center(child: Text('No Data Found!'));
    }

    return null;
  }

  static String resolveCloudinaryResourceType(ImageModel image) {
    final type = (image.contentType ?? '').toLowerCase();
    final mime = (image.mimeType ?? '').toLowerCase();
    if (type == 'image' || type.startsWith('image/') || mime.startsWith('image/')) {
      return 'image';
    }
    if (type == 'raw' ||
        type.startsWith('model/') ||
        mime.startsWith('model/') ||
        image.filename.toLowerCase().endsWith('.glb') ||
        image.filename.toLowerCase().endsWith('.gltf')) {
      return 'raw';
    }
    return 'image';
  }

  /// Upload any Image using Uint8List
  Future<ImageModel> uploadImageFileCloudinary({
    required Uint8List fileData,
    required String mimeType,
    required String folderPath,
    required String imageName,
  }) async {
    try {
      final cloudinaryCloudName = APIConstants.cloudinaryCloudName;
      if (cloudinaryCloudName.isEmpty) {
        throw const ACloudinaryException('invalid_credentials');
      }

      final resourceType = mimeType.startsWith('image/') ? 'image' : 'raw';

      final cloudinaryUploadUrl = APIConstants.getCloudinaryUploadUrl(cloudinaryCloudName, resourceType);

      final uri = Uri.parse(cloudinaryUploadUrl);

      var request = http.MultipartRequest('POST', uri);

      request.fields['upload_preset'] = APIConstants.cloudinaryUploadPreset;

      request.fields['resource_type'] = resourceType;

      request.fields['folder'] = folderPath;

      request.files.add(http.MultipartFile.fromBytes(
        'file',
        fileData,
        filename: imageName,
      ));

      // Send the request
      final response = await request.send();

      // Parse the response
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = jsonDecode(responseBody);

        // Create the ImageModel from the response
        return ImageModel.fromCloudinaryResponse(
          jsonResponse,
          folderPath,
          imageName,
          mimeType,
        );
      } else {
        final error = await response.stream.bytesToString();
        throw Exception('Failed to upload image: $error');
      }
    } on ACloudinaryException catch (e) {
      throw ACloudinaryException(e.code).message;
    } catch (e) {
      throw e.toString();
    }
  }

  // Delete file from Cloudinary & corresponding document from Firebase
  Future<void> deleteImageFileFromCloudinary(ImageModel image) async {
    try {
      final cloudinaryCloudName = APIConstants.cloudinaryCloudName;
      if (cloudinaryCloudName.isEmpty) {
        throw const ACloudinaryException('invalid_credentials');
      }

      final publicId = image.publicId ?? '';
      if (publicId.isEmpty) {
        throw const ACloudinaryException('resource_not_found');
      }

      final resourceType = resolveCloudinaryResourceType(image);

      final deleteUrl = APIConstants.getCloudinaryDeleteUrl(cloudinaryCloudName, resourceType);

      final uri = Uri.parse(deleteUrl);

      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      final signatureString =
          'public_id=$publicId&timestamp=$timestamp${APIConstants.cloudinaryApiSecret}';

      final bytes = utf8.encode(signatureString);
      final signature = sha1.convert(bytes).toString();

      final response = await http.post(
        uri,
        body: {
          'public_id': publicId,
          'timestamp': timestamp.toString(),
          'api_key': APIConstants.cloudinaryApiKey,
          'signature': signature,
        },
      );

      if (response.statusCode == 200) {
        // final jsonResponse = jsonDecode(response.body); 
      } else {
        throw Exception(
            'Failed to delete image from Cloudinary: ${response.body}');
      }
    } on ACloudinaryException catch (e) {
      throw ACloudinaryException(e.code).message;
    } catch (e) {
      throw e.toString();
    }
  }

  /// Retrieve the download URL from a given Cloudinary URL (use this when you already have the image's Cloudinary URL)
  static Future<String> getURLFromCloudinaryURI(String url) async {
    try {
      if (url.isEmpty) return '';
      return url;
    } catch (e) {
      throw 'Something went wrong.';
    }
  }
}
