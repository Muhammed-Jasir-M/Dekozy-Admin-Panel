import 'package:aura_kart_admin_panel/common/widgets/data_table/paginated_data_table.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/order/order_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/order/all_orders/table/table_source.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderTable extends StatelessWidget {
  const OrderTable({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = OrderController.instance;

    return Obx(
      () {
        Text(controller.filteredItems.length.toString());
        Text(controller.selectedRows.length.toString());

        return APaginatedDataTable(
          minWidth: 740,
          sortAscending: controller.sortAscending.value,
          sortColumnIndex: controller.sortColumnIndex.value,
          columns: [
            const DataColumn2(label: Text('Order ID'), size: ColumnSize.M),
            DataColumn2(
              label: const Text('Date'),
              fixedWidth: 150,
              onSort: (columnIndex, ascending) =>
                  controller.sortByDate(columnIndex, ascending),
            ),
            const DataColumn2(label: Text('Items'), fixedWidth: 108),
            const DataColumn2(label: Text('Status'), fixedWidth: 156),
            DataColumn2(
              label: const Text('Amount'),
              fixedWidth: 150,
              onSort: (columnIndex, ascending) =>
                  controller.sortByAmount(columnIndex, ascending),
            ),
            const DataColumn2(label: Text('Action'), fixedWidth: 108),
          ],
          source: OrderRows(),
        );
      },
    );
  }
}
