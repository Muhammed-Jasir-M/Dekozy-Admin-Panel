import 'package:aura_kart_admin_panel/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/link.dart';

class AMenuItem extends StatelessWidget {
  const AMenuItem({
    super.key,
    required this.route,
    required this.icon,
    required this.itemName,
  });

  final String route;
  final IconData icon;
  final String itemName;

  @override
  Widget build(BuildContext context) {
    final menuController = Get.isRegistered<SidebarController>()
        ? Get.find<SidebarController>()
        : Get.put(SidebarController());
    final isLogout = route == 'logout';

    return Link(
      uri: !isLogout ? Uri.parse(route) : null,
      builder: (_, __) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => menuController.changeHoverItems(route),
        onExit: (_) {
          if (menuController.hoverItem.value == route) {
            menuController.changeHoverItems('');
          }
        },
        child: Obx(() {
          final isActive = !isLogout && menuController.isActive(route);
          final isHovering = !isActive && menuController.isHovering(route);

          final bgColor = isActive
              ? AColors.primarySoft
              : isHovering
                  ? (isLogout
                      ? AColors.error.withValues(alpha: 0.08)
                      : AColors.softGrey)
                  : Colors.transparent;

          final contentColor = isActive
              ? AColors.primary
              : isHovering
                  ? (isLogout ? AColors.error : AColors.textPrimary)
                  : AColors.textSecondary;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.5),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              hoverColor: Colors.transparent,
              splashColor: AColors.primary.withValues(alpha: 0.06),
              onTap: () => menuController.menuOnTap(route, context),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: isActive
                      ? Border.all(color: AColors.accent)
                      : Border.all(color: Colors.transparent),
                ),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 18,
                      color: isActive
                          ? AColors.primary
                          : isHovering
                              ? (isLogout ? AColors.error : AColors.textPrimary)
                              : AColors.iconPrimary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        itemName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5,
                          fontWeight:
                              isActive ? FontWeight.w500 : FontWeight.w400,
                          color: contentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
