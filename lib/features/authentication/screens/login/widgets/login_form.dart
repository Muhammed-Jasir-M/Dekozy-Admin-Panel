import 'package:aura_kart_admin_panel/features/authentication/controllers/login_controller.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/widgets/auth_form_widgets.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/colors.dart';
import 'package:aura_kart_admin_panel/utils/constants/text_strings.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:aura_kart_admin_panel/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ALoginForm extends StatelessWidget {
  const ALoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<LoginController>()
        ? LoginController.instance
        : Get.put(LoginController());
    final isDark = AHelperFunctions.isDarkMode(context);
    final dividerColor =
        isDark ? AAuthPalette.darkBorder : AAuthPalette.lightBorder;
    final secondaryText = isDark
        ? AAuthPalette.darkTextSecondary
        : AAuthPalette.lightTextSecondary;
    final mutedText =
        isDark ? AAuthPalette.darkTextMuted : AAuthPalette.lightTextMuted;

    return Form(
      key: controller.loginFormKey,
      child: AutofillGroup(
        child: Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AAuthLabeledField(
                label: ATexts.email,
                controller: controller.email,
                hintText: 'Enter your email',
                prefixIcon: Iconsax.sms,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: AValidator.validateEmail,
              ),
              const SizedBox(height: 16),
              Obx(
                () => AAuthLabeledField(
                  label: ATexts.password,
                  controller: controller.password,
                  hintText: 'Enter your password',
                  prefixIcon: Iconsax.lock_1,
                  obscureText: controller.hidePassword.value,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => controller.emailAndPasswordSignIn(),
                  validator: (value) =>
                      AValidator.validateEmptyText('Password', value),
                  suffixIcon: IconButton(
                    tooltip: controller.hidePassword.value
                        ? 'Show password'
                        : 'Hide password',
                    onPressed: () => controller.hidePassword.value =
                        !controller.hidePassword.value,
                    icon: Icon(
                      controller.hidePassword.value
                          ? Iconsax.eye_slash
                          : Iconsax.eye,
                      size: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => controller.rememberMe.value =
                          !controller.rememberMe.value,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Obx(
                                () => Checkbox(
                                  value: controller.rememberMe.value,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  onChanged: (value) =>
                                      controller.rememberMe.value =
                                          value ?? false,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              ATexts.rememberMe,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13.5,
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Get.toNamed(ARoutes.forgetPassword),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AColors.primary,
                      ),
                      child: const Text(
                        ATexts.forgetPassword,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AAuthPrimaryButton(
                label: ATexts.signIn,
                onPressed: controller.emailAndPasswordSignIn,
              ),
              const SizedBox(height: 24),
              Divider(height: 1, color: dividerColor),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Restricted to authorized Dekozy administrators',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    color: mutedText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
