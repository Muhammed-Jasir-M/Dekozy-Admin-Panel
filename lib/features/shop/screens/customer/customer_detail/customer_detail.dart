import 'package:aura_kart_admin_panel/common/widgets/layouts/templates/site_layout.dart';
import 'package:aura_kart_admin_panel/common/widgets/loaders/loader_animation.dart';
import 'package:aura_kart_admin_panel/data/repositories/user/user_repository.dart';
import 'package:aura_kart_admin_panel/features/personalisation/models/user_model.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/customer/customer_detail_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/customer/customer_detail/responsive_screens/customer_detail_desktop.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/customer/customer_detail/responsive_screens/customer_detail_mobile.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/customer/customer_detail/responsive_screens/customer_detail_tablet.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  UserModel? _customer;
  String _customerId = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    _customerId = Get.parameters['customerId'] ?? '';
    final detailController = Get.put(CustomerDetailController());

    if (args is UserModel) {
      _customer = args;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) detailController.initCustomer(args);
      });
    } else if (_customerId.isNotEmpty) {
      _loadCustomer(_customerId, detailController);
    }
  }

  Future<void> _loadCustomer(
      String id, CustomerDetailController detailController) async {
    setState(() => _loading = true);
    final repo = Get.isRegistered<UserRepository>()
        ? UserRepository.instance
        : Get.put(UserRepository());
    final user = await repo.fetchUserDetails(id);
    if (mounted) {
      setState(() {
        _customer = (user.id ?? '').isNotEmpty ? user : null;
        _loading = false;
      });
      if (_customer != null) {
        detailController.initCustomer(_customer!);
      }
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

    final customer = _customer;
    if (customer == null) {
      final fallback = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Customer not found'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Get.offAllNamed(ARoutes.customers),
              child: const Text('Back to Customers'),
            ),
          ],
        ),
      );
      return ASiteTemplate(desktop: fallback, tablet: fallback, mobile: fallback);
    }

    return ASiteTemplate(
      desktop: CustomerDetailDesktopScreen(
          customer: customer, customerId: _customerId),
      tablet: CustomerDetailTabletScreen(
          customer: customer, customerId: _customerId),
      mobile: CustomerDetailMobileScreen(
          customer: customer, customerId: _customerId),
    );
  }
}
