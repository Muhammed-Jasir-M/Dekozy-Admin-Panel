import 'package:aura_kart_admin_panel/common/widgets/images/user_avatar.dart';
import 'package:aura_kart_admin_panel/common/widgets/shimmers/shimmer.dart';
import 'package:aura_kart_admin_panel/features/personalisation/controllers/user_controller.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AHeader extends StatelessWidget implements PreferredSizeWidget {
  const AHeader({super.key, this.scaffoldKey});

  final GlobalKey<ScaffoldState>? scaffoldKey;

  void _navigateToQuickTarget(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return;

    const routes = <String, String>{
      'dashboard': ARoutes.dashboard,
      'media': ARoutes.media,
      'category': ARoutes.categories,
      'categories': ARoutes.categories,
      'brand': ARoutes.brands,
      'brands': ARoutes.brands,
      'banner': ARoutes.banners,
      'banners': ARoutes.banners,
      'product': ARoutes.products,
      'products': ARoutes.products,
      'customer': ARoutes.customers,
      'customers': ARoutes.customers,
      'order': ARoutes.orders,
      'orders': ARoutes.orders,
      'profile': ARoutes.profile,
      'setting': ARoutes.settings,
      'settings': ARoutes.settings,
    };

    for (final entry in routes.entries) {
      if (entry.key.contains(normalized) || normalized.contains(entry.key)) {
        Get.toNamed(entry.value);
        return;
      }
    }

    ALoaders.warningSnackBar(
      title: 'No matching section',
      message:
          'Try Dashboard, Products, Orders, Categories, Brands, Banners, Customers, Media, Profile, or Settings.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<UserController>()
        ? UserController.instance
        : Get.put(UserController());
    final isDesktop = ADeviceUtils.isDesktopScreen(context);
    final isMobile = ADeviceUtils.isMobileScreen(context);

    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: AColors.white,
        border: Border(bottom: BorderSide(color: AColors.borderPrimary)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 63,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        leading: !isDesktop
            ? IconButton(
                onPressed: () => scaffoldKey?.currentState?.openDrawer(),
                icon: const Icon(Iconsax.menu, size: 20),
                tooltip: 'Menu',
              )
            : null,
        title: isDesktop
            ? SizedBox(
                width: 340,
                height: 38,
                child: TextFormField(
                  onFieldSubmitted: _navigateToQuickTarget,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    color: AColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Iconsax.search_normal_1, size: 17),
                    hintText: 'Go to section...',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              )
            : null,
        actions: [
          if (!isDesktop)
            IconButton(
              icon: const Icon(Iconsax.search_normal, size: 19),
              tooltip: 'Quick jump',
              onPressed: () {
                final searchController = TextEditingController();
                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Go to section'),
                    content: TextField(
                      controller: searchController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Products, Orders, Categories...',
                        prefixIcon: Icon(Iconsax.search_normal, size: 18),
                      ),
                      onSubmitted: (value) {
                        Navigator.of(dialogContext).pop();
                        _navigateToQuickTarget(value);
                      },
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final value = searchController.text;
                          Navigator.of(dialogContext).pop();
                          _navigateToQuickTarget(value);
                        },
                        child: const Text('Open'),
                      ),
                    ],
                  ),
                ).whenComplete(searchController.dispose);
              },
            ),
          IconButton(
            icon: const Icon(Iconsax.notification, size: 19),
            onPressed: () => Get.toNamed(ARoutes.orders),
            tooltip: 'View orders',
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => Get.toNamed(ARoutes.profile),
            borderRadius: BorderRadius.circular(8),
            hoverColor: AColors.softGrey,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(
                    () => AUserAvatar(
                      size: 34,
                      darkFallback: true,
                      imageUrl: controller.user.value.profilePicture,
                      name: controller.user.value.fullName.trim().isNotEmpty
                          ? controller.user.value.fullName
                          : 'Dekozy Admin',
                    ),
                  ),
                  if (!isMobile) ...[
                    const SizedBox(width: 10),
                    Obx(
                      () => Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          controller.loading.value
                              ? const AShimmerEffect(width: 80, height: 12)
                              : Text(
                                  controller.user.value.fullName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(fontWeight: FontWeight.w500),
                                ),
                          controller.loading.value
                              ? const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: AShimmerEffect(width: 110, height: 10),
                                )
                              : Text(
                                  controller.user.value.email,
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64);
}
