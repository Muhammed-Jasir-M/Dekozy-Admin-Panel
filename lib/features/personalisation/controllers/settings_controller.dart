import 'package:aura_kart_admin_panel/data/repositories/authentication/authentication_repository.dart';
import 'package:aura_kart_admin_panel/data/repositories/settings/setting_repository.dart';
import 'package:aura_kart_admin_panel/features/media/controller/media_controller.dart';
import 'package:aura_kart_admin_panel/features/media/models/image_model.dart';
import 'package:aura_kart_admin_panel/features/personalisation/models/setting_model.dart';
import 'package:aura_kart_admin_panel/utils/helpers/network_manager.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsController extends GetxController {
  static SettingsController get instance => Get.find();

  /// Variable
  RxBool loading = false.obs;
  Rx<SettingsModel> settings = SettingsModel().obs;

  final formkey = GlobalKey<FormState>();

  final appNameController = TextEditingController();
  final taxController = TextEditingController();
  final shippingController = TextEditingController();
  final freeShippingThresholdController = TextEditingController();

  final settingsRepository = Get.put(SettingsRepository());

  @override
  void onInit() {
    if (AuthenticationRepository.instance.isAuthenticated) {
      fetchSettingDetails();
    }
    super.onInit();
  }

  @override
  void onClose() {
    appNameController.dispose();
    taxController.dispose();
    shippingController.dispose();
    freeShippingThresholdController.dispose();
    super.onClose();
  }

  // Fetch settings details from the repository
  Future<SettingsModel> fetchSettingDetails() async {
    try {
      loading.value = true;
      final fetchedSettings = await settingsRepository.getSettings();
      settings.value = fetchedSettings;

      appNameController.text = fetchedSettings.appName;
      taxController.text = fetchedSettings.taxRate.toString();
      shippingController.text = fetchedSettings.shippingCost.toString();
      freeShippingThresholdController.text =
          fetchedSettings.freeShippingThreshold == null
              ? ''
              : fetchedSettings.freeShippingThreshold.toString();

      return fetchedSettings;
    } catch (e) {
      ALoaders.errorSnackBar(
          title: 'Something went wrong.', message: e.toString());
      return SettingsModel();
    } finally {
      loading.value = false;
    }
  }

  // Pick Thumbnail image from media
  void updateAppLogo() async {
    try {
      loading.value = true;

      final controller = Get.put(MediaController());
      List<ImageModel>? selectedImages =
          await controller.selectImagesFromMedia();

      // Handle the selected images
      if (selectedImages != null && selectedImages.isNotEmpty) {
        ImageModel selectedImage = selectedImages.first;

        // Update settings in Firestore
        await settingsRepository
            .updateSingleField({'appLogo': selectedImage.url});

        // Update the main image using selectedImage
        settings.value.appLogo = selectedImage.url;
        settings.refresh();

        ALoaders.successSnackBar(
            title: 'Congratulations', message: 'App Logo has been updated.');
      }
    } catch (e) {
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      loading.value = false;
    }
  }

  void updateSettingInformation() async {
    try {
      // Check Internet
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        ALoaders.warningSnackBar(
          title: 'No Internet',
          message: 'Please check your internet connection and try again.',
        );
        return;
      }

      // Form Validation
      if (!formkey.currentState!.validate()) {
        return;
      }

      loading.value = true;

      settings.value.appName = appNameController.text.trim();
      settings.value.taxRate =
          double.tryParse(taxController.text.trim()) ?? 0.0;
      settings.value.shippingCost =
          double.tryParse(shippingController.text.trim()) ?? 0.0;
      settings.value.freeShippingThreshold =
          double.tryParse(freeShippingThresholdController.text.trim()) ?? 0.0;

      await settingsRepository.updateSettingsDetails(settings.value);
      settings.refresh();

      ALoaders.successSnackBar(
          title: 'Congratulations', message: 'App settings has been updated');
    } catch (e) {
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      loading.value = false;
    }
  }
}
