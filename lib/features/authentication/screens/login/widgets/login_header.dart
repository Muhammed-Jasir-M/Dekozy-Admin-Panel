import 'package:aura_kart_admin_panel/features/authentication/screens/widgets/auth_form_widgets.dart';
import 'package:aura_kart_admin_panel/utils/constants/text_strings.dart';
import 'package:flutter/material.dart';

class ALoginHeader extends StatelessWidget {
  const ALoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const AAuthSectionHeader(
      title: ATexts.loginTitle,
      subtitle: ATexts.loginSubTitle,
    );
  }
}
