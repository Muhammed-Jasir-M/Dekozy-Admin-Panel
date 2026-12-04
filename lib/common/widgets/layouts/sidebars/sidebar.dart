import 'package:aura_kart_admin_panel/common/widgets/images/circular_image.dart';
import 'package:aura_kart_admin_panel/common/widgets/layouts/sidebars/menu/menu_item.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/widgets/auth_form_widgets.dart';
import 'package:aura_kart_admin_panel/features/personalisation/controllers/settings_controller.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ASidebar extends StatelessWidget {
  const ASidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.isRegistered<SettingsController>()
        ? SettingsController.instance
        : Get.put(SettingsController());

    return Drawer(
      shape: const BeveledRectangleBorder(),
      backgroundColor: AColors.white,
      child: Container(
        decoration: const BoxDecoration(
          color: AColors.white,
          border: Border(right: BorderSide(color: AColors.borderPrimary)),
        ),
        child: Column(
          children: [
            // Compact Top Brand Bar aligned to 64px header height
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AColors.borderPrimary)),
              ),
              child: Obx(() {
                final settings = settingsController.settings.value;
                final hasCustomLogo = settings.appLogo.isNotEmpty;
                if (hasCustomLogo) {
                  return Row(
                    children: [
                      ACircularImage(
                        width: 34,
                        height: 34,
                        padding: 0,
                        margin: 0,
                        backgroundColor: AColors.softGrey,
                        imageType: ImageType.network,
                        image: settings.appLogo,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              settings.appName.isNotEmpty
                                  ? settings.appName
                                  : 'Dekozy',
                              style: Theme.of(context).textTheme.titleLarge,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Admin Console',
                              style: Theme.of(context).textTheme.labelSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return const Align(
                  alignment: Alignment.centerLeft,
                  child: ADekozyBrandMark(compact: true),
                );
              }),
            ),

            // Navigation items
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
                      child: Text(
                        'Workspace',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AColors.darkGrey,
                            ),
                      ),
                    ),
                    const AMenuItem(
                      route: ARoutes.dashboard,
                      icon: Iconsax.status,
                      itemName: 'Dashboard',
                    ),
                    const AMenuItem(
                      route: ARoutes.media,
                      icon: Iconsax.image,
                      itemName: 'Media',
                    ),
                    const AMenuItem(
                      route: ARoutes.categories,
                      icon: Iconsax.category_2,
                      itemName: 'Categories',
                    ),
                    const AMenuItem(
                      route: ARoutes.brands,
                      icon: Iconsax.dcube,
                      itemName: 'Brands',
                    ),
                    const AMenuItem(
                      route: ARoutes.banners,
                      icon: Iconsax.picture_frame,
                      itemName: 'Banners',
                    ),
                    const AMenuItem(
                      route: ARoutes.products,
                      icon: Iconsax.shopping_bag,
                      itemName: 'Products',
                    ),
                    const AMenuItem(
                      route: ARoutes.customers,
                      icon: Iconsax.profile_2user,
                      itemName: 'Customers',
                    ),
                    const AMenuItem(
                      route: ARoutes.orders,
                      icon: Iconsax.box,
                      itemName: 'Orders',
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 18, 10, 6),
                      child: Text(
                        'Account',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AColors.darkGrey,
                            ),
                      ),
                    ),
                    const AMenuItem(
                      route: ARoutes.profile,
                      icon: Iconsax.user,
                      itemName: 'Profile',
                    ),
                    const AMenuItem(
                      route: ARoutes.settings,
                      icon: Iconsax.setting,
                      itemName: 'Settings',
                    ),
                  ],
                ),
              ),
            ),

            // Pinned Logout footer
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AColors.borderPrimary)),
              ),
              child: const AMenuItem(
                route: 'logout',
                icon: Iconsax.logout,
                itemName: 'Log out',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
