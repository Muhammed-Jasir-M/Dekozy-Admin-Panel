import 'package:aura_kart_admin_panel/data/repositories/authentication/authentication_repository.dart';
import 'package:aura_kart_admin_panel/features/media/controller/media_controller.dart';
import 'package:aura_kart_admin_panel/features/media/models/image_model.dart';
import 'package:aura_kart_admin_panel/features/personalisation/models/user_model.dart';
import 'package:aura_kart_admin_panel/data/repositories/user/user_repository.dart';
import 'package:aura_kart_admin_panel/utils/helpers/network_manager.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserController extends GetxController {
  static UserController get instance => Get.find();

  /// Variables
  RxBool loading = false.obs;
  Rx<UserModel> user = UserModel.empty().obs;

  final formKey = GlobalKey<FormState>();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();

  // dependencies
  final userRepository = Get.put(UserRepository());

  @override
  void onInit() {
    if (AuthenticationRepository.instance.isAuthenticated) {
      fetchUserDetails();
    }
    super.onInit();
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void _syncTextControllers(UserModel userData) {
    firstNameController.text = userData.firstName;
    lastNameController.text = userData.lastName;
    phoneController.text = userData.phoneNumber;
  }

  /// Fetch user details from the repository
  Future<UserModel> fetchUserDetails() async {
    try {
      loading.value = true;
      final fetchedUser = await userRepository.fetchAdminDetails();
      user.value = fetchedUser;
      _syncTextControllers(fetchedUser);
      return fetchedUser;
    } catch (e) {
      ALoaders.errorSnackBar(
        title: 'Whoops! Something went wrong.',
        message: e.toString(),
      );
      return UserModel.empty();
    } finally {
      loading.value = false;
    }
  }

  // pick thumbnail image from media
  void updateProfilePicture() async {
    try {
      loading.value = true;
      final controller = Get.put(MediaController());
      List<ImageModel>? selectedImages =
          await controller.selectImagesFromMedia();

      // handles the selected images
      if (selectedImages != null && selectedImages.isNotEmpty) {
        ImageModel selectedImage = selectedImages.first;

        // update profile in firestore
        await userRepository
            .updateSingleField({'ProfilePicture': selectedImage.url});

        // update the main image using the selectedImage
        user.value.profilePicture = selectedImage.url;
        user.refresh();
        ALoaders.successSnackBar(
            title: 'Congratulations',
            message: 'Your profile picture has been updated');
      }
    } catch (e) {
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      loading.value = false;
    }
  }

  void updateUserInformation() async {
    try {
      // check internet connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        ALoaders.warningSnackBar(
          title: 'No Internet',
          message: 'Please check your internet connection and try again.',
        );
        return;
      }

      // form validation
      if (!formKey.currentState!.validate()) {
        return;
      }

      loading.value = true;

      user.value.firstName = firstNameController.text.trim();
      user.value.lastName = lastNameController.text.trim();
      user.value.phoneNumber = phoneController.text.trim();
      user.value.updatedAt = DateTime.now();

      await userRepository.updateUserDetails(user.value);
      user.refresh();

      ALoaders.successSnackBar(
          title: 'Congratulations', message: 'Your profile has been updated');
    } catch (e) {
      ALoaders.errorSnackBar(title: 'Uh Oh', message: e.toString());
    } finally {
      loading.value = false;
    }
  }
}
