import 'package:aura_kart_admin_panel/utils/popups/full_screen_loader.dart';
import 'package:aura_kart_admin_panel/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class ABaseController<T> extends GetxController {
  RxBool isLoading = false.obs;
  RxInt sortColumnIndex = 1.obs;
  RxBool sortAscending = true.obs;
  RxList<T> allItems = <T>[].obs;
  RxList<T> filteredItems = <T>[].obs;
  RxList<bool> selectedRows = <bool>[].obs;
  final searchTextController = TextEditingController();

  @override
  void onInit() {
    fetchData();
    super.onInit();
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }

  // Abstract method to be implemented by subclass for fetching items.
  Future<List<T>> fetchItems();

  // Abstract method to be implemented by subclass for deleting an item.
  Future<void> deleteItem(T item);

  // Abstract method to be implemented by subclass for checking if an item contains the search query.
  bool containsSearchQuery(T item, String query);

  // Common Method for Fetching Data
  Future<void> fetchData() async {
    try {
      isLoading.value = true;

      final fetchedItems = await fetchItems();

      allItems.assignAll(fetchedItems);
      searchQuery(searchTextController.text);
    } catch (e) {
      isLoading.value = false;
      AFullScreenLoader.stopLoading();
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Common Method for Searching based on a Query
  void searchQuery(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      filteredItems.assignAll(allItems);
    } else {
      filteredItems.assignAll(
        allItems.where((item) => containsSearchQuery(item, trimmed)),
      );
    }
    selectedRows
        .assignAll(List.generate(filteredItems.length, (index) => false));
  }

  // Common Method for Sorting items by a property
  void sortByProperty(
    int sortColumnIdx,
    bool ascending,
    Function(T) property,
  ) {
    sortAscending.value = ascending;
    sortColumnIndex.value = sortColumnIdx;
    filteredItems.sort((a, b) {
      if (ascending) {
        return property(a).compareTo(property(b));
      } else {
        return property(b).compareTo(property(a));
      }
    });
  }

  // Method for adding an item to the lists.
  void addItemToLists(T item) {
    allItems.add(item);
    final query = searchTextController.text.trim();
    if (query.isEmpty || containsSearchQuery(item, query)) {
      filteredItems.add(item);
    }
    selectedRows
        .assignAll(List.generate(filteredItems.length, (index) => false));
  }

  // Method for updating an item in the lists
  void updateItemfromLists(T item) {
    final itemIndex = allItems.indexWhere((i) => i == item);
    final filteredItemIndex = filteredItems.indexWhere((i) => i == item);

    if (itemIndex != -1) allItems[itemIndex] = item;
    if (filteredItemIndex != -1) filteredItems[filteredItemIndex] = item;
  }

  // Method for removing an item from the lists.
  void removeItemFromLists(T item) {
    allItems.remove(item);
    filteredItems.remove(item);
    selectedRows
        .assignAll(List.generate(filteredItems.length, (index) => false));
  }

  // Common Method for confirming deletion and performing the deletion.
  Future<void> confirmAndDeleteItem(T item) async {
    // Show a Confirmation Dialog
    Get.defaultDialog(
      title: 'Delete Item',
      content: const Text('Are you sure you want to delete this item?'),
      confirm: ElevatedButton(
        onPressed: () async => deleteOnConfirm(item),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text('Delete'),
      ),
      cancel: OutlinedButton(
        onPressed: () => Get.back(),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text('Cancel'),
      ),
    );
  }

  // Method to be implemented by subclasses for handling confirmation before deleteing an item.
  Future<void> deleteOnConfirm(T item) async {
    try {
      // Remove the Confirmation Dialog
      AFullScreenLoader.stopLoading();

      // Start the Loader
      AFullScreenLoader.popUpCircular();

      // Delete Firestore Data
      await deleteItem(item);

      removeItemFromLists(item);

      AFullScreenLoader.stopLoading();

      ALoaders.successSnackBar(
          title: 'Item Deleted', message: 'Your Item has been Deleted');
    } catch (e) {
      AFullScreenLoader.stopLoading();
      ALoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    }
  }
}
