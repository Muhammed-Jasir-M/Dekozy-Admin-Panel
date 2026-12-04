import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/rounded_image.dart';
import 'package:aura_kart_admin_panel/common/widgets/loaders/animation_loader.dart';
import 'package:aura_kart_admin_panel/common/widgets/loaders/loader_animation.dart';
import 'package:aura_kart_admin_panel/features/media/controller/media_controller.dart';
import 'package:aura_kart_admin_panel/features/media/models/image_model.dart';
import 'package:aura_kart_admin_panel/features/media/screens/widgets/folder_dropdown.dart';
import 'package:aura_kart_admin_panel/features/media/screens/widgets/view_image_detalils.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../../../../utils/constants/image_strings.dart';

class MediaContent extends StatefulWidget {
  const MediaContent({
    super.key,
    required this.allowSelection,
    required this.allowMultipleSelection,
    this.alreadySelectedUrls,
    this.onImagesSelected,
  });

  final bool allowSelection;
  final bool allowMultipleSelection;
  final List<String>? alreadySelectedUrls;
  final Function(List<ImageModel> selectedImages)? onImagesSelected;

  @override
  State<MediaContent> createState() => _MediaContentState();
}

class _MediaContentState extends State<MediaContent> {
  final List<ImageModel> selectedImages = [];
  MediaCategory? _initializedForCategory;

  void _syncInitialSelection(
      List<ImageModel> images, MediaCategory currentCategory) {
    if (_initializedForCategory == currentCategory) return;

    if (widget.alreadySelectedUrls != null &&
        widget.alreadySelectedUrls!.isNotEmpty) {
      final selectedUrlsSet = Set<String>.from(widget.alreadySelectedUrls!);
      for (var image in images) {
        final shouldSelect = selectedUrlsSet.contains(image.url);
        image.isSelected.value = shouldSelect;
        if (shouldSelect && !selectedImages.contains(image)) {
          selectedImages.add(image);
        }
      }
    } else {
      for (var image in images) {
        image.isSelected.value = selectedImages.contains(image);
      }
    }
    if (images.isNotEmpty) {
      _initializedForCategory = currentCategory;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = MediaController.instance;

    return ARoundedContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Media Images Header
          ADeviceUtils.isMobileScreen(context)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Media Folders',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(width: ASizes.spaceBtwItems),
                        MediaFolderDropdown(
                          onChanged: (MediaCategory? newValue) {
                            if (newValue != null) {
                              controller.selectedPath.value = newValue;
                              controller.getMediaImages();
                            }
                          },
                        ),
                      ],
                    ),
                    if (widget.allowSelection)
                      const SizedBox(height: ASizes.spaceBtwItems),
                    if (widget.allowSelection) buildAddSelectedImagesButton(),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Media Folders',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(width: ASizes.spaceBtwItems),
                        MediaFolderDropdown(
                          onChanged: (MediaCategory? newValue) {
                            if (newValue != null) {
                              controller.selectedPath.value = newValue;
                              controller.getMediaImages();
                            }
                          },
                        ),
                      ],
                    ),
                    if (widget.allowSelection) buildAddSelectedImagesButton(),
                  ],
                ),
          const SizedBox(height: ASizes.spaceBtwSections),

          // Show Media
          Obx(
            () {
              // Get Selected Folder Images
              final currentCategory = controller.selectedPath.value;
              List<ImageModel> images = _getSelectedFolderImages(controller);

              _syncInitialSelection(images, currentCategory);

              // Loader
              if (controller.loading.value && images.isEmpty) {
                return const ALoaderAnimation();
              }

              // Empty Widget
              if (images.isEmpty) return _buildEmptyAnimationWidget(context);

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.start,
                    spacing: ASizes.spaceBtwItems / 2,
                    runSpacing: ASizes.spaceBtwItems / 2,
                    children: images
                        .map(
                          (image) => GestureDetector(
                            onTap: () => Get.dialog(ImagePopup(image: image)),
                            child: SizedBox(
                              width: 140,
                              height: 180,
                              child: Column(
                                children: [
                                  widget.allowSelection
                                      ? _buildListWithCheckBox(image)
                                      : image.isImage
                                          ? _buildSimpleList(image)
                                          : _buildSimpleArList(image),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: ASizes.sm),
                                      child: Text(
                                        image.filename,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  // Load More Media Button - Show when all images loaded
                  if (!controller.loading.value)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: ASizes.spaceBtwSections),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: ASizes.buttonWidth,
                            child: ElevatedButton.icon(
                              onPressed: () => controller.loadMoreMediaImages(),
                              label: const Text('Load More'),
                              icon: const Icon(Iconsax.arrow_down),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<ImageModel> _getSelectedFolderImages(MediaController controller) {
    List<ImageModel> images = [];

    if (controller.selectedPath.value == MediaCategory.banners) {
      images = controller.allBannerImages
          .where((image) => image.url.isNotEmpty)
          .toList();
    } else if (controller.selectedPath.value == MediaCategory.brands) {
      images = controller.allBrandImages
          .where((image) => image.url.isNotEmpty)
          .toList();
    } else if (controller.selectedPath.value == MediaCategory.categories) {
      images = controller.allCategoryImages
          .where((image) => image.url.isNotEmpty)
          .toList();
    } else if (controller.selectedPath.value == MediaCategory.products) {
      images = controller.allProductImages
          .where((image) => image.url.isNotEmpty)
          .toList();
    } else if (controller.selectedPath.value == MediaCategory.users) {
      images = controller.allUserImages
          .where((image) => image.url.isNotEmpty)
          .toList();
    } else if (controller.selectedPath.value == MediaCategory.arproducts) {
      images = controller.allArImages
          .where((image) => image.url.isNotEmpty)
          .toList();
    }

    return images;
  }

  Widget _buildEmptyAnimationWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ASizes.lg * 3),
      child: AAnimationLoaderWidget(
        width: 300,
        height: 300,
        text: 'Select your Desired Folder',
        animation: AImages.packageAnimation,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _buildSimpleList(ImageModel image) {
    return ARoundedImage(
      width: 140,
      height: 140,
      padding: ASizes.sm,
      image: image.url,
      imageType: ImageType.network,
      margin: ASizes.spaceBtwItems / 2,
      backgroundColor: AColors.primaryBackground,
    );
  }

  Widget _buildSimpleArList(ImageModel image) {
    return SizedBox(
      width: 140,
      height: 140,
      child: AbsorbPointer(
        child: ModelViewer(
          src: image.url,
          alt: image.filename,
          ar: false,
          autoRotate: true,
          cameraControls: false,
          backgroundColor: AColors.primaryBackground,
        ),
      ),
    );
  }

  Widget _buildListWithCheckBox(ImageModel image) {
    return Stack(
      children: [
        // 3D Model or Image
        image.isImage
            ? ARoundedImage(
                width: 140,
                height: 140,
                padding: ASizes.sm,
                image: image.url,
                imageType: ImageType.network,
                margin: ASizes.spaceBtwItems / 2,
                backgroundColor: AColors.primaryBackground,
              )
            : SizedBox(
                width: 140,
                height: 140,
                child: AbsorbPointer(
                  child: ModelViewer(
                    src: image.url,
                    alt: image.filename,
                    ar: false,
                    autoRotate: true,
                    cameraControls: false,
                    backgroundColor: AColors.primaryBackground,
                  ),
                ),
              ),
        Positioned(
          top: ASizes.md,
          right: ASizes.md,
          child: Obx(
            () => Checkbox(
              value: image.isSelected.value,
              onChanged: (selected) {
                if (selected != null) {
                  image.isSelected.value = selected;

                  if (selected) {
                    if (!widget.allowMultipleSelection) {
                      // If multiple selection is not allowed, uncheck other checkboxes
                      for (var otherImage in selectedImages) {
                        if (otherImage != image) {
                          otherImage.isSelected.value = false;
                        }
                      }

                      selectedImages.clear();
                    }

                    selectedImages.add(image);
                  } else {
                    selectedImages.remove(image);
                  }
                }
              },
            ),
          ),
        )
      ],
    );
  }

  Widget buildAddSelectedImagesButton() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Close Button
        SizedBox(
          width: 120,
          child: OutlinedButton.icon(
            label: const Text('Close'),
            icon: const Icon(Iconsax.close_circle),
            onPressed: () => Get.back(),
          ),
        ),
        const SizedBox(width: ASizes.spaceBtwItems),
        SizedBox(
          width: 120,
          child: ElevatedButton.icon(
            label: const Text('Add'),
            icon: const Icon(Iconsax.image),
            onPressed: () => Get.back(result: selectedImages),
          ),
        ),
      ],
    );
  }
}
