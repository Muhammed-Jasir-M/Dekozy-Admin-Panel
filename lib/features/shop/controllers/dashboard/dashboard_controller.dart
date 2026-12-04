import 'package:aura_kart_admin_panel/data/abstract/base_data_table_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/customer/customer_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/order/order_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:get/get.dart';

class DashboardController extends ABaseController<OrderModel> {
  static DashboardController get instance => Get.find();

  final orderController = Get.put(OrderController());
  final customerController = Get.put(CustomerController());

  final RxList<double> weeklySales = <double>[].obs;
  final RxList<double> allTimeWeekdaySales = <double>[].obs;
  final RxBool showAllTimeWeekdaySales = false.obs;
  final RxMap<OrderStatus, int> orderStatusData = <OrderStatus, int>{}.obs;
  final RxMap<OrderStatus, double> totalAmounts = <OrderStatus, double>{}.obs;

  @override
  Future<List<OrderModel>> fetchItems() async {
    if (orderController.allItems.isEmpty) {
      await orderController.fetchData();
    }

    if (customerController.allItems.isEmpty) {
      await customerController.fetchData();
    }

    _calculateWeeklySales();
    _calculateOrderStatusData();

    return orderController.allItems;
  }

  void recalculateMetrics() {
    _calculateWeeklySales();
    _calculateOrderStatusData();
  }

  void _calculateWeeklySales() {
    final currentWeekTotals = List<double>.filled(7, 0.0);
    final historicalTotals = List<double>.filled(7, 0.0);
    final DateTime currentWeekStart =
        AHelperFunctions.getStartOfWeek(DateTime.now());

    for (var order in orderController.allItems) {
      int index = (order.orderDate.weekday - 1) % 7;
      index = index < 0 ? index + 7 : index;
      historicalTotals[index] += order.totalAmount;

      final DateTime orderWeekStart =
          AHelperFunctions.getStartOfWeek(order.orderDate);
      if (orderWeekStart == currentWeekStart) {
        currentWeekTotals[index] += order.totalAmount;
      }
    }

    weeklySales.value = currentWeekTotals;
    allTimeWeekdaySales.value = historicalTotals;

    final hasThisWeekSales = currentWeekTotals.any((v) => v > 0);
    final hasAnySales = historicalTotals.any((v) => v > 0);
    showAllTimeWeekdaySales.value = !hasThisWeekSales && hasAnySales;
  }

  List<double> get activeChartSales =>
      showAllTimeWeekdaySales.value ? allTimeWeekdaySales : weeklySales;

  void setSalesScope(bool allTime) {
    showAllTimeWeekdaySales.value = allTime;
  }

  double get totalRevenue => orderController.allItems.fold<double>(
        0.0,
        (sum, order) => sum + order.totalAmount,
      );

  double get averageOrderValue => orderController.allItems.isEmpty
      ? 0.0
      : totalRevenue / orderController.allItems.length;

  int get totalOrdersCount => orderController.allItems.length;

  int get totalCustomersCount => customerController.allItems.length;

  /// Computes true % delta comparing the last 30 days to the preceding 30 days.
  /// Returns null when the prior 30-day period has no baseline data.
  int? _percentChange(double current, double previous) {
    if (previous <= 0) return null;
    return (((current - previous) / previous) * 100).round();
  }

  int? get revenueDeltaPercent {
    final now = DateTime.now();
    final recentCutoff = now.subtract(const Duration(days: 30));
    final priorCutoff = now.subtract(const Duration(days: 60));

    double recent = 0;
    double prior = 0;
    for (final order in orderController.allItems) {
      if (!order.orderDate.isBefore(recentCutoff)) {
        recent += order.totalAmount;
      } else if (!order.orderDate.isBefore(priorCutoff)) {
        prior += order.totalAmount;
      }
    }
    return _percentChange(recent, prior);
  }

  int? get ordersDeltaPercent {
    final now = DateTime.now();
    final recentCutoff = now.subtract(const Duration(days: 30));
    final priorCutoff = now.subtract(const Duration(days: 60));

    double recent = 0;
    double prior = 0;
    for (final order in orderController.allItems) {
      if (!order.orderDate.isBefore(recentCutoff)) {
        recent += 1;
      } else if (!order.orderDate.isBefore(priorCutoff)) {
        prior += 1;
      }
    }
    return _percentChange(recent, prior);
  }

  int? get averageOrderValueDeltaPercent {
    final now = DateTime.now();
    final recentCutoff = now.subtract(const Duration(days: 30));
    final priorCutoff = now.subtract(const Duration(days: 60));

    double recentSum = 0;
    int recentCount = 0;
    double priorSum = 0;
    int priorCount = 0;

    for (final order in orderController.allItems) {
      if (!order.orderDate.isBefore(recentCutoff)) {
        recentSum += order.totalAmount;
        recentCount++;
      } else if (!order.orderDate.isBefore(priorCutoff)) {
        priorSum += order.totalAmount;
        priorCount++;
      }
    }

    if (priorCount == 0 || recentCount == 0) return null;
    return _percentChange(recentSum / recentCount, priorSum / priorCount);
  }

  int? get customersDeltaPercent {
    final now = DateTime.now();
    final recentCutoff = now.subtract(const Duration(days: 30));
    final priorCutoff = now.subtract(const Duration(days: 60));

    double recent = 0;
    double prior = 0;
    for (final customer in customerController.allItems) {
      final createdAt = customer.createdAt;
      if (createdAt == null) continue;
      if (!createdAt.isBefore(recentCutoff)) {
        recent += 1;
      } else if (!createdAt.isBefore(priorCutoff)) {
        prior += 1;
      }
    }
    return _percentChange(recent, prior);
  }

  void _calculateOrderStatusData() {
    orderStatusData.clear();
    totalAmounts.value = {for (var status in OrderStatus.values) status: 0.0};

    if (orderController.allItems.isEmpty) {
      for (var status in OrderStatus.values) {
        orderStatusData[status] = 0;
        totalAmounts[status] = 0.0;
      }
    } else {
      for (var order in orderController.allItems) {
        final status = order.status;
        orderStatusData[status] = (orderStatusData[status] ?? 0) + 1;
        totalAmounts[status] = (totalAmounts[status] ?? 0) + order.totalAmount;
      }
    }
  }

  String getOrderStatusName(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  bool containsSearchQuery(OrderModel item, String query) => false;

  @override
  Future<void> deleteItem(OrderModel item) async {}
}
