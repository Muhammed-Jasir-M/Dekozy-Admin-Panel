import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/repositories/authentication/authentication_repository.dart';

class SidebarController extends GetxController {
  final activeItem = ARoutes.dashboard.obs;
  final hoverItem = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final current = Get.currentRoute;
    if (ARoutes.sidebarMenuItems.contains(current)) {
      activeItem.value = current;
    }
  }

  void changeActiveItems(String route) => activeItem.value = route;

  void changeHoverItems(String route) {
    hoverItem.value = isActive(route) ? '' : route;
  }

  bool isActive(String route) => activeItem.value == route;
  bool isHovering(String route) => hoverItem.value == route;

  Future<void> menuOnTap(String route, [BuildContext? context]) async {
    if (context != null) {
      Scaffold.maybeOf(context)?.closeDrawer();
    }

    if (route == 'logout') {
      try {
        await AuthenticationRepository.instance.logout();
      } catch (e) {
        ALoaders.errorSnackBar(title: 'Logout Failed', message: e.toString());
      }
      return;
    }

    if (!isActive(route)) {
      changeActiveItems(route);
      Get.toNamed(route);
    }
  }
}
