import 'package:aura_kart_admin_panel/common/widgets/layouts/templates/login_template.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/forget_password/widgets/header_form.dart';
import 'package:flutter/material.dart';

class ForgetPasswordScreenMobile extends StatelessWidget {
  const ForgetPasswordScreenMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return const ALoginTemplate(
      child: HeaderAndForm(),
    );
  }
}
