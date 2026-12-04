import 'package:aura_kart_admin_panel/common/widgets/chips/status_badge.dart';
import 'package:aura_kart_admin_panel/common/widgets/icons/table_action_icon_buttons.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/order/order_controller.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderRows extends DataTableSource {
  final controller = OrderController.instance;

  @override
  DataRow? getRow(int index) {
    if (index < 0 || index >= controller.filteredItems.length) return null;
    final order = controller.filteredItems[index];
    final itemCount = order.items.length;

    final displayId = order.id.replaceAll(RegExp(r'[\[\]]'), '');

    return DataRow2(
      onTap: () => Get.toNamed(
        ARoutes.orderDetails,
        arguments: order,
        parameters: {'orderId': order.docId},
      ),
      selected: index < controller.selectedRows.length
          ? controller.selectedRows[index]
          : false,
      onSelectChanged: (value) {
        if (index < controller.selectedRows.length) {
          controller.selectedRows[index] = value ?? false;
        }
      },
      cells: [
        DataCell(
          Text(
            displayId,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AColors.primary,
            ),
          ),
        ),
        DataCell(Text(order.formattedOrderDate)),
        DataCell(Text('$itemCount ${itemCount == 1 ? 'item' : 'items'}')),
        DataCell(AOrderStatusBadge(status: order.status)),
        DataCell(
          Text(
            AFormatter.formatCurrency(order.totalAmount),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontFamilyFallback: [
                'Roboto',
                'Noto Sans',
                'Arial',
                'sans-serif',
              ],
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        DataCell(
          ATableActionButtons(
            view: true,
            edit: false,
            onViewPressed: () => Get.toNamed(
              ARoutes.orderDetails,
              arguments: order,
              parameters: {'orderId': order.docId},
            ),
            onDeletePressed: () => controller.confirmAndDeleteItem(order),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => controller.filteredItems.length;

  @override
  int get selectedRowCount =>
      controller.selectedRows.where((selected) => selected).length;
}
