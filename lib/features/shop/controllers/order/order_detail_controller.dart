import 'package:aura_kart_admin_panel/data/repositories/user/user_repository.dart';
import 'package:aura_kart_admin_panel/features/personalisation/models/user_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:get/get.dart';

class OrderDetailController extends GetxController {
  static OrderDetailController get instance => Get.find();

  RxBool loading = true.obs;
  Rx<OrderModel> order = OrderModel.empty().obs;
  Rx<UserModel> customer = UserModel.empty().obs;

  // Load Customer Orders
  Future<void> getCustomerOfCurrentOrder() async {
    try {
      // Show loader while loading data
      loading.value = true;

      if (order.value.userId.isEmpty) {
        customer.value = UserModel.empty();
        return;
      }

      // Fetch customer details
      final userRepository = Get.isRegistered<UserRepository>()
          ? UserRepository.instance
          : Get.put(UserRepository());
      final user = await userRepository.fetchUserDetails(order.value.userId);

      customer.value = user;
    } catch (e) {
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      loading.value = false;
    }
  }
}
