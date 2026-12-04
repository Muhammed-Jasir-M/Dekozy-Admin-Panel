import 'package:aura_kart_admin_panel/common/widgets/layouts/headers/headers.dart';
import 'package:aura_kart_admin_panel/common/widgets/layouts/sidebars/sidebar.dart';
import 'package:flutter/material.dart';

class MobileLayout extends StatefulWidget {
  const MobileLayout({super.key, this.body});

  final Widget? body;

  @override
  State<MobileLayout> createState() => _MobileLayoutState();
}

class _MobileLayoutState extends State<MobileLayout> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: const ASidebar(),
      appBar: AHeader(scaffoldKey: scaffoldKey),
      body: widget.body ?? const SizedBox(),
    );
  }
}
