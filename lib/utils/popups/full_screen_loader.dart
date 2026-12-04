import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../common/widgets/loaders/animation_loader.dart';
import '../../common/widgets/loaders/circular_loader.dart';
import '../constants/colors.dart';
import '../helpers/helper_functions.dart';

/// A utility class for managing a full-screen loading dialog.
class AFullScreenLoader {
  /// Open a full-screen loading dialog with a given text and animation.
  /// This method doesn't return anything.
  ///
  /// Parameters:
  ///   - text: The text to be displayed in the loading dialog.
  ///   - animation: The Lottie animation to be shown.
  static void openLoadingDialog(String text, String animation) {
    final overlayContext = Get.overlayContext;
    if (overlayContext == null) return;

    showDialog(
      context: overlayContext,
      barrierDismissible:
          false, // The dialog can't be dismissed by tapping outside it
      builder: (_) => PopScope(
        canPop: false, // Disable popping with the back button
        child: Material(
          color: AHelperFunctions.isDarkMode(overlayContext)
              ? AColors.dark
              : AColors.white,
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: SingleChildScrollView(
              child: Center(
                child: Column(
                  children: [
                    const SizedBox(height: 200),
                    AAnimationLoaderWidget(text: text, animation: animation),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void popUpCircular() {
    Get.defaultDialog(
      title: '',
      onWillPop: () async => false,
      content: const ACircularLoader(),
      backgroundColor: Colors.transparent,
    );
  }

  /// Stop the currently open loading dialog.
  static void stopLoading() {
    final overlayContext = Get.overlayContext;
    if (overlayContext == null) return;

    final navigator = Navigator.of(overlayContext);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }
}
