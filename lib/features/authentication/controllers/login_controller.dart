import 'package:aura_kart_admin_panel/data/repositories/authentication/authentication_repository.dart';
import 'package:aura_kart_admin_panel/features/personalisation/models/user_model.dart';
import 'package:aura_kart_admin_panel/data/repositories/user/user_repository.dart';
import 'package:aura_kart_admin_panel/features/personalisation/controllers/user_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/image_strings.dart';
import 'package:aura_kart_admin_panel/utils/constants/text_strings.dart';
import 'package:aura_kart_admin_panel/utils/helpers/network_manager.dart';
import 'package:aura_kart_admin_panel/utils/popups/full_screen_loader.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../data/repositories/settings/setting_repository.dart';
import '../../personalisation/models/setting_model.dart';

class LoginController extends GetxController {
  static LoginController get instance => Get.find();

  final hidePassword = true.obs;
  final rememberMe = false.obs;
  final localStorage = GetStorage();

  final email = TextEditingController();
  final password = TextEditingController();

  final loginFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    final savedEmail = localStorage.read<String>('REMEMBER_ME_EMAIL') ?? '';
    final savedPassword =
        localStorage.read<String>('REMEMBER_ME_PASSWORD') ?? '';
    email.text = savedEmail;
    password.text = savedPassword;
    rememberMe.value = savedEmail.isNotEmpty;
    super.onInit();
  }

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    super.onClose();
  }

  /// Handles Email and Password SignIn process
  Future<void> emailAndPasswordSignIn() async {
    try {
      // Start Loading
      AFullScreenLoader.openLoadingDialog(
        'Logging you in... ',
        AImages.docerAnimation,
      );

      // Check internet Connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        AFullScreenLoader.stopLoading();
        ALoaders.warningSnackBar(
          title: 'No Internet',
          message: 'Please check your internet connection and try again.',
        );
        return;
      }

      // Form Validation
      if (!loginFormKey.currentState!.validate()) {
        AFullScreenLoader.stopLoading();
        return;
      }

      // Save or clear credentials based on Remember Me
      if (rememberMe.value) {
        localStorage.write('REMEMBER_ME_EMAIL', email.text.trim());
        localStorage.write('REMEMBER_ME_PASSWORD', password.text.trim());
      } else {
        localStorage.remove('REMEMBER_ME_EMAIL');
        localStorage.remove('REMEMBER_ME_PASSWORD');
      }

      // Login user email & password authentication
      await AuthenticationRepository.instance.loginWithEmailAndPassword(
        email.text.trim(),
        password.text.trim(),
      );

      // Fetch user using email & password Authentication
      final user = await UserController.instance.fetchUserDetails();

      // Remove Loader
      AFullScreenLoader.stopLoading();

      // if user is not admin, logout and return
      if (user.role != AppRole.admin) {
        await AuthenticationRepository.instance.logout();

        ALoaders.errorSnackBar(
          title: 'Not Authorized',
          message:
              'You are not authorized or Don\'t have access. Contact Admin',
        );
      } else {
        // Redirect
        AuthenticationRepository.instance.screenRedirect();
      }
    } catch (e) {
      AFullScreenLoader.stopLoading();
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    }
  }

  /// Handles Registration of Admin
  Future<void> registerAdmin() async {
    try {
      // Start Loading
      AFullScreenLoader.openLoadingDialog(
        'Registering Admin Account',
        AImages.docerAnimation,
      );

      // Check internet Connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        AFullScreenLoader.stopLoading();
        return;
      }

      // Register user using Email & Password Authentication
      await AuthenticationRepository.instance.registerWithEmailAndPassword(
        ATexts.adminEmail,
        ATexts.adminPassword,
      );

      // Create admin record in the Firestore
      final userRepository = Get.put(UserRepository());
      await userRepository.createUser(
        UserModel(
          id: AuthenticationRepository.instance.authUser!.uid,
          firstName: 'Dekozy',
          lastName: 'Admin',
          username: 'dekozy-admin',
          email: ATexts.adminEmail,
          phoneNumber: '1234567890',
          role: AppRole.admin,
          createdAt: DateTime.now(),
        ),
      );

      // Create settings record in firestore
      final settingsRepository = Get.put(SettingsRepository());
      await settingsRepository.registerSettings(SettingsModel(
        appLogo: '',
        appName: 'Dekozy',
        taxRate: 0,
        shippingCost: 0,
      ));

      // Remove Loader
      AFullScreenLoader.stopLoading();

      // Show success message
      ALoaders.successSnackBar(
        title: 'Registration Successful',
        message: 'Admin Account Created Successfully',
      );

      // Redirect
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      // Remove Loader
      AFullScreenLoader.stopLoading();

      // Show error message
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    }
  }
}
