import 'package:aura_kart_admin_panel/common/widgets/breadcrumbs/breadcrumb_with_heading.dart';
import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/icons/table_action_icon_buttons.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/rounded_image.dart';
import 'package:aura_kart_admin_panel/common/widgets/loaders/loader_animation.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/product_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/product_model.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/product/all_products/table/products_table.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/image_strings.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ProductsCatalogView extends StatelessWidget {
  const ProductsCatalogView({
    super.key,
    this.padding = const EdgeInsets.all(24),
  });

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());

    return Scaffold(
      body: SingleChildScrollView(
        padding: padding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final isCompact = maxWidth < 600;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with primary CTA
                if (isCompact) ...[
                  const ABreadcrumbsWithHeading(
                    heading: 'Products',
                    breadcrumbItems: ['Products'],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Get.toNamed(ARoutes.createProduct),
                      icon: const Icon(Iconsax.add, size: 18),
                      label: const Text('Add product'),
                    ),
                  ),
                ] else
                  ABreadcrumbsWithHeading(
                    heading: 'Products',
                    breadcrumbItems: const ['Products'],
                    rightSideWidget: ElevatedButton.icon(
                      onPressed: () => Get.toNamed(ARoutes.createProduct),
                      icon: const Icon(Iconsax.add, size: 18),
                      label: const Text('Add product'),
                    ),
                  ),

                const SizedBox(height: 20),

                // Catalog overview metrics
                Obx(
                  () => _CatalogMetricsStrip(
                    maxWidth: maxWidth,
                    totalProducts: controller.totalProductsCount,
                    distinctBrands: controller.distinctBrandsCount,
                    totalUnits: controller.totalUnitsInStock,
                    featuredCount: controller.featuredCount,
                    restockNeeded:
                        controller.lowStockCount + controller.outOfStockCount,
                  ),
                ),

                const SizedBox(height: 20),

                // Main unified workspace card
                Obx(() {
                  if (controller.isLoading.value &&
                      controller.allItems.isEmpty) {
                    return const ARoundedContainer(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: ALoaderAnimation()),
                    );
                  }

                  final isGrid = controller.isGridView.value;
                  final selectedCount = controller.selectedCount;
                  final filtered = controller.filteredItems;

                  return ARoundedContainer(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filter tabs + Search + View switcher toolbar
                        _CatalogToolbar(
                          controller: controller,
                          maxWidth: maxWidth,
                        ),

                        // Bulk selection action bar
                        if (!isGrid && selectedCount > 0)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: const BoxDecoration(
                              color: AColors.primarySoft,
                              border: Border(
                                bottom: BorderSide(color: AColors.accent),
                              ),
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                Text(
                                  '$selectedCount ${selectedCount == 1 ? 'product' : 'products'} selected',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AColors.primary,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextButton(
                                      onPressed: controller.clearSelection,
                                      child: const Text('Clear'),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(
                                      onPressed:
                                          controller.confirmAndDeleteSelected,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AColors.error,
                                        minimumSize: const Size(0, 36),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Iconsax.trash,
                                        size: 15,
                                      ),
                                      label: const Text('Delete selected'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                        // Empty state vs Table vs Grid
                        if (filtered.isEmpty)
                          _CatalogEmptyState(
                            hasActiveFilter:
                                controller.selectedFilter.value != 'all' ||
                                    controller.searchTextController.text
                                        .trim()
                                        .isNotEmpty,
                            onReset: controller.clearAllFilters,
                            onCreate: () => Get.toNamed(ARoutes.createProduct),
                          )
                        else if (isGrid)
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: _ProductsGrid(
                              products: filtered.toList(),
                              maxWidth: maxWidth,
                              controller: controller,
                            ),
                          )
                        else
                          const ProductsTable(),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CatalogMetricsStrip extends StatelessWidget {
  const _CatalogMetricsStrip({
    required this.maxWidth,
    required this.totalProducts,
    required this.distinctBrands,
    required this.totalUnits,
    required this.featuredCount,
    required this.restockNeeded,
  });

  final double maxWidth;
  final int totalProducts;
  final int distinctBrands;
  final int totalUnits;
  final int featuredCount;
  final int restockNeeded;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _MetricTile(
        label: 'Catalog items',
        value: '$totalProducts',
        meta:
            'Across $distinctBrands ${distinctBrands == 1 ? 'brand' : 'brands'}',
        icon: Iconsax.shopping_bag,
      ),
      _MetricTile(
        label: 'Units in stock',
        value: '$totalUnits',
        meta: 'Total available inventory',
        icon: Iconsax.box,
      ),
      _MetricTile(
        label: 'Featured',
        value: '$featuredCount',
        meta: 'Highlighted in store',
        icon: Iconsax.star_1,
      ),
      _MetricTile(
        label: 'Needs restock',
        value: '$restockNeeded',
        meta: restockNeeded == 0
            ? 'All stock healthy'
            : '10 units or fewer',
        icon: Iconsax.warning_2,
        accentDot: restockNeeded > 0 ? AColors.warning : null,
      ),
    ];

    if (maxWidth >= 900) {
      return Row(
        children: [
          for (int i = 0; i < tiles.length; i++) ...[
            Expanded(child: tiles[i]),
            if (i < tiles.length - 1) const SizedBox(width: 16),
          ],
        ],
      );
    }

    if (maxWidth >= 520) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: tiles[0]),
              const SizedBox(width: 12),
              Expanded(child: tiles[1]),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: tiles[2]),
              const SizedBox(width: 12),
              Expanded(child: tiles[3]),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        for (int i = 0; i < tiles.length; i++) ...[
          tiles[i],
          if (i < tiles.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.meta,
    required this.icon,
    this.accentDot,
  });

  final String label;
  final String value;
  final String meta;
  final IconData icon;
  final Color? accentDot;

  @override
  Widget build(BuildContext context) {
    return ARoundedContainer(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AColors.textPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (accentDot != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accentDot,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11.5,
                    color: AColors.darkGrey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AColors.softGrey,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AColors.borderPrimary),
            ),
            child: Icon(icon, size: 17, color: AColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _CatalogToolbar extends StatelessWidget {
  const _CatalogToolbar({
    required this.controller,
    required this.maxWidth,
  });

  final ProductController controller;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final activeFilter = controller.selectedFilter.value;
    final isGrid = controller.isGridView.value;

    final tabs = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _FilterChipTab(
          label: 'All',
          count: controller.totalProductsCount,
          selected: activeFilter == 'all',
          onTap: () => controller.setFilter('all'),
        ),
        _FilterChipTab(
          label: 'Featured',
          count: controller.featuredCount,
          selected: activeFilter == 'featured',
          onTap: () => controller.setFilter('featured'),
        ),
        _FilterChipTab(
          label: 'Low stock',
          count: controller.lowStockCount,
          selected: activeFilter == 'low_stock',
          onTap: () => controller.setFilter('low_stock'),
        ),
        _FilterChipTab(
          label: 'Out of stock',
          count: controller.outOfStockCount,
          selected: activeFilter == 'out_of_stock',
          onTap: () => controller.setFilter('out_of_stock'),
        ),
      ],
    );

    final searchBox = SizedBox(
      width: maxWidth >= 900 ? 250 : null,
      height: 38,
      child: TextField(
        controller: controller.searchTextController,
        onChanged: controller.searchQuery,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search product or brand...',
          prefixIcon: const Icon(Iconsax.search_normal, size: 16),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          suffixIcon: controller.searchTextController.text.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: () {
                    controller.searchTextController.clear();
                    controller.searchQuery('');
                  },
                )
              : null,
        ),
      ),
    );

    final viewSwitcher = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AColors.softGrey,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AColors.borderPrimary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ViewToggleIcon(
            tooltip: 'Table view',
            icon: Iconsax.row_vertical,
            selected: !isGrid,
            onTap: () => controller.toggleViewMode(false),
          ),
          _ViewToggleIcon(
            tooltip: 'Grid view',
            icon: Iconsax.element_3,
            selected: isGrid,
            onTap: () => controller.toggleViewMode(true),
          ),
        ],
      ),
    );

    final searchAndView = maxWidth >= 900
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              searchBox,
              const SizedBox(width: 10),
              viewSwitcher,
            ],
          )
        : Row(
            children: [
              Expanded(child: searchBox),
              const SizedBox(width: 10),
              viewSwitcher,
            ],
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AColors.borderPrimary)),
      ),
      child: maxWidth >= 900
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: tabs),
                const SizedBox(width: 16),
                searchAndView,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tabs,
                const SizedBox(height: 12),
                searchAndView,
              ],
            ),
    );
  }
}

class _FilterChipTab extends StatefulWidget {
  const _FilterChipTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_FilterChipTab> createState() => _FilterChipTabState();
}

class _FilterChipTabState extends State<_FilterChipTab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.selected
        ? AColors.primarySoft
        : _hovered
            ? AColors.softGrey
            : Colors.transparent;
    final border = widget.selected
        ? AColors.accent
        : _hovered
            ? AColors.borderSecondary
            : AColors.borderPrimary;
    final textColor =
        widget.selected ? AColors.primary : AColors.textSecondary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5,
                  fontWeight:
                      widget.selected ? FontWeight.w500 : FontWeight.w400,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${widget.count}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: widget.selected ? AColors.primary : AColors.darkGrey,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewToggleIcon extends StatelessWidget {
  const _ViewToggleIcon({
    required this.tooltip,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.all(6),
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
          child: Icon(
            icon,
            size: 16,
            color: selected ? AColors.primary : AColors.darkGrey,
          ),
        ),
      ),
    );
  }
}

class _ProductsGrid extends StatelessWidget {
  const _ProductsGrid({
    required this.products,
    required this.maxWidth,
    required this.controller,
  });

  final List<ProductModel> products;
  final double maxWidth;
  final ProductController controller;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = maxWidth >= 1200
        ? 4
        : maxWidth >= 880
            ? 3
            : maxWidth >= 560
                ? 2
                : 1;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 318,
      ),
      itemBuilder: (context, index) {
        return _ProductStudioCard(
          product: products[index],
          controller: controller,
        );
      },
    );
  }
}

class _ProductStudioCard extends StatelessWidget {
  const _ProductStudioCard({
    required this.product,
    required this.controller,
  });

  final ProductModel product;
  final ProductController controller;

  @override
  Widget build(BuildContext context) {
    final hasThumbnail = product.thumbnail.isNotEmpty;
    final brandName = product.brand?.name ?? '';
    final brandImage = product.brand?.image ?? '';
    final stockCount = controller.getProductStockCount(product);
    final hasAr = product.armodel.trim().isNotEmpty;
    final hasDiscount = controller.hasDiscount(product);
    final isFeatured = product.isFeatured ?? false;

    final Color stockColor = stockCount <= 0
        ? AColors.error
        : stockCount <= 10
            ? AColors.warning
            : AColors.success;
    final String stockLabel = stockCount <= 0
        ? 'Out'
        : stockCount <= 10
            ? '$stockCount left'
            : '$stockCount in stock';

    return ARoundedContainer(
      padding: EdgeInsets.zero,
      radius: 12,
      onTap: () => Get.toNamed(ARoutes.editProduct, arguments: product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Studio visual preview
          Container(
            height: 158,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AColors.primaryBackground,
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
              border: Border(bottom: BorderSide(color: AColors.borderPrimary)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: ARoundedImage(
                      width: 132,
                      height: 132,
                      padding: 0,
                      image:
                          hasThumbnail ? product.thumbnail : AImages.defaultImage,
                      imageType:
                          hasThumbnail ? ImageType.network : ImageType.asset,
                      borderRadius: 8,
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Row(
                    children: [
                      if (isFeatured)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AColors.white,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: AColors.accent),
                          ),
                          child: const Text(
                            'Featured',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: AColors.primary,
                            ),
                          ),
                        ),
                      if (isFeatured && hasAr) const SizedBox(width: 4),
                      if (hasAr)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AColors.white,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: AColors.borderPrimary),
                          ),
                          child: const Text(
                            'AR 3D',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: AColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AColors.white,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: stockColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: stockColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          stockLabel,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: stockColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Product details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (brandImage.isNotEmpty) ...[
                        ARoundedImage(
                          width: 18,
                          height: 18,
                          padding: 1,
                          image: brandImage,
                          imageType: ImageType.network,
                          borderRadius: 4,
                          backgroundColor: AColors.lightGrey,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          brandName.isNotEmpty ? brandName : 'No brand',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11.5,
                            color: AColors.darkGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                      color: AColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  const Divider(height: 16, color: AColors.borderPrimary),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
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
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AColors.textPrimary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (hasDiscount)
                              Text(
                                AFormatter.formatCurrency(product.price),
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
                                ),
                              ),
                          ],
                        ),
                      ),
                      ATableActionButtons(
                        onEditPressed: () => Get.toNamed(
                          ARoutes.editProduct,
                          arguments: product,
                        ),
                        onDeletePressed: () =>
                            controller.confirmAndDeleteItem(product),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CatalogEmptyState extends StatelessWidget {
  const _CatalogEmptyState({
    required this.hasActiveFilter,
    required this.onReset,
    required this.onCreate,
  });

  final bool hasActiveFilter;
  final VoidCallback onReset;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AColors.softGrey,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AColors.borderPrimary),
              ),
              child: const Icon(
                Iconsax.bag_2,
                size: 22,
                color: AColors.darkGrey,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              hasActiveFilter
                  ? 'No products match this view'
                  : 'No products in catalog yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              hasActiveFilter
                  ? 'Try clearing your search or switching stock filters.'
                  : 'Create your first catalog product to start managing inventory.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (hasActiveFilter)
              OutlinedButton(
                onPressed: onReset,
                child: const Text('Reset filters'),
              )
            else
              ElevatedButton.icon(
                onPressed: onCreate,
                icon: const Icon(Iconsax.add, size: 18),
                label: const Text('Add product'),
              ),
          ],
        ),
      ),
    );
  }
}
