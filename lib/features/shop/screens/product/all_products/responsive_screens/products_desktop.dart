import 'package:aura_kart_admin_panel/features/shop/screens/product/all_products/widgets/products_catalog_view.dart';
import 'package:flutter/material.dart';

class ProductsDesktopScreen extends StatelessWidget {
  const ProductsDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProductsCatalogView(padding: EdgeInsets.all(24));
  }
}
