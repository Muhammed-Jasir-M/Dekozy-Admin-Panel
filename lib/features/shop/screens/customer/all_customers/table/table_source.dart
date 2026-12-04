import 'package:aura_kart_admin_panel/common/widgets/icons/table_action_icon_buttons.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/user_avatar.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/customer/customer_controller.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerRows extends DataTableSource {
  final controller = CustomerController.instance;

  @override
  DataRow? getRow(int index) {
    final customer = controller.filteredItems[index];

    return DataRow2(
      onTap: () => Get.toNamed(
        ARoutes.customerDetails,
        arguments: customer,
        parameters: {'customerId': customer.id ?? ''},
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
          Row(
            children: [
              AUserAvatar(
                size: 38,
                imageUrl: customer.profilePicture,
                name: customer.fullName.trim().isNotEmpty
                    ? customer.fullName
                    : customer.email,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  customer.fullName,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        DataCell(Text(customer.email)),
        DataCell(Text(customer.phoneNumber)),
        DataCell(
            Text(customer.createdAt == null ? '' : customer.formattedDate)),
        DataCell(
          ATableActionButtons(
            view: true,
            edit: false,
            onViewPressed: () => Get.toNamed(
              ARoutes.customerDetails,
              arguments: customer,
              parameters: {'customerId': customer.id ?? ''},
            ),
            onDeletePressed: () => controller.confirmAndDeleteItem(customer),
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
