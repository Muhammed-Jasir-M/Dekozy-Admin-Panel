import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/loaders/loader_animation.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/dashboard/dashboard_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AWeekklySaleGraph extends StatelessWidget {
  const AWeekklySaleGraph({super.key});

  double _computeNiceMaxY(double maxVal) {
    if (maxVal <= 0) return 1000;
    final rawStep = maxVal / 4;
    if (rawStep <= 0) return 1000;
    var magnitude = 1.0;
    while (magnitude * 10 <= rawStep) {
      magnitude *= 10;
    }
    final normalized = rawStep / magnitude;
    double stepBase;
    if (normalized <= 1) {
      stepBase = 1;
    } else if (normalized <= 2) {
      stepBase = 2;
    } else if (normalized <= 5) {
      stepBase = 5;
    } else {
      stepBase = 10;
    }
    final step = stepBase * magnitude;
    return ((maxVal / step).ceil() + 1) * step;
  }

  String _formatAxisAmount(double value) {
    if (value == 0) return '0';
    if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(value % 100000 == 0 ? 0 : 1)}L';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}k';
    }
    return value.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    return ARoundedContainer(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final isAllTime = controller.showAllTimeWeekdaySales.value;
            final activeValues = controller.activeChartSales;
            final periodTotal = activeValues.fold<double>(0.0, (a, b) => a + b);

            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly sales',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAllTime
                          ? 'Weekday volume across all orders (${AFormatter.formatCurrency(periodTotal)})'
                          : 'Current week (${AFormatter.formatCurrency(periodTotal)})',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AColors.softGrey,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AColors.borderPrimary),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ScopePill(
                        label: 'This week',
                        selected: !isAllTime,
                        onTap: () => controller.setSalesScope(false),
                      ),
                      _ScopePill(
                        label: 'All orders',
                        selected: isAllTime,
                        onTap: () => controller.setSalesScope(true),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 24),
          Obx(
            () {
              if (controller.weeklySales.isEmpty) {
                return const SizedBox(
                  height: 300,
                  child: Center(child: ALoaderAnimation()),
                );
              }

              final sales = controller.activeChartSales;
              final maxOrder = sales.isEmpty
                  ? 0.0
                  : sales.reduce((a, b) => a > b ? a : b).toDouble();
              final niceMaxY = _computeNiceMaxY(maxOrder);
              final interval = niceMaxY / 4;
              const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

              return SizedBox(
                height: 300,
                child: BarChart(
                  BarChartData(
                    minY: 0,
                    maxY: niceMaxY,
                    alignment: BarChartAlignment.spaceAround,
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= days.length) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              space: 8,
                              meta: meta,
                              child: Text(
                                days[index],
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: AColors.darkGrey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: interval,
                          reservedSize: 48,
                          getTitlesWidget: (value, meta) {
                            return SideTitleWidget(
                              space: 8,
                              meta: meta,
                              child: Text(
                                _formatAxisAmount(value),
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11.5,
                                  color: AColors.darkGrey,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: const Border(
                        bottom: BorderSide(color: AColors.borderPrimary),
                      ),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawHorizontalLine: true,
                      drawVerticalLine: false,
                      horizontalInterval: interval,
                      getDrawingHorizontalLine: (_) => const FlLine(
                        color: AColors.borderPrimary,
                        strokeWidth: 1,
                      ),
                    ),
                    barGroups: sales
                        .asMap()
                        .entries
                        .map(
                          (entry) => BarChartGroupData(
                            x: entry.key,
                            barRods: [
                              BarChartRodData(
                                width: ADeviceUtils.isMobileScreen(context)
                                    ? 18
                                    : 28,
                                toY: entry.value,
                                color: AColors.primary,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: niceMaxY,
                                  color: AColors.softGrey,
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => AColors.secondary,
                        tooltipPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        tooltipMargin: 8,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final day = days[group.x % days.length];
                          return BarTooltipItem(
                            '$day\n${AFormatter.formatCurrency(rod.toY)}',
                            const TextStyle(
                              fontFamily: 'Poppins',
                              fontFamilyFallback: [
                                'Roboto',
                                'Noto Sans',
                                'Arial',
                                'sans-serif',
                              ],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ScopePill extends StatelessWidget {
  const _ScopePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? AColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              color: selected ? AColors.textPrimary : AColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
