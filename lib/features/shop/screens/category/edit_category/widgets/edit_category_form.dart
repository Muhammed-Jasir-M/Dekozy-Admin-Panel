import 'package:aura_kart_admin_panel/common/widgets/containers/rounded_container.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/image_uploader.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/category/category_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/controllers/category/edit_category_controller.dart';
import 'package:aura_kart_admin_panel/features/shop/models/category_model.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/constants/image_strings.dart';
import 'package:aura_kart_admin_panel/utils/constants/sizes.dart';
import 'package:aura_kart_admin_panel/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class EditCategoryForm extends StatefulWidget {
  const EditCategoryForm({super.key, required this.category});

  final CategoryModel category;

  @override
  State<EditCategoryForm> createState() => _EditCategoryFormState();
}

class _EditCategoryFormState extends State<EditCategoryForm> {
  late final EditCategoryController editController;
  late final CategoryController categoryController;

  @override
  void initState() {
    super.initState();
    editController = Get.put(EditCategoryController());
    categoryController = Get.put(CategoryController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) editController.init(widget.category);
    });
  }

  @override
  void didUpdateWidget(covariant EditCategoryForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category.id != widget.category.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) editController.init(widget.category);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: ARoundedContainer(
        width: double.infinity,
        padding: const EdgeInsets.all(ASizes.defaultSpace),
        child: Form(
          key: editController.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Heading
              const SizedBox(height: ASizes.sm),
              Text('Update Category',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: ASizes.spaceBtwSections),

              // Name Text Field
              TextFormField(
                controller: editController.name,
                validator: (value) =>
                    AValidator.validateEmptyText('Name', value),
                decoration: const InputDecoration(
                  labelText: 'Category Name',
                  prefixIcon: Icon(Iconsax.category),
                ),
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields),

              // Category Dropdown
              Obx(
                () {
                  final availableParents = categoryController.allItems
                      .where((item) => item.id != widget.category.id)
                      .toList();
                  final selectedId = editController.selectedParent.value.id;
                  final currentParent = selectedId.isNotEmpty
                      ? availableParents
                          .firstWhereOrNull((c) => c.id == selectedId)
                      : null;

                  return DropdownButtonFormField<CategoryModel?>(
                    key: ValueKey(currentParent?.id ?? 'none'),
                    decoration: const InputDecoration(
                      hintText: 'Parent Category',
                      labelText: 'Parent Category',
                      prefixIcon: Icon(Iconsax.bezier),
                    ),
                    // ignore: deprecated_member_use
                    value: currentParent,
                    onChanged: (newValue) => editController.selectedParent.value =
                        newValue ?? CategoryModel.empty(),
                    items: [
                      const DropdownMenuItem<CategoryModel?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ...availableParents.map(
                        (item) => DropdownMenuItem<CategoryModel?>(
                          value: item,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [Text(item.name)],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields * 2),

              // Image
              Obx(
                () => AImageUploader(
                  width: 80,
                  height: 80,
                  image: editController.imageURL.value.isNotEmpty
                      ? editController.imageURL.value
                      : AImages.defaultImage,
                  imageType: editController.imageURL.value.isNotEmpty
                      ? ImageType.network
                      : ImageType.asset,
                  onIconButtonPressed: () => editController.pickImage(),
                ),
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields),

              // Featured Checkbox
              Obx(
                () => CheckboxMenuButton(
                  value: editController.isFeatured.value,
                  onChanged: (value) =>
                      editController.isFeatured.value = value ?? false,
                  child: const Text('Featured'),
                ),
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields * 2),

              // Update Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () =>
                      editController.updateCategory(widget.category),
                  child: const Text('Update'),
                ),
              ),
              const SizedBox(height: ASizes.spaceBtwInputFields * 2),
            ],
          ),
        ),
      ),
    );
  }
}
