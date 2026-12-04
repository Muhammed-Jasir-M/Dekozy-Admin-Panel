import 'package:aura_kart_admin_panel/common/widgets/icons/table_action_icon_buttons.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/rounded_image.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/category/category_controller.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/image_strings.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class CategoryRows extends DataTableSource {
  final controller = CategoryController.instance;

  @override
  DataRow? getRow(int index) {
    final category = controller.filteredItems[index];
    final parentCategory = controller.allItems
        .firstWhereOrNull((item) => item.id == category.parentId);

    return DataRow2(
      selected: index < controller.selectedRows.length
          ? controller.selectedRows[index]
          : false,
      onSelectChanged: (value) {
        if (index < controller.selectedRows.length) {
          controller.selectedRows[index] = value ?? false;
        }
      },
      onTap: () => Get.toNamed(ARoutes.editCategory, arguments: category),
      cells: [
        DataCell(
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AColors.borderPrimary),
                ),
                child: ARoundedImage(
                  width: 42,
                  height: 42,
                  padding: 4,
                  image: category.image.isNotEmpty
                      ? category.image
                      : AImages.defaultImage,
                  imageType: category.image.isNotEmpty
                      ? ImageType.network
                      : ImageType.asset,
                  borderRadius: 7,
                  backgroundColor: AColors.lightGrey,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category.name,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        DataCell(Text(parentCategory != null ? parentCategory.name : '—')),
        DataCell(
          category.isFeatured
              ? const Icon(Iconsax.heart, size: 18, color: AColors.primary)
              : const Icon(Iconsax.heart, size: 18, color: AColors.darkGrey),
        ),
        DataCell(
            Text(category.createdAt == null ? '' : category.formattedDate)),
        DataCell(
          ATableActionButtons(
            onEditPressed: () =>
                Get.toNamed(ARoutes.editCategory, arguments: category),
            onDeletePressed: () => controller.confirmAndDeleteItem(category),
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
