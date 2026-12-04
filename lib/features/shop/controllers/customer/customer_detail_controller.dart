import 'package:aura_kart_admin_panel/data/repositories/address/address_repository.dart';
import 'package:aura_kart_admin_panel/data/repositories/user/user_repository.dart';
import 'package:aura_kart_admin_panel/features/personalisation/models/user_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerDetailController extends GetxController {
  static CustomerDetailController get instance => Get.find();

  RxBool ordersLoading = true.obs;
  RxBool addressesLoading = true.obs;
  RxInt sortColumnIndex = 1.obs;
  RxBool sortAscending = true.obs;
  RxList<bool> selectedRows = <bool>[].obs;
  Rx<UserModel> customer = UserModel.empty().obs;

  final addressRepository = Get.put(AddressRepository());
  final userRepository = Get.isRegistered<UserRepository>()
      ? UserRepository.instance
      : Get.put(UserRepository());

  final searchTextController = TextEditingController();

  RxList<OrderModel> allCustomerOrders = <OrderModel>[].obs;
  RxList<OrderModel> filteredCustomerOrders = <OrderModel>[].obs;

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }

  void initCustomer(UserModel user) {
    customer.value = user;
    getCustomerOrders();
    getCustomerAddresses();
  }

  /// Load customer orders
  Future<void> getCustomerOrders() async {
    try {
      // Show loader while loading data
      ordersLoading.value = true;

      // Fetch customer orders
      if (customer.value.id != null && customer.value.id!.isNotEmpty) {
        customer.value.orders =
            await userRepository.fetchUserOrders(customer.value.id!);
      } else {
        customer.value.orders = [];
      }

      // Update the orders list
      allCustomerOrders.assignAll(customer.value.orders ?? []);

      // Update filtered list
      filteredCustomerOrders.assignAll(customer.value.orders ?? []);

      // Add all rows as false [Not Selected]
      selectedRows.assignAll(
        List.generate(filteredCustomerOrders.length, (index) => false),
      );
    } catch (e) {
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      ordersLoading.value = false;
    }
  }

  /// Load customer address
  Future<void> getCustomerAddresses() async {
    try {
      // Show loader while loading data
      addressesLoading.value = true;

      // fetch customer addresses
      if (customer.value.id != null && customer.value.id!.isNotEmpty) {
        customer.value.addresses =
            await addressRepository.fetchUserAddresses(customer.value.id!);
        customer.refresh();
      } else {
        customer.value.addresses = [];
      }
    } catch (e) {
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      addressesLoading.value = false;
    }
  }

  /// Search query filter
  void searchQuery(String query) {
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) {
      filteredCustomerOrders.assignAll(allCustomerOrders);
    } else {
      filteredCustomerOrders.assignAll(
        allCustomerOrders.where(
          (order) =>
              order.id.toLowerCase().contains(lower) ||
              order.formattedOrderDate.toLowerCase().contains(lower) ||
              order.status.name.toLowerCase().contains(lower),
        ),
      );
    }
    selectedRows.assignAll(
      List.generate(filteredCustomerOrders.length, (index) => false),
    );
    update();
  }

  /// sorting related code
  void sortById(int sortColumnIdx, bool ascending) {
    sortAscending.value = ascending;
    filteredCustomerOrders.sort(
      (a, b) {
        if (ascending) {
          return a.id.toLowerCase().compareTo(b.id.toLowerCase());
        } else {
          return b.id.toLowerCase().compareTo(a.id.toLowerCase());
        }
      },
    );
    sortColumnIndex.value = sortColumnIdx;

    update();
  }
}
