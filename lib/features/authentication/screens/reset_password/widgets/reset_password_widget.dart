import 'package:aura_kart_admin_panel/features/authentication/controllers/forget_password_controller.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/widgets/auth_form_widgets.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/text_strings.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ResetPasswordWidget extends StatelessWidget {
  const ResetPasswordWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final email = (Get.parameters['email'] ?? '').trim();
    final isDark = AHelperFunctions.isDarkMode(context);
    final canvas =
        isDark ? AAuthPalette.darkFieldFill : AAuthPalette.lightCanvas;
    final border =
        isDark ? AAuthPalette.darkBorder : AAuthPalette.lightBorder;
    final textPrimary =
        isDark ? AAuthPalette.darkTextPrimary : AAuthPalette.lightTextPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AAuthSectionHeader(
          title: ATexts.changeYourPasswordTitle,
          subtitle: ATexts.changeYourPasswordSubTitle,
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: canvas,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? AAuthPalette.darkSurface
                      : AAuthPalette.lightSurface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: border),
                ),
                child: Icon(
                  Iconsax.sms_tracking,
                  size: 18,
                  color: textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reset link recipient',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: isDark
                            ? AAuthPalette.darkTextMuted
                            : AAuthPalette.lightTextMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email.isNotEmpty
                          ? email
                          : 'Your registered administrator email',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AAuthPrimaryButton(
          label: 'Back to sign in',
          onPressed: () => Get.offAllNamed(ARoutes.login),
        ),
        const SizedBox(height: 24),
        Divider(height: 1, color: border),
        const SizedBox(height: 20),
        Center(
          child: email.isNotEmpty
              ? AAuthFooterPrompt(
                  prompt: "Didn't receive the email?",
                  actionText: ATexts.resendEmail,
                  onPressed: () {
                    final forgetController =
                        Get.isRegistered<ForgetPasswordController>()
                            ? ForgetPasswordController.instance
                            : Get.put(ForgetPasswordController());
                    forgetController.resendPasswordResetEmail(email);
                  },
                )
              : AAuthFooterPrompt(
                  prompt: 'Need to send another link?',
                  actionText: 'Re-enter email',
                  onPressed: () => Get.offAllNamed(ARoutes.forgetPassword),
                ),
        ),
      ],
    );
  }
}
