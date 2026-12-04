import 'package:aura_kart_admin_panel/common/widgets/data_table/paginated_data_table.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/product_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/product/all_products/table/table_source.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductsTable extends StatelessWidget {
  const ProductsTable({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductController());

    return Obx(() {
      Text(controller.filteredItems.length.toString());
      Text(controller.selectedRows.length.toString());

      return APaginatedDataTable(
        minWidth: 980,
        dataRowHeight: 68,
        sortAscending: controller.sortAscending.value,
        sortColumnIndex: controller.sortColumnIndex.value,
        columns: [
          DataColumn2(
            label: const Text('Product'),
            size: ColumnSize.L,
            onSort: (columnIndex, ascending) =>
                controller.sortByName(columnIndex, ascending),
          ),
          DataColumn2(
            label: const Text('Stock'),
            fixedWidth: 136,
            onSort: (columnIndex, ascending) =>
                controller.sortByStock(columnIndex, ascending),
          ),
          DataColumn2(
            label: const Text('Sold'),
            fixedWidth: 84,
            onSort: (columnIndex, ascending) =>
                controller.sortBySoldItems(columnIndex, ascending),
          ),
          const DataColumn2(label: Text('Brand'), fixedWidth: 164),
          DataColumn2(
            label: const Text('Price'),
            fixedWidth: 146,
            onSort: (columnIndex, ascending) =>
                controller.sortByPrice(columnIndex, ascending),
          ),
          const DataColumn2(label: Text('Status'), fixedWidth: 112),
          const DataColumn2(label: Text('Action'), fixedWidth: 100),
        ],
        source: ProductsRows(),
      );
    });
  }
}
