import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/rounded_image.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/banner/edit_banner_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/banner_model.dart';
import 'package:aura_kart_admin_panel/routes/app_screens.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/image_strings.dart';
import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../utils/constants/colors.dart';

class EditBannerForm extends StatefulWidget {
  const EditBannerForm({super.key, required this.banner});

  final BannerModel banner;

  @override
  State<EditBannerForm> createState() => _EditBannerFormState();
}

class _EditBannerFormState extends State<EditBannerForm> {
  late final EditBannerController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(EditBannerController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.init(widget.banner);
    });
  }

  @override
  void didUpdateWidget(covariant EditBannerForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banner.id != widget.banner.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.init(widget.banner);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: ARoundedContainer(
        width: double.infinity,
        padding: const EdgeInsets.all(ASizes.defaultSpace),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Heading
              const SizedBox(height: ASizes.sm),
              Text('Update Banner',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: ASizes.spaceBtwSections),

              // Image Uploader & Featured Checkbox
              Column(
                children: [
                  Obx(
                    () => GestureDetector(
                      onTap: () => controller.pickImage(),
                      child: ARoundedImage(
                        width: 400,
                        height: 200,
                        backgroundColor: AColors.primaryBackground,
                        image: controller.imageURL.value.isNotEmpty
                            ? controller.imageURL.value
                            : AImages.defaultImage,
                        imageType: controller.imageURL.value.isNotEmpty
                            ? ImageType.network
                            : ImageType.asset,
                      ),
                    ),
                  ),
                  const SizedBox(height: ASizes.spaceBtwItems),
                  TextButton(
                    onPressed: () => controller.pickImage(),
                    child: const Text('Select Image'),
                  ),
                ],
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields),

              Text('Make your Banner Active or InActive',
                  style: Theme.of(context).textTheme.bodyMedium),
              Obx(
                () => CheckboxMenuButton(
                  value: controller.isActive.value,
                  onChanged: (value) =>
                      controller.isActive.value = value ?? false,
                  child: const Text('Active'),
                ),
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields),

              // Dropdown Menu Screens
              Obx(
                () {
                  final items = AppScreens.allAppScreenItems;
                  final currentTarget = items.contains(controller.targetScreen.value)
                      ? controller.targetScreen.value
                      : items.first;

                  return DropdownButton<String>(
                    value: currentTarget,
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        controller.targetScreen.value = newValue;
                      }
                    },
                    items: items.map<DropdownMenuItem<String>>(
                      (value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      },
                    ).toList(),
                  );
                },
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields * 2),

              // Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => controller.updateBanner(widget.banner),
                  child: const Text('Update'),
                ),
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields * 2),
            ],
          ),
        ),
      ),
    );
  }
}
