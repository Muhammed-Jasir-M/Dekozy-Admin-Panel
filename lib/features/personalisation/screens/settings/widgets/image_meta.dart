import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/features/personalisation/controllers/settings_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ImageAndMeta extends StatelessWidget {
  const ImageAndMeta({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SettingsController>()
        ? SettingsController.instance
        : Get.put(SettingsController());

    return ARoundedContainer(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Obx(() {
            final appLogo = controller.settings.value.appLogo;
            final isLoading = controller.loading.value;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AColors.softGrey,
                    border: Border.all(color: AColors.borderPrimary),
                  ),
                  child: ClipOval(
                    child: appLogo.isNotEmpty
                        ? Image.network(
                            appLogo,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Iconsax.shop,
                              size: 36,
                              color: AColors.textSecondary,
                            ),
                          )
                        : const Icon(
                            Iconsax.shop,
                            size: 36,
                            color: AColors.textSecondary,
                          ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Tooltip(
                    message: 'Change store logo',
                    child: InkWell(
                      onTap: isLoading ? null : () => controller.updateAppLogo(),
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
              controller.settings.value.appName.isNotEmpty
                  ? controller.settings.value.appName
                  : 'Dekozy',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Square PNG or JPG logo recommended',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
