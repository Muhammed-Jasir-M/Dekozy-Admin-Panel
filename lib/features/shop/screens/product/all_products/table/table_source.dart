import 'package:aura_kart_admin_panel/common/widgets/icons/table_action_icon_buttons.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/rounded_image.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/product_controller.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/image_strings.dart';
import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductsRows extends DataTableSource {
  final controller = ProductController.instance;

  @override
  DataRow? getRow(int index) {
    if (index < 0 || index >= controller.filteredItems.length) return null;

    final product = controller.filteredItems[index];
    final hasSelectedRow = index < controller.selectedRows.length;
    final hasThumbnail = product.thumbnail.isNotEmpty;
    final brandImage = product.brand?.image ?? '';
    final hasBrandImage = brandImage.isNotEmpty;

    final stockCount = controller.getProductStockCount(product);
    final isVariable = controller.isVariableProduct(product);
    final variantCount = controller.getProductVariantCount(product);
    final hasAr = product.armodel.trim().isNotEmpty;
    final hasSaleDiscount = controller.hasDiscount(product);
    final isFeatured = product.isFeatured ?? false;

    final metaParts = <String>[
      if ((product.sku ?? '').trim().isNotEmpty) product.sku!.trim(),
      isVariable
          ? '$variantCount ${variantCount == 1 ? 'variant' : 'variants'}'
          : 'Single',
    ];

    return DataRow2(
      selected: hasSelectedRow ? controller.selectedRows[index] : false,
      onTap: () => Get.toNamed(ARoutes.editProduct, arguments: product),
      onSelectChanged: (value) {
        if (hasSelectedRow) {
          controller.selectedRows[index] = value ?? false;
        }
      },
      cells: [
        DataCell(
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AColors.primaryBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AColors.borderPrimary),
                ),
                child: ARoundedImage(
                  width: 46,
                  height: 46,
                  padding: 4,
                  image: hasThumbnail ? product.thumbnail : AImages.defaultImage,
                  imageType: hasThumbnail ? ImageType.network : ImageType.asset,
                  borderRadius: 7,
                  backgroundColor: AColors.primaryBackground,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: AColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            metaParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11.5,
                              color: AColors.darkGrey,
                            ),
                          ),
                        ),
                        if (hasAr) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AColors.softGrey,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AColors.borderPrimary),
                            ),
                            child: const Text(
                              'AR 3D',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        DataCell(_ProductStockPill(stockCount: stockCount)),
        DataCell(
          Text(
            controller.getProductSoldQuantity(product),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        DataCell(
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AColors.borderPrimary),
                ),
                child: ARoundedImage(
                  width: 26,
                  height: 26,
                  padding: 3,
                  image: hasBrandImage ? brandImage : AImages.defaultImage,
                  imageType: hasBrandImage ? ImageType.network : ImageType.asset,
                  borderRadius: 5,
                  backgroundColor: AColors.lightGrey,
                ),
              ),
              const SizedBox(width: ASizes.sm),
              Expanded(
                child: Text(
                  product.brand?.name ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.getFormattedProductPrice(product),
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
                  fontWeight: FontWeight.w500,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              if (hasSaleDiscount)
                Text(
                  AFormatter.formatCurrency(product.price),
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
                    fontSize: 11,
                    color: AColors.darkGrey,
                    decoration: TextDecoration.lineThrough,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isFeatured ? AColors.primarySoft : AColors.softGrey,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isFeatured ? AColors.accent : AColors.borderPrimary,
              ),
            ),
            child: Text(
              isFeatured ? 'Featured' : 'Standard',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isFeatured ? AColors.primary : AColors.textSecondary,
              ),
            ),
          ),
        ),
        DataCell(
          ATableActionButtons(
            onEditPressed: () =>
                Get.toNamed(ARoutes.editProduct, arguments: product),
            onDeletePressed: () => controller.confirmAndDeleteItem(product),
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

class _ProductStockPill extends StatelessWidget {
  const _ProductStockPill({required this.stockCount});

  final int stockCount;

  @override
  Widget build(BuildContext context) {
    final Color tone;
    final String label;

    if (stockCount <= 0) {
      tone = AColors.error;
      label = 'Out of stock';
    } else if (stockCount <= 10) {
      tone = AColors.warning;
      label = '$stockCount low';
    } else {
      tone = AColors.success;
      label = '$stockCount in stock';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: tone.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: tone,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
