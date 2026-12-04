import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/rounded_image.dart';

import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/image_strings.dart';
import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:aura_kart_admin_panel/utils/device/device_utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderTransaction extends StatelessWidget {
  const OrderTransaction({super.key, required this.order});

  final OrderModel order;

  String _paymentIcon(String method) {
    final lower = method.toLowerCase();
    if (lower.contains('google')) return AImages.googlePay;
    if (lower.contains('apple')) return AImages.applePay;
    if (lower.contains('visa')) return AImages.visa;
    if (lower.contains('master')) return AImages.masterCard;
    if (lower.contains('paytm')) return AImages.paytm;
    if (lower.contains('paystack')) return AImages.paystack;
    if (lower.contains('card')) return AImages.creditCard;
    return AImages.paypal;
  }

  @override
  Widget build(BuildContext context) {
    return ARoundedContainer(
      padding: EdgeInsets.all(ASizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Transactions',
              style: Theme.of(context).textTheme.headlineMedium),
          SizedBox(height: ASizes.spaceBtwSections),
          Row(
            children: [
              Expanded(
                flex: ADeviceUtils.isMobileScreen(context) ? 2 : 1,
                child: Row(
                  children: [
                    ARoundedImage(
                        imageType: ImageType.asset,
                        image: _paymentIcon(order.paymentMethod)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Payment via ${order.paymentMethod.capitalize}',
                              style: Theme.of(context).textTheme.titleLarge),
                          Text('${order.paymentMethod.capitalize} transaction',
                              style: Theme.of(context).textTheme.labelMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Date',
                        style: Theme.of(context).textTheme.labelMedium),
                    Text(order.formattedOrderDate,
                        style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total',
                        style: Theme.of(context).textTheme.labelMedium),
                    Text('₹${order.totalAmount.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
