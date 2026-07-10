import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../utils/constants/image_strings.dart';

/// A loader widget with Lottie on native and a safe spinner on web.
class ALoaderAnimation extends StatelessWidget {
  const ALoaderAnimation({
    super.key,
    this.height = 300,
    this.width = 300,
  });

  final double height, width;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 200,
            width: 200,
            child: kIsWeb
                ? const Center(child: CircularProgressIndicator())
                : Lottie.asset(
                    AImages.defaultLoaderAnimation,
                    height: 200,
                    width: 200,
                  ),
          ),
          const SizedBox(height: ASizes.spaceBtwItems),
          const Text('Loading your data....'),
        ],
      ),
    );
  }
}