import 'package:aura_kart_admin_panel/features/personalisation/models/address_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/cart_item.model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/helpers/helper_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String docId;
  final String userId;
  OrderStatus status;
  final double totalAmount;
  final double shippingCost;
  final double taxCost;
  final DateTime orderDate;
  final String paymentMethod;
  final AddressModel? shippingAddress;
  final AddressModel? billingAddress;
  final DateTime? deliveryDate;
  final List<CartItemModel> items;
  final bool billingAddressSameAsShipping;

  OrderModel({
    required this.id,
    this.userId = '',
    this.docId = '',
    required this.status,
    required this.items,
    required this.totalAmount,
    required this.shippingCost,
    required this.taxCost,
    required this.orderDate,
    this.paymentMethod = 'Cash on delivery',
    this.billingAddress,
    this.shippingAddress,
    this.deliveryDate,
    this.billingAddressSameAsShipping = true,
  });

  String get formattedOrderDate => AHelperFunctions.getFormattedDate(orderDate);

  String get formattedDeliveryDate => deliveryDate != null
      ? AHelperFunctions.getFormattedDate(deliveryDate!)
      : '';

  String get orderStatusText {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipment on the way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  /// Static function to create an empty model
  static OrderModel empty() => OrderModel(
        id: '',
        items: [],
        status: OrderStatus.pending,
        totalAmount: 0,
        orderDate: DateTime.now(),
        shippingCost: 0,
        taxCost: 0,
      );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'status': status.toString(),
      'totalAmount': totalAmount,
      'shippingCost': shippingCost,
      'taxCost': taxCost,
      'orderDate': orderDate,
      'paymentMethod': paymentMethod,
      'shippingAddress': shippingAddress?.toJson(),
      'billingAddress': billingAddress?.toJson(),
      'billingAddressSameAsShipping': billingAddressSameAsShipping,
      'deliveryDate': deliveryDate,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  factory OrderModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>? ?? {};
    final rawStatus = data['status']?.toString() ?? '';
    final rawOrderDate = data['orderDate'];
    final rawDeliveryDate = data['deliveryDate'];
    final rawShippingAddress = data['shippingAddress'] as Map<String, dynamic>?;
    final rawBillingAddress = data['billingAddress'] as Map<String, dynamic>?;
    final sameAsShipping = data['billingAddressSameAsShipping'] as bool? ?? true;

    return OrderModel(
      docId: snapshot.id,
      id: (data['id'] ?? '').toString(),
      userId: (data['userId'] ?? '').toString(),
      status: OrderStatus.values.firstWhere(
        (e) => e.toString() == rawStatus || e.name == rawStatus,
        orElse: () => OrderStatus.pending,
      ),
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      shippingCost: (data['shippingCost'] as num?)?.toDouble() ?? 0.0,
      taxCost: (data['taxCost'] as num?)?.toDouble() ?? 0.0,
      orderDate: rawOrderDate is Timestamp
          ? rawOrderDate.toDate()
          : (rawOrderDate is DateTime ? rawOrderDate : DateTime.now()),
      paymentMethod: (data['paymentMethod'] ?? 'Cash on delivery').toString(),
      shippingAddress: rawShippingAddress != null
          ? AddressModel.fromMap(rawShippingAddress)
          : null,
      billingAddress: rawBillingAddress != null
          ? AddressModel.fromMap(rawBillingAddress)
          : (sameAsShipping && rawShippingAddress != null
              ? AddressModel.fromMap(rawShippingAddress)
              : null),
      billingAddressSameAsShipping: sameAsShipping,
      deliveryDate: rawDeliveryDate is Timestamp
          ? rawDeliveryDate.toDate()
          : (rawDeliveryDate is DateTime ? rawDeliveryDate : null),
      items: data['items'] is List
          ? (data['items'] as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .map((itemData) => CartItemModel.fromJson(itemData))
              .toList()
          : [],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OrderModel) return false;
    if (docId.isNotEmpty && other.docId.isNotEmpty) return docId == other.docId;
    return id.isNotEmpty && id == other.id;
  }

  @override
  int get hashCode => docId.isNotEmpty ? docId.hashCode : id.hashCode;
}
