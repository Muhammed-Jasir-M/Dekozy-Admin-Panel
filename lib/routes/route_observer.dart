import 'package:aura_kart_admin_panel/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppRouteObserver extends GetObserver {
  void _syncActiveRoute(Route<dynamic>? route) {
    final routeName = route?.settings.name;
    if (routeName == null) return;

    final sidebarController = Get.isRegistered<SidebarController>()
        ? Get.find<SidebarController>()
        : Get.put(SidebarController());

    for (final menuRoute in ARoutes.sidebarMenuItems) {
      if (routeName == menuRoute) {
        sidebarController.activeItem.value = menuRoute;
        break;
      }
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _syncActiveRoute(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _syncActiveRoute(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _syncActiveRoute(newRoute);
  }
}
