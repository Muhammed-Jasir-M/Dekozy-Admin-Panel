import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/user_avatar.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/order/order_detail_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderCustomer extends StatefulWidget {
  const OrderCustomer({super.key, required this.order});

  final OrderModel order;

  @override
  State<OrderCustomer> createState() => _OrderCustomerState();
}

class _OrderCustomerState extends State<OrderCustomer> {
  late final OrderDetailController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(OrderDetailController());
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCustomer());
  }

  @override
  void didUpdateWidget(covariant OrderCustomer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order.docId != widget.order.docId ||
        oldWidget.order.userId != widget.order.userId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadCustomer());
    }
  }

  void _loadCustomer() {
    if (!mounted) return;
    controller.order.value = widget.order;
    controller.getCustomerOfCurrentOrder();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final billingAddress = order.billingAddressSameAsShipping
        ? order.shippingAddress
        : order.billingAddress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Personal Info
        ARoundedContainer(
          padding: const EdgeInsets.all(ASizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Customer',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: ASizes.spaceBtwSections),
              Obx(
                () {
                  return Row(
                    children: [
                      AUserAvatar(
                        size: 52,
                        fontSize: 17,
                        imageUrl: controller.customer.value.profilePicture,
                        name: controller.customer.value.fullName
                                .trim()
                                .isNotEmpty
                            ? controller.customer.value.fullName
                            : controller.customer.value.email,
                      ),
                      const SizedBox(width: ASizes.spaceBtwItems),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.customer.value.fullName,
                              style: Theme.of(context).textTheme.titleLarge,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            Text(
                              controller.customer.value.email,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: ASizes.spaceBtwSections),

        // Contact Info
        Obx(
          () => SizedBox(
            width: double.infinity,
            child: ARoundedContainer(
              padding: const EdgeInsets.all(ASizes.defaultSpace),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contact Person',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: ASizes.spaceBtwSections),
                  Text(
                    controller.customer.value.fullName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: ASizes.spaceBtwItems / 2),
                  Text(
                    controller.customer.value.email,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: ASizes.spaceBtwItems / 2),
                  Text(
                    controller.customer.value.formattedPhoneNo.isNotEmpty
                        ? controller.customer.value.formattedPhoneNo
                        : '(+91) ***** *****',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: ASizes.spaceBtwSections),

        // Shipping Info
        SizedBox(
          width: double.infinity,
          child: ARoundedContainer(
            padding: const EdgeInsets.all(ASizes.defaultSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shipping Address',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: ASizes.spaceBtwSections),
                Text(
                  order.shippingAddress != null
                      ? order.shippingAddress!.name
                      : '',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: ASizes.spaceBtwItems / 2),
                Text(
                  order.shippingAddress != null
                      ? order.shippingAddress!.toString()
                      : '',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ASizes.spaceBtwSections),

        // Billing Info
        SizedBox(
          width: double.infinity,
          child: ARoundedContainer(
            padding: EdgeInsets.all(ASizes.defaultSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Billing Address',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SizedBox(height: ASizes.spaceBtwSections),
                Text(
                  billingAddress?.name ?? '',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                SizedBox(height: ASizes.spaceBtwItems / 2),
                Text(
                  billingAddress?.toString() ?? '',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ASizes.spaceBtwSections),
      ],
    );
  }
}
