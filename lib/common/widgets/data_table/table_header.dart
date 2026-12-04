import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ATableHeader extends StatelessWidget {
  const ATableHeader({
    super.key,
    this.onPressed,
    this.buttonText = 'Add',
    this.searchController,
    this.searchOnChanged,
    this.showLeftWidget = true,
    this.searchEnabled = true,
  });

  final Function()? onPressed;
  final String buttonText;
  final bool showLeftWidget;
  final bool searchEnabled;
  final TextEditingController? searchController;
  final Function(String)? searchOnChanged;

  @override
  Widget build(BuildContext context) {
    final isMobileScreen = ADeviceUtils.isMobileScreen(context);
    final isDesktopScreen = ADeviceUtils.isDesktopScreen(context);

    final searchField = SizedBox(
      height: 40,
      child: TextFormField(
        controller: searchController,
        onChanged: searchOnChanged,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
        decoration: const InputDecoration(
          hintText: 'Search...',
          prefixIcon: Icon(Iconsax.search_normal, size: 17),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
    );

    final actionButton = ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Iconsax.add, size: 18),
      label: Text(buttonText),
    );

    return isMobileScreen
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showLeftWidget) ...[
                actionButton,
                if (searchEnabled) const SizedBox(height: 12),
              ],
              if (searchEnabled) searchField,
            ],
          )
        : Row(
            children: [
              Expanded(
                flex: isDesktopScreen ? 3 : 1,
                child: showLeftWidget
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: actionButton,
                      )
                    : const SizedBox.shrink(),
              ),
              if (searchEnabled)
                SizedBox(
                  width: isDesktopScreen ? 300 : 240,
                  child: searchField,
                ),
            ],
          );
  }
}
