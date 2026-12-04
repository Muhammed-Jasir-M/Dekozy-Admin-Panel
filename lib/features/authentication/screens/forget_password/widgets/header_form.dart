import 'package:aura_kart_admin_panel/features/authentication/screens/widgets/auth_form_widgets.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/text_strings.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../utils/validators/validation.dart';
import '../../../controllers/forget_password_controller.dart';

class HeaderAndForm extends StatelessWidget {
  const HeaderAndForm({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ForgetPasswordController>()
        ? ForgetPasswordController.instance
        : Get.put(ForgetPasswordController());
    final isDark = AHelperFunctions.isDarkMode(context);
    final dividerColor =
        isDark ? AAuthPalette.darkBorder : AAuthPalette.lightBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AAuthSectionHeader(
          title: ATexts.forgetPasswordTitle,
          subtitle: ATexts.forgetPasswordSubTitle,
          showBackToLogin: true,
          onBackPressed: () {
            if (Get.previousRoute.isNotEmpty) {
              Get.back();
            } else {
              Get.offAllNamed(ARoutes.login);
            }
          },
        ),
        const SizedBox(height: 28),
        Form(
          key: controller.forgetPasswordFormKey,
          child: AAuthLabeledField(
            label: ATexts.email,
            controller: controller.email,
            hintText: 'Enter your email',
            prefixIcon: Iconsax.sms,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onFieldSubmitted: (_) => controller.sendPasswordResetEmail(),
            validator: AValidator.validateEmail,
          ),
        ),
        const SizedBox(height: 24),
        AAuthPrimaryButton(
          label: 'Send reset link',
          onPressed: controller.sendPasswordResetEmail,
        ),
        const SizedBox(height: 24),
        Divider(height: 1, color: dividerColor),
        const SizedBox(height: 20),
        Center(
          child: AAuthFooterPrompt(
            prompt: 'Remembered your password?',
            actionText: ATexts.signIn,
            onPressed: () => Get.offAllNamed(ARoutes.login),
          ),
        ),
      ],
    );
  }
}
