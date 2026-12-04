import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/user_avatar.dart';
import 'package:aura_kart_admin_panel/features/personalisation/models/user_model.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/customer/customer_detail_controller.dart';
import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerInfo extends StatelessWidget {
  const CustomerInfo({super.key, required this.customer});

  final UserModel customer;

  @override
  Widget build(BuildContext context) {
    final detailController = CustomerDetailController.instance;

    return ARoundedContainer(
      padding: const EdgeInsets.all(ASizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Customer Info',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: ASizes.spaceBtwSections),

          // Personal Info Card
          Row(
            children: [
              AUserAvatar(
                size: 56,
                fontSize: 18,
                imageUrl: customer.profilePicture,
                name: customer.fullName.trim().isNotEmpty
                    ? customer.fullName
                    : customer.email,
              ),
              const SizedBox(width: ASizes.spaceBtwItems),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.fullName,
                      style: Theme.of(context).textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      customer.email,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: ASizes.spaceBtwSections),

          // Meta Data
          Row(
            children: [
              const SizedBox(width: 120, child: Text('Username')),
              const Text(':'),
              const SizedBox(width: ASizes.spaceBtwItems / 2),
              Expanded(
                child: Text(customer.username,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: ASizes.spaceBtwItems),

          Row(
            children: [
              const SizedBox(width: 120, child: Text('Country')),
              const Text(':'),
              const SizedBox(width: ASizes.spaceBtwItems / 2),
              Expanded(
                child: Text('India',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: ASizes.spaceBtwItems),

          Row(
            children: [
              const SizedBox(width: 120, child: Text('Phone Number')),
              const Text(':'),
              const SizedBox(width: ASizes.spaceBtwItems / 2),
              Expanded(
                child: Text(customer.phoneNumber,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: ASizes.spaceBtwItems),

          // Divider
          const Divider(),
          const SizedBox(height: ASizes.spaceBtwItems),

          // Additional Details
          Obx(() {
            final orders = detailController.allCustomerOrders;
            final sortedOrders = orders.toList()
              ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
            final lastOrderText = sortedOrders.isEmpty
                ? 'No orders yet'
                : '${sortedOrders.first.formattedOrderDate} #[${sortedOrders.first.id}]';
            final avgOrderValue = orders.isEmpty
                ? 0.0
                : orders.fold<double>(0.0, (sum, o) => sum + o.totalAmount) /
                    orders.length;

            return Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Last Order',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(lastOrderText),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Average Order Value',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text('\u{20B9}${avgOrderValue.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: ASizes.spaceBtwItems),

          // Additional Details Cont
          Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Registered',
                        style: Theme.of(context).textTheme.titleLarge),
                    Text(customer.createdAt != null
                        ? customer.formattedDate
                        : 'N/A'),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Email Marketing',
                        style: Theme.of(context).textTheme.titleLarge),
                    const Text('Subscribed'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
