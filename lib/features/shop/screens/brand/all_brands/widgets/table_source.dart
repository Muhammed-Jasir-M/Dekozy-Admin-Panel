import 'package:aura_kart_admin_panel/common/widgets/icons/table_action_icon_buttons.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/rounded_image.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/brand/brand_controller.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../../../utils/constants/colors.dart';
import '../../../../../../utils/constants/image_strings.dart';
import '../../../../../../utils/constants/sizes.dart';

class BrandRows extends DataTableSource {
  final controller = BrandController.instance;

  @override
  DataRow? getRow(int index) {
    final brand = controller.filteredItems[index];

    return DataRow2(
      selected: index < controller.selectedRows.length
          ? controller.selectedRows[index]
          : false,
      onSelectChanged: (value) {
        if (index < controller.selectedRows.length) {
          controller.selectedRows[index] = value ?? false;
        }
      },
      onTap: () => Get.toNamed(ARoutes.editBrand, arguments: brand),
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
                  image:
                      brand.image.isNotEmpty ? brand.image : AImages.defaultImage,
                  imageType: brand.image.isNotEmpty
                      ? ImageType.network
                      : ImageType.asset,
                  borderRadius: 7,
                  backgroundColor: AColors.lightGrey,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  brand.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ASizes.sm),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                direction: ADeviceUtils.isMobileScreen(Get.context!)
                    ? Axis.vertical
                    : Axis.horizontal,
                children: brand.brandCategories != null
                    ? brand.brandCategories!
                        .map(
                          (e) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AColors.softGrey,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AColors.borderPrimary),
                            ),
                            child: Text(
                              e.name,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: AColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                        .toList()
                    : [const SizedBox()],
              ),
            ),
          ),
        ),
        DataCell(
          brand.isFeatured
              ? const Icon(Iconsax.heart, size: 18, color: AColors.primary)
              : const Icon(Iconsax.heart, size: 18, color: AColors.darkGrey),
        ),
        DataCell(Text(brand.createdAt != null ? brand.formattedDate : '—')),
        DataCell(
          ATableActionButtons(
            onEditPressed: () =>
                Get.toNamed(ARoutes.editBrand, arguments: brand),
            onDeletePressed: () => controller.confirmAndDeleteItem(brand),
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
