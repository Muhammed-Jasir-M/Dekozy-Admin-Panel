import 'package:aura_kart_admin_panel/common/widgets/breadcrumbs/breadcrumb_with_heading.dart';
import 'package:aura_kart_admin_panel/features/personalisation/screens/settings/widgets/image_meta.dart';
import 'package:aura_kart_admin_panel/features/personalisation/screens/settings/widgets/settings_form.dart';
import 'package:flutter/material.dart';

class SettingsDesktopScreen extends StatelessWidget {
  const SettingsDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ABreadcrumbsWithHeading(
              heading: 'Settings',
              breadcrumbItems: ['Settings'],
            ),
            SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 280, child: ImageAndMeta()),
                SizedBox(width: 20),
                Expanded(child: SettingsForm()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
