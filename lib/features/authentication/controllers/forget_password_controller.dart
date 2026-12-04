import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/authentication/authentication_repository.dart';
import '../../../routes/routes.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/helpers/network_manager.dart';
import '../../../utils/popups/full_screen_loader.dart';
import '../../../utils/popups/loaders.dart';

class ForgetPasswordController extends GetxController {
  static ForgetPasswordController get instance => Get.find();

  /// Variables
  final email = TextEditingController();
  GlobalKey<FormState> forgetPasswordFormKey = GlobalKey<FormState>();

  @override
  void onClose() {
    email.dispose();
    super.onClose();
  }

  /// Send Reset Password email
  Future<void> sendPasswordResetEmail() async {
    try {
      /// Start Loader
      AFullScreenLoader.openLoadingDialog(
          'Processing Your Request', AImages.docerAnimation);

      /// Check Internet Connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        AFullScreenLoader.stopLoading();
        ALoaders.warningSnackBar(
          title: 'No Internet',
          message: 'Please check your internet connection and try again.',
        );
        return;
      }

      /// Form Validation
      if (!forgetPasswordFormKey.currentState!.validate()) {
        AFullScreenLoader.stopLoading();
        return;
      }

      /// Send Reset Password Link to Email
      await AuthenticationRepository.instance
          .sendPasswordResetEmail(email.text.trim());

      /// Remove Loader
      AFullScreenLoader.stopLoading();

      /// Show Success Screen
      ALoaders.successSnackBar(
          title: 'Email Sent Successfully',
          message: 'Email has been sent to Reset your password');

      /// Redirect
      Get.toNamed(
        ARoutes.resetPassword,
        parameters: {'email': email.text.trim()},
      );
    } catch (e) {
      /// Remove loader
      AFullScreenLoader.stopLoading();
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    }
  }

  Future<void> resendPasswordResetEmail(String email) async {
    if (email.trim().isEmpty) {
      ALoaders.warningSnackBar(
        title: 'Missing Email',
        message: 'No email address was provided for password reset.',
      );
      return;
    }
    try {
      /// Start Loader
      AFullScreenLoader.openLoadingDialog(
          'Processing Your Request', AImages.docerAnimation);

      /// Check Internet Connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        AFullScreenLoader.stopLoading();
        ALoaders.warningSnackBar(
          title: 'No Internet',
          message: 'Please check your internet connection and try again.',
        );
        return;
      }

      /// Send Reset Password Link to Email
      await AuthenticationRepository.instance
          .sendPasswordResetEmail(email.trim());

      /// Remove Loader
      AFullScreenLoader.stopLoading();

      /// Show Success Screen
      ALoaders.successSnackBar(
          title: 'Email Sent Successfully',
          message: 'Email has been sent to Reset your password');
    } catch (e) {
      /// Remove Loader
      AFullScreenLoader.stopLoading();
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    }
  }
}
