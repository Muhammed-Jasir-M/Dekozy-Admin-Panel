import 'package:aura_kart_admin_panel/common/widgets/layouts/headers/headers.dart';
import 'package:flutter/material.dart';
import 'package:aura_kart_admin_panel/common/widgets/layouts/sidebars/sidebar.dart';

class TabletLayout extends StatefulWidget {
  const TabletLayout({super.key, this.body});

  final Widget? body;

  @override
  State<TabletLayout> createState() => _TabletLayoutState();
}

class _TabletLayoutState extends State<TabletLayout> {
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
