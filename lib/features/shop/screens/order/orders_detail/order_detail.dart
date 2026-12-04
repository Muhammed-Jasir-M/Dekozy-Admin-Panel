import 'package:aura_kart_admin_panel/common/widgets/layouts/templates/site_layout.dart';
import 'package:aura_kart_admin_panel/common/widgets/loaders/loader_animation.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/order/order_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/order/orders_detail/responsive_screens/order_detail_desktop.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/order/orders_detail/responsive_screens/order_detail_mobile.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/order/orders_detail/responsive_screens/order_detail_tablet.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel? _order;
  String? _orderId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    _orderId = Get.parameters['orderId'];
    if (args is OrderModel) {
      _order = args;
    } else if (_orderId != null && _orderId!.isNotEmpty) {
      _loadOrderById(_orderId!);
    }
  }

  Future<void> _loadOrderById(String id) async {
    setState(() => _loading = true);
    final controller = Get.isRegistered<OrderController>()
        ? OrderController.instance
        : Get.put(OrderController());
    if (controller.allItems.isEmpty) {
      await controller.fetchData();
    }
    final match = controller.allItems
        .firstWhereOrNull((o) => o.docId == id || o.id == id);
    if (mounted) {
      setState(() {
        _order = match;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const ASiteTemplate(
        desktop: Center(child: ALoaderAnimation()),
        tablet: Center(child: ALoaderAnimation()),
        mobile: Center(child: ALoaderAnimation()),
      );
    }

    final order = _order;
    if (order == null) {
      final fallback = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Order not found'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Get.offAllNamed(ARoutes.orders),
              child: const Text('Back to Orders'),
            ),
          ],
        ),
      );
      return ASiteTemplate(desktop: fallback, tablet: fallback, mobile: fallback);
    }

    return ASiteTemplate(
      desktop: OrderDetailDesktopScreen(order: order, orderId: _orderId),
      tablet: OrderDetailTabletScreen(order: order, orderId: _orderId),
      mobile: OrderDetailMobileScreen(order: order, orderId: _orderId),
    );
  }
}
