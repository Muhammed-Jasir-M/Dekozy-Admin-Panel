import 'dart:typed_data';

import 'package:aura_kart_admin_panel/common/widgets/loaders/circular_loader.dart';
import 'package:aura_kart_admin_panel/data/repositories/media/media_repository.dart';
import 'package:aura_kart_admin_panel/features/media/models/image_model.dart';
import 'package:aura_kart_admin_panel/features/media/screens/widgets/media_content.dart';
import 'package:aura_kart_admin_panel/features/media/screens/widgets/media_uploader.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/text_strings.dart';
import 'package:aura_kart_admin_panel/utils/popups/dialogs.dart';
import 'package:aura_kart_admin_panel/utils/popups/full_screen_loader.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:get/get.dart';

import '../../../utils/constants/image_strings.dart';
import '../../../utils/constants/sizes.dart';

/// Controler for managing media operations
class MediaController extends GetxController {
  static MediaController get instance => Get.find();

  final RxBool loading = false.obs;

  final int initialLoadingCount = 20;
  final int loadMoreCount = 25;

  late DropzoneViewController dropzoneController;
  final RxBool showImagesUploaderSection = false.obs;
  final Rx<MediaCategory> selectedPath = MediaCategory.folders.obs;
  final RxList<ImageModel> selectedImagesToUpload = <ImageModel>[].obs;

  final RxList<ImageModel> allImages = <ImageModel>[].obs;
  final RxList<ImageModel> allBannerImages = <ImageModel>[].obs;
  final RxList<ImageModel> allProductImages = <ImageModel>[].obs;
  final RxList<ImageModel> allBrandImages = <ImageModel>[].obs;
  final RxList<ImageModel> allCategoryImages = <ImageModel>[].obs;
  final RxList<ImageModel> allUserImages = <ImageModel>[].obs;
  final RxList<ImageModel> allArImages = <ImageModel>[].obs;

  final mediaRepository = Get.put(MediaRepository());

  RxList<ImageModel>? _targetListForCategory(MediaCategory category) {
    switch (category) {
      case MediaCategory.banners:
        return allBannerImages;
      case MediaCategory.brands:
        return allBrandImages;
      case MediaCategory.categories:
        return allCategoryImages;
      case MediaCategory.products:
        return allProductImages;
      case MediaCategory.users:
        return allUserImages;
      case MediaCategory.arproducts:
        return allArImages;
      case MediaCategory.folders:
        return null;
    }
  }

  String resolveMimeType(String mimeType, String filename) {
    if (mimeType.isNotEmpty) return mimeType;
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gltf')) return 'model/gltf+json';
    if (lower.endsWith('.glb')) return 'model/gltf-binary';
    return 'application/octet-stream';
  }

  // Get Images
  Future<void> getMediaImages({bool forceRefresh = false}) async {
    try {
      final targetList = _targetListForCategory(selectedPath.value);
      if (targetList == null) {
        loading.value = false;
        return;
      }

      if (!forceRefresh && targetList.isNotEmpty) {
        return;
      }

      loading.value = true;

      final images = await mediaRepository.fetchImagesFromDatabase(
        selectedPath.value,
        initialLoadingCount,
      );

      targetList.assignAll(images);
    } catch (e) {
      ALoaders.errorSnackBar(
          title: 'Oh Snap!',
          message: 'Unable to fetch Images, Something went wrong. Try again');
    } finally {
      loading.value = false;
    }
  }

  // Load More Images
  Future<void> loadMoreMediaImages() async {
    try {
      final targetList = _targetListForCategory(selectedPath.value);
      if (targetList == null) return;

      if (targetList.isEmpty) {
        await getMediaImages(forceRefresh: true);
        return;
      }

      loading.value = true;

      final images = await mediaRepository.loadMoreImagesFromDatabase(
        selectedPath.value,
        loadMoreCount,
        targetList.last.createdAt ?? DateTime.now(),
      );

      targetList.addAll(images);
    } catch (e) {
      ALoaders.errorSnackBar(
        title: 'Oh Snap!',
        message: 'Unable to fetch more Images, Something went wrong. Try again',
      );
    } finally {
      loading.value = false;
    }
  }

  // Select Local Images on Button Click
  Future<void> selectLocalImages() async {
    final files = await dropzoneController.pickFiles(
      multiple: true,
      mime: [
        'image/jpeg',
        'image/png',
        'image/webp',
        'model/gltf+json',
        'model/gltf-binary',
      ],
    );

    if (files.isNotEmpty) {
      for (var file in files) {
        final size = await dropzoneController.getFileSize(file);

        const maxSize = 10 * 1024 * 1024; // 10MB

        if (size > maxSize) {
          ALoaders.warningSnackBar(
            title: 'File Too Large',
            message: 'Please select files under 10MB',
          );
        } else {
          // Retrieve file data as Uint8List
          final bytes = await dropzoneController.getFileData(file);

          // Extract file metadata
          final filename = await dropzoneController.getFilename(file);
          final rawMimeType = await dropzoneController.getFileMIME(file);
          final mimeType = resolveMimeType(rawMimeType, filename);

          final image = ImageModel(
            url: '',
            folder: '',
            filename: filename,
            contentType: mimeType.startsWith('image/') ? 'image' : 'raw',
            mimeType: mimeType,
            localImageToDisplay: Uint8List.fromList(bytes),
          );

          selectedImagesToUpload.add(image);
        }
      }
    }
  }

  void uploadImagesConfirmation() {
    if (selectedPath.value == MediaCategory.folders) {
      ALoaders.warningSnackBar(
        title: 'Select Folder',
        message: 'Please select the Folder in order to upload the Images.',
      );
      return;
    }

    ADialogs.defaultDialog(
      context: Get.context!,
      title: 'Upload Images',
      confirmText: 'Upload',
      onConfirm: () async => await uploadImages(),
      content:
          'Are you sure you want to upload all Images in ${selectedPath.value.name.toUpperCase()} folder?',
    );
  }

  Future<void> uploadImages() async {
    try {
      // Remove Confirmation Box
      Get.back();

      // Get the selected Category
      final selectedCategory = selectedPath.value;
      final targetList = _targetListForCategory(selectedCategory);
      if (targetList == null) {
        ALoaders.warningSnackBar(
          title: 'Select Folder',
          message: 'Please select a valid folder before uploading.',
        );
        return;
      }

      // Loader
      uploadImagesLoader();

      // Upload and add images to the target list
      // Using a reverse loop to avoid ConcurrentModificationError
      for (int i = selectedImagesToUpload.length - 1; i >= 0; i--) {
        final selectedImage = selectedImagesToUpload[i];
        final fileBytes = selectedImage.localImageToDisplay;
        if (fileBytes == null) continue;

        final folderPath = "aurakart${getSelectedPath().toLowerCase()}";
        final mime = resolveMimeType(
          selectedImage.mimeType ?? selectedImage.contentType ?? '',
          selectedImage.filename,
        );

        // Upload Image to Cloudinary
        final ImageModel uploadedImage =
            await mediaRepository.uploadImageFileCloudinary(
          fileData: fileBytes,
          mimeType: mime,
          folderPath: folderPath,
          imageName: selectedImage.filename,
        );

        // Upload Image to Firestore
        uploadedImage.mediaCategory = selectedCategory.name;
        final id = await mediaRepository.uploadImageFileInDB(uploadedImage);

        uploadedImage.id = id;

        selectedImagesToUpload.removeAt(i);
        targetList.insert(0, uploadedImage);
      }

      // Stop Loader after successful upload
      AFullScreenLoader.stopLoading();

      ALoaders.successSnackBar(
        title: 'Upload Complete',
        message: 'Media files uploaded successfully.',
      );
    } catch (e) {
      // Stop Loader in case of an error
      AFullScreenLoader.stopLoading();

      // Show a warning snack-bar for the error
      ALoaders.warningSnackBar(
        title: 'Error Uploading Images',
        message: e.toString(),
      );
    }
  }

  void uploadImagesLoader() {
    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Uploading Images'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AImages.uploadingImageIllustration,
                height: 300,
                width: 300,
              ),
              const SizedBox(height: ASizes.spaceBtwItems),
              const Text('Sit Tight, Your Images are Uploading...'),
            ],
          ),
        ),
      ),
    );
  }

  String getSelectedPath() {
    String path = '';
    switch (selectedPath.value) {
      case MediaCategory.banners:
        path = ATexts.bannersStoragePath;
        break;
      case MediaCategory.brands:
        path = ATexts.brandsStoragePath;
        break;
      case MediaCategory.categories:
        path = ATexts.categoriesStoragePath;
        break;
      case MediaCategory.products:
        path = ATexts.productsStoragePath;
        break;
      case MediaCategory.users:
        path = ATexts.usersStoragePath;
        break;
      case MediaCategory.arproducts:
        path = ATexts.arStoragePath;
        break;
      default:
        path = 'Others';
    }
    return path;
  }

  /// Popup confirmation to remove cloud image
  void removeCloudImageConfirmation(ImageModel image) {
    // Delete confirmation
    ADialogs.defaultDialog(
        context: Get.context!,
        content: 'Are you sure you want to delete this image?',
        onConfirm: () {
          // Close the previous Dialog Popup
          Get.back();

          removeCloudImage(image);
        });
  }

  void removeCloudImage(ImageModel image) async {
    try {
      // Close ImagePopup Dialog
      Get.back();

      // Show Loader
      Get.defaultDialog(
        title: '',
        barrierDismissible: false,
        backgroundColor: Colors.transparent,
        content: const PopScope(
          canPop: false,
          child: SizedBox(
            width: 150,
            height: 150,
            child: ACircularLoader(),
          ),
        ),
      );

      // Delete Image
      await mediaRepository.deleteImageFileFromCloudinary(image);
      await mediaRepository.deleteImageDataFromFirestore(image);

      final targetList = _targetListForCategory(selectedPath.value);
      targetList?.remove(image);
      update();

      AFullScreenLoader.stopLoading();

      ALoaders.successSnackBar(
        title: 'Image Deleted',
        message: 'Image successfully deleted from your cloud storage',
      );
    } catch (e) {
      AFullScreenLoader.stopLoading();
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    }
  }

  // Image Selection Bottom Sheet
  Future<List<ImageModel>?> selectImagesFromMedia({
    List<String>? selectedUrls,
    bool allowSelection = true,
    bool multipleSelection = false,
  }) async {
    showImagesUploaderSection.value = true;

    List<ImageModel>? selectedImages = await Get.bottomSheet<List<ImageModel>>(
      isScrollControlled: true,
      backgroundColor: AColors.primaryBackground,
      FractionallySizedBox(
        heightFactor: 1,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(ASizes.defaultSpace),
            child: Column(
              children: [
                const MediaUploader(),
                MediaContent(
                  allowSelection: allowSelection,
                  alreadySelectedUrls: selectedUrls ?? [],
                  allowMultipleSelection: multipleSelection,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return selectedImages;
  }
}
