import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/shimmers/shimmer.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/order/order_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderInfo extends StatefulWidget {
  const OrderInfo({super.key, required this.order});

  final OrderModel order;

  @override
  State<OrderInfo> createState() => _OrderInfoState();
}

class _OrderInfoState extends State<OrderInfo> {
  late final OrderController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<OrderController>()
        ? OrderController.instance
        : Get.put(OrderController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.orderStatus.value = widget.order.status;
    });
  }

  @override
  void didUpdateWidget(covariant OrderInfo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order.docId != widget.order.docId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.orderStatus.value = widget.order.status;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final isMobile = ADeviceUtils.isMobileScreen(context);

    Widget statusWidget() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Status'),
            Obx(
              () {
                if (controller.statusLoader.value) {
                  return const AShimmerEffect(width: double.infinity, height: 48);
                }

                return ARoundedContainer(
                  radius: ASizes.cardRadiusSm,
                  padding: const EdgeInsets.symmetric(
                      horizontal: ASizes.sm, vertical: 0),
                  backgroundColor: AHelperFunctions.getOrderStatusColor(
                          controller.orderStatus.value)
                      .withValues(alpha: 0.1),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<OrderStatus>(
                      isExpanded: true,
                      padding: const EdgeInsets.symmetric(vertical: 0),
                      value: controller.orderStatus.value,
                      onChanged: (OrderStatus? newValue) {
                        if (newValue != null) {
                          controller.updateOrderStatus(order, newValue);
                        }
                      },
                      items: OrderStatus.values.map(
                        (OrderStatus status) {
                          return DropdownMenuItem<OrderStatus>(
                            value: status,
                            child: Text(
                              status.name.capitalize.toString(),
                              style: TextStyle(
                                color: AHelperFunctions.getOrderStatusColor(
                                    status),
                              ),
                            ),
                          );
                        },
                      ).toList(),
                    ),
                  ),
                );
              },
            ),
          ],
        );

    return ARoundedContainer(
      padding: const EdgeInsets.all(ASizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Information',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: ASizes.spaceBtwSections),
          if (isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Date'),
                          Text(order.formattedOrderDate,
                              style: Theme.of(context).textTheme.bodyLarge),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Items'),
                          Text('${order.items.length} Items',
                              style: Theme.of(context).textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ASizes.spaceBtwItems),
                Row(
                  children: [
                    Expanded(flex: 2, child: statusWidget()),
                    const SizedBox(width: ASizes.spaceBtwItems),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total'),
                          Text('₹${order.totalAmount.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Date'),
                      Text(order.formattedOrderDate,
                          style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Items'),
                      Text('${order.items.length} Items',
                          style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(right: ASizes.spaceBtwItems),
                    child: statusWidget(),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total'),
                      Text('₹${order.totalAmount.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
              ],
            )
        ],
      ),
    );
  }
}
