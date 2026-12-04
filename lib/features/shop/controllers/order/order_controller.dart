import 'package:aura_kart_admin_panel/data/abstract/base_data_table_controller.dart';
import 'package:aura_kart_admin_panel/data/repositories/order/order_repository.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/dashboard/dashboard_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:get/get.dart';

class OrderController extends ABaseController<OrderModel> {
  static OrderController get instance => Get.find();

  RxBool statusLoader = false.obs;
  var orderStatus = OrderStatus.delivered.obs;
  final _orderRepository = Get.put(OrderRepository());

  @override
  Future<List<OrderModel>> fetchItems() async {
    sortAscending.value = false;
    return await _orderRepository.getAllOrders();
  }

  @override
  bool containsSearchQuery(OrderModel item, String query) {
    final lower = query.toLowerCase();
    return item.id.toLowerCase().contains(lower) ||
        item.status.name.toLowerCase().contains(lower) ||
        item.paymentMethod.toLowerCase().contains(lower);
  }

  @override
  Future<void> deleteItem(OrderModel item) async {
    await _orderRepository.deleteOrder(item.docId);
  }

  void sortByAmount(int sortColumnIndex, bool ascending) {
    sortByProperty(
        sortColumnIndex, ascending, (OrderModel o) => o.totalAmount);
  }

  void sortByDate(int sortColumnIndex, bool ascending) {
    sortByProperty(sortColumnIndex, ascending, (OrderModel o) => o.orderDate);
  }

  void sortById(int sortColumnIndex, bool ascending) {
    sortByProperty(sortColumnIndex, ascending,
        (OrderModel o) => o.id.toLowerCase());
  }

  // Update Order Status
  Future<void> updateOrderStatus(
    OrderModel order,
    OrderStatus newStatus,
  ) async {
    final previousStatus = order.status;
    try {
      statusLoader.value = true;
      await _orderRepository.updateOrderSpecificValue(
        order.docId,
        {
          'status': newStatus.toString(),
        },
      );
      order.status = newStatus;
      updateItemfromLists(order);
      allItems.refresh();
      filteredItems.refresh();
      orderStatus.value = newStatus;
      if (Get.isRegistered<DashboardController>()) {
        DashboardController.instance.recalculateMetrics();
      }
      ALoaders.successSnackBar(
          title: 'Updated', message: 'Order status updated');
    } catch (e) {
      order.status = previousStatus;
      orderStatus.value = previousStatus;
      ALoaders.warningSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      statusLoader.value = false;
    }
  }
}
