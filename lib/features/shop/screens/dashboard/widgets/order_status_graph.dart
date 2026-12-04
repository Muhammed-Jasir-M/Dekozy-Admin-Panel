import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/loaders/loader_animation.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/dashboard/dashboard_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AOrderStatusPieChart extends StatelessWidget {
  const AOrderStatusPieChart({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DashboardController.instance;

    return ARoundedContainer(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order status',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Obx(
                () => Text(
                  '${controller.totalOrdersCount} total',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Obx(
            () {
              if (controller.orderStatusData.isEmpty) {
                return const SizedBox(
                  height: 240,
                  child: Center(child: ALoaderAnimation()),
                );
              }

              final totalCount = controller.orderStatusData.values
                  .fold<int>(0, (sum, val) => sum + val);

              if (totalCount == 0) {
                return const SizedBox(
                  height: 220,
                  child: Center(
                    child: Text(
                      'No orders recorded yet',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13.5,
                        color: AColors.darkGrey,
                      ),
                    ),
                  ),
                );
              }

              return SizedBox(
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 56,
                        startDegreeOffset: -90,
                        sections: controller.orderStatusData.entries
                            .where((entry) => entry.value > 0)
                            .map((entry) {
                          final status = entry.key;
                          final count = entry.value;

                          return PieChartSectionData(
                            showTitle: false,
                            value: count.toDouble(),
                            radius: 38,
                            color: AHelperFunctions.getOrderStatusColor(status),
                          );
                        }).toList(),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$totalCount',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: AColors.textPrimary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const Text(
                          'Orders',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: AColors.darkGrey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AColors.borderPrimary),
          const SizedBox(height: 8),
          Obx(
            () => Column(
              children: controller.orderStatusData.entries.map((entry) {
                final OrderStatus status = entry.key;
                final int count = entry.value;
                final double totalAmount = controller.totalAmounts[status] ?? 0;
                final String displayStatus =
                    controller.getOrderStatusName(status);
                final Color dotColor =
                    AHelperFunctions.getOrderStatusColor(status);

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          displayStatus,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '$count',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AColors.textSecondary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 108,
                        child: Text(
                          AFormatter.formatCurrency(totalAmount),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontFamilyFallback: [
                              'Roboto',
                              'Noto Sans',
                              'Arial',
                              'sans-serif',
                            ],
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AColors.textPrimary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
