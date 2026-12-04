import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/product/create_product_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';

class ProductVisibilityWidget extends StatelessWidget {
  const ProductVisibilityWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CreateProductController.instance;

    return ARoundedContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Visibility Header
          Text('Visibility', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: ASizes.spaceBtwItems),

          // Radio buttons for Product Visibility
          Obx(
            () => Column(
              children: [
                _buildVisibilityRadioButton(
                    ProductVisibility.published, 'Published', controller),
                _buildVisibilityRadioButton(
                    ProductVisibility.hidden, 'Hidden', controller),
              ],
            ),
          )
        ],
      ),
    );
  }

  // Helper method to build a radio option compatible with all Flutter versions
  Widget _buildVisibilityRadioButton(ProductVisibility value, String label,
      CreateProductController controller) {
    final isSelected = controller.productVisibility.value == value;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => controller.productVisibility.value = value,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              size: 20,
              color: isSelected
                  ? Theme.of(Get.context!).primaryColor
                  : Colors.grey,
            ),
            const SizedBox(width: 12),
            Text(label),
          ],
        ),
      ),
    );
  }
}
