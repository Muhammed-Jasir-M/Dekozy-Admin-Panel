import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/widgets/auth_form_widgets.dart';
import 'package:aura_kart_admin_panel/features/personalisation/controllers/user_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:aura_kart_admin_panel/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ProfileForm extends StatelessWidget {
  const ProfileForm({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<UserController>()
        ? UserController.instance
        : Get.put(UserController());

    final isMobile = ADeviceUtils.isMobileScreen(context);

    return ARoundedContainer(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile details',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Update your display name and contact phone number.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            if (!isMobile) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AAuthLabeledField(
                      label: 'First name',
                      controller: controller.firstNameController,
                      hintText: 'Dekozy',
                      prefixIcon: Iconsax.user,
                      validator: (value) =>
                          AValidator.validateEmptyText('First name', value),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AAuthLabeledField(
                      label: 'Last name',
                      controller: controller.lastNameController,
                      hintText: 'Admin',
                      prefixIcon: Iconsax.user,
                      validator: (value) =>
                          AValidator.validateEmptyText('Last name', value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Email address',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            key: ValueKey(
                              'desktop_email_${controller.user.value.email}',
                            ),
                            initialValue: controller.user.value.email,
                            enabled: false,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              color: AColors.darkGrey,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Email address',
                              prefixIcon: Icon(Iconsax.sms, size: 18),
                              fillColor: AColors.softGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AAuthLabeledField(
                      label: 'Phone number',
                      controller: controller.phoneController,
                      hintText: '10-digit phone number',
                      prefixIcon: Iconsax.call,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) =>
                          AValidator.validateEmptyText('Phone number', value),
                    ),
                  ),
                ],
              ),
            ] else ...[
              AAuthLabeledField(
                label: 'First name',
                controller: controller.firstNameController,
                hintText: 'Dekozy',
                prefixIcon: Iconsax.user,
                validator: (value) =>
                    AValidator.validateEmptyText('First name', value),
              ),
              const SizedBox(height: 16),
              AAuthLabeledField(
                label: 'Last name',
                controller: controller.lastNameController,
                hintText: 'Admin',
                prefixIcon: Iconsax.user,
                validator: (value) =>
                    AValidator.validateEmptyText('Last name', value),
              ),
              const SizedBox(height: 16),
              Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Email address',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: ValueKey(
                        'mobile_email_${controller.user.value.email}',
                      ),
                      initialValue: controller.user.value.email,
                      enabled: false,
                      decoration: const InputDecoration(
                        hintText: 'Email address',
                        prefixIcon: Icon(Iconsax.sms, size: 18),
                        fillColor: AColors.softGrey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AAuthLabeledField(
                label: 'Phone number',
                controller: controller.phoneController,
                hintText: '10-digit phone number',
                prefixIcon: Iconsax.call,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) =>
                    AValidator.validateEmptyText('Phone number', value),
              ),
            ],
            const SizedBox(height: 24),
            const Divider(height: 1, color: AColors.borderPrimary),
            const SizedBox(height: 16),
            Align(
              alignment: isMobile ? Alignment.center : Alignment.centerRight,
              child: SizedBox(
                width: isMobile ? double.infinity : 170,
                height: 44,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: controller.loading.value
                        ? null
                        : () => controller.updateUserInformation(),
                    child: controller.loading.value
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Save changes'),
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
