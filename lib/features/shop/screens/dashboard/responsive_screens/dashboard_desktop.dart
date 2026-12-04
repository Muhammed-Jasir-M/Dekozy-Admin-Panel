import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/dashboard/dashboard_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/dashboard/table/data_table.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/dashboard/widgets/dashboard_card.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/dashboard/widgets/weekly_sales.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../widgets/order_status_graph.dart';

class DashboardDesktopScreen extends StatelessWidget {
  const DashboardDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 4),
            Text(
              'Store revenue, order volume, and customer overview',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: ADashboardCard(
                      headingIcon: Iconsax.wallet_2,
                      title: 'Sales total',
                      subTitle:
                          AFormatter.formatCurrency(controller.totalRevenue),
                      deltaPercent: controller.revenueDeltaPercent,
                      fallbackMeta: '${controller.totalOrdersCount} orders total',
                      onTap: () => Get.toNamed(ARoutes.orders),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ADashboardCard(
                      headingIcon: Iconsax.receipt_2_1,
                      title: 'Avg order value',
                      subTitle: AFormatter.formatCurrency(
                        controller.averageOrderValue,
                      ),
                      deltaPercent: controller.averageOrderValueDeltaPercent,
                      fallbackMeta: 'Per order average',
                      onTap: () => Get.toNamed(ARoutes.orders),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ADashboardCard(
                      headingIcon: Iconsax.box,
                      title: 'Total orders',
                      subTitle: '${controller.totalOrdersCount}',
                      deltaPercent: controller.ordersDeltaPercent,
                      fallbackMeta: 'All recorded orders',
                      onTap: () => Get.toNamed(ARoutes.orders),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ADashboardCard(
                      headingIcon: Iconsax.profile_2user,
                      title: 'Customers',
                      subTitle: '${controller.totalCustomersCount}',
                      deltaPercent: controller.customersDeltaPercent,
                      fallbackMeta: 'Registered accounts',
                      onTap: () => Get.toNamed(ARoutes.customers),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      const AWeekklySaleGraph(),
                      const SizedBox(height: 20),
                      ARoundedContainer(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Recent orders',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                                TextButton(
                                  onPressed: () => Get.toNamed(ARoutes.orders),
                                  child: const Text(
                                    'View all',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const DashboardOrderTable(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                const Expanded(child: AOrderStatusPieChart()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
