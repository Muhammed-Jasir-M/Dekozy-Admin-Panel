import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/widgets/auth_form_widgets.dart';
import 'package:aura_kart_admin_panel/features/personalisation/controllers/settings_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:aura_kart_admin_panel/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class SettingsForm extends StatelessWidget {
  const SettingsForm({super.key});

  String? _validateNumber(String fieldName, String? value) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0) {
      return 'Enter a valid non-negative number for $fieldName.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SettingsController>()
        ? SettingsController.instance
        : Get.put(SettingsController());
    final isMobile = ADeviceUtils.isMobileScreen(context);
    final decimalFormatters = <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
    ];

    return ARoundedContainer(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: controller.formkey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Store settings',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Configure storefront name, tax rate, and delivery shipping rules.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            AAuthLabeledField(
              label: 'Store name',
              controller: controller.appNameController,
              hintText: 'Dekozy',
              prefixIcon: Iconsax.shop,
              validator: (value) =>
                  AValidator.validateEmptyText('Store name', value),
            ),
            const SizedBox(height: 16),
            if (!isMobile)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AAuthLabeledField(
                      label: 'Tax rate (%)',
                      controller: controller.taxController,
                      hintText: '0.0',
                      prefixIcon: Iconsax.percentage_circle,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: decimalFormatters,
                      validator: (value) => _validateNumber('Tax rate', value),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AAuthLabeledField(
                      label: 'Shipping cost (₹)',
                      controller: controller.shippingController,
                      hintText: '0.0',
                      prefixIcon: Iconsax.truck,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: decimalFormatters,
                      validator: (value) =>
                          _validateNumber('Shipping cost', value),
                    ),
                  ),
                ],
              )
            else ...[
              AAuthLabeledField(
                label: 'Tax rate (%)',
                controller: controller.taxController,
                hintText: '0.0',
                prefixIcon: Iconsax.percentage_circle,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: decimalFormatters,
                validator: (value) => _validateNumber('Tax rate', value),
              ),
              const SizedBox(height: 16),
              AAuthLabeledField(
                label: 'Shipping cost (₹)',
                controller: controller.shippingController,
                hintText: '0.0',
                prefixIcon: Iconsax.truck,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: decimalFormatters,
                validator: (value) => _validateNumber('Shipping cost', value),
              ),
            ],
            const SizedBox(height: 16),
            AAuthLabeledField(
              label: 'Free shipping threshold (₹)',
              controller: controller.freeShippingThresholdController,
              hintText: '0.0',
              prefixIcon: Iconsax.wallet_2,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: decimalFormatters,
              validator: (value) =>
                  _validateNumber('Free shipping threshold', value),
            ),
            const SizedBox(height: 24),
            const Divider(height: 1, color: AColors.borderPrimary),
            const SizedBox(height: 16),
            Align(
              alignment: isMobile ? Alignment.center : Alignment.centerRight,
              child: SizedBox(
                width: isMobile ? double.infinity : 185,
                height: 44,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: controller.loading.value
                        ? null
                        : () => controller.updateSettingInformation(),
                    child: controller.loading.value
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Update settings'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
