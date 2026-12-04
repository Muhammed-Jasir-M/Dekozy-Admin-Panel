import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/user_avatar.dart';
import 'package:aura_kart_admin_panel/features/personalisation/controllers/user_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ImageAndMeta extends StatelessWidget {
  const ImageAndMeta({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<UserController>()
        ? UserController.instance
        : Get.put(UserController());

    return ARoundedContainer(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Obx(() {
            final pictureUrl = controller.user.value.profilePicture;
            final displayName = controller.user.value.fullName.trim().isNotEmpty
                ? controller.user.value.fullName
                : 'Dekozy Admin';
            final isLoading = controller.loading.value;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                AUserAvatar(
                  size: 104,
                  fontSize: 30,
                  darkFallback: true,
                  imageUrl: pictureUrl,
                  name: displayName,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Tooltip(
                    message: 'Change avatar',
                    child: InkWell(
                      onTap: isLoading
                          ? null
                          : () => controller.updateProfilePicture(),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AColors.white, width: 2),
                        ),
                        child: isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(7),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Iconsax.camera,
                                size: 15,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 16),
          Obx(
            () => Text(
              controller.user.value.fullName.trim().isNotEmpty
                  ? controller.user.value.fullName
                  : 'Admin User',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          Obx(
            () => Text(
              controller.user.value.email,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AColors.primarySoft,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AColors.accent),
            ),
            child: const Text(
              'Administrator',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
