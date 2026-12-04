import 'package:aura_kart_admin_panel/common/widgets/breadcrumbs/breadcrumb_with_heading.dart';
import 'package:aura_kart_admin_panel/common/widgets/chips/status_badge.dart';
import 'package:aura_kart_admin_panel/common/widgets/data_table/table_header.dart';
import 'package:aura_kart_admin_panel/common/widgets/images/user_avatar.dart';
import 'package:aura_kart_admin_panel/common/widgets/layouts/sidebars/menu/menu_item.dart';
import 'package:aura_kart_admin_panel/common/widgets/layouts/sidebars/sidebar_controller.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/forget_password/forget_password.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/login/login.dart';
import 'package:aura_kart_admin_panel/features/authentication/screens/reset_password/reset_password.dart';
import 'package:aura_kart_admin_panel/features/personalisation/models/setting_model.dart';
import 'package:aura_kart_admin_panel/features/shop/screens/dashboard/widgets/dashboard_card.dart';
import 'package:aura_kart_admin_panel/features/shop/models/brand_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/category_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/order_model.dart';
import 'package:aura_kart_admin_panel/features/shop/models/product_model.dart';
import 'package:aura_kart_admin_panel/routes/routes.dart';
import 'package:aura_kart_admin_panel/utils/constants/enums.dart';
import 'package:aura_kart_admin_panel/utils/formatters/formatter.dart';
import 'package:aura_kart_admin_panel/utils/helpers/cloud_helper_functions.dart';
import 'package:aura_kart_admin_panel/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  group('AValidator tests', () {
    test('validateEmptyText rejects null, empty, and whitespace-only strings', () {
      expect(AValidator.validateEmptyText('Title', null), isNotNull);
      expect(AValidator.validateEmptyText('Title', ''), isNotNull);
      expect(AValidator.validateEmptyText('Title', '   \t\n '), isNotNull);
      expect(AValidator.validateEmptyText('Title', 'Sofa'), isNull);
    });

    test('validateEmail handles standard, plus-tagged, and invalid emails', () {
      expect(AValidator.validateEmail('admin@dekozy.com'), isNull);
      expect(AValidator.validateEmail('admin+test@sub.dekozy.co.in'), isNull);
      expect(AValidator.validateEmail('invalid-email'), isNotNull);
      expect(AValidator.validateEmail('user@domain'), isNotNull);
    });
  });

  group('AFormatter tests', () {
    test('internationalFormatPhoneNumber handles short and 10-digit numbers safely', () {
      expect(AFormatter.internationalFormatPhoneNumber(''), '');
      expect(AFormatter.internationalFormatPhoneNumber('abc'), '');
      expect(AFormatter.internationalFormatPhoneNumber('1'), '+1');
      expect(AFormatter.internationalFormatPhoneNumber('12'), '+12');
      expect(
        AFormatter.internationalFormatPhoneNumber('9876543210'),
        contains('98765'),
      );
    });

    test('formatDate formats with 12-hour time without throwing', () {
      final date = DateTime(2026, 4, 5, 14, 30);
      final formatted = AFormatter.formatDate(date);
      expect(formatted, isNotEmpty);
      expect(formatted.toUpperCase(), contains('PM'));
    });
  });

  group('ACloudHelperFunctions tests', () {
    test('checkSingleRecordState prioritizes error state before missing data', () {
      final errorSnapshot = AsyncSnapshot<String>.withError(
        ConnectionState.done,
        Exception('boom'),
      );
      final widget = ACloudHelperFunctions.checkSingleRecordState(errorSnapshot);
      expect(widget, isNotNull);

      final emptySnapshot = AsyncSnapshot<String>.withData(ConnectionState.done, '');
      expect(emptySnapshot.hasData, isTrue);

      const waitingSnapshot = AsyncSnapshot<String>.waiting();
      expect(
        ACloudHelperFunctions.checkSingleRecordState(waitingSnapshot),
        isNotNull,
      );
    });

    test('checkMultiRecordState returns widget on error, waiting, or empty list', () {
      final errorSnapshot = AsyncSnapshot<List<String>>.withError(
        ConnectionState.done,
        Exception('network'),
      );
      expect(
        ACloudHelperFunctions.checkMultiRecordState(snapshot: errorSnapshot),
        isNotNull,
      );

      final emptySnapshot = AsyncSnapshot<List<String>>.withData(
        ConnectionState.done,
        <String>[],
      );
      expect(
        ACloudHelperFunctions.checkMultiRecordState(snapshot: emptySnapshot),
        isNotNull,
      );

      final loadedSnapshot = AsyncSnapshot<List<String>>.withData(
        ConnectionState.done,
        <String>['item'],
      );
      expect(
        ACloudHelperFunctions.checkMultiRecordState(snapshot: loadedSnapshot),
        isNull,
      );
    });
  });

  group('Model serialization & equality tests', () {
    test('BrandModel preserves productsCount in toJson and equality compares by id', () {
      final brand = BrandModel(
        id: 'b1',
        name: 'Dekozy',
        image: 'https://example.com/logo.png',
        productsCount: 42,
      );
      final json = brand.toJson();
      expect(json['ProductsCount'], 42);

      final sameIdBrand = BrandModel(
        id: 'b1',
        name: 'Dekozy Updated',
        image: '',
      );
      expect(brand == sameIdBrand, isTrue);
      expect(brand.hashCode, sameIdBrand.hashCode);
    });

    test('CategoryModel equality compares by id', () {
      final c1 = CategoryModel(id: 'c1', name: 'Chairs', image: '');
      final c2 = CategoryModel(id: 'c1', name: 'Dining Chairs', image: '');
      final c3 = CategoryModel(id: 'c2', name: 'Tables', image: '');
      expect(c1 == c2, isTrue);
      expect(c1 == c3, isFalse);
    });

    test('SettingsModel uses taxRate consistently across toJson and fromJson', () {
      final settings = SettingsModel(
        appName: 'Dekozy',
        taxRate: 18.0,
        shippingCost: 99.0,
        freeShippingThreshold: 999.0,
      );
      final json = settings.toJson();
      expect(json.containsKey('taxRate'), isTrue);
      expect(json['taxRate'], 18.0);
    });

    test('ProductModel serializes Date and supports empty factory', () {
      final now = DateTime(2026, 4, 1);
      final product = ProductModel(
        id: 'p1',
        stock: 10,
        price: 1500.0,
        title: 'Oak Lounge Chair',
        productType: ProductType.single.toString(),
        thumbnail: 'https://example.com/chair.png',
        armodel: '',
        date: now,
      );
      final json = product.toJson();
      expect(json['Date'], isNotNull);
      expect(ProductModel.empty().id, '');
    });

    test('OrderModel equality compares by id', () {
      final o1 = OrderModel(
        id: 'ord-1',
        status: OrderStatus.pending,
        items: const [],
        totalAmount: 1200.0,
        shippingCost: 0.0,
        taxCost: 0.0,
        orderDate: DateTime(2026, 4, 1),
      );
      final o2 = OrderModel(
        id: 'ord-1',
        status: OrderStatus.delivered,
        items: const [],
        totalAmount: 1200.0,
        shippingCost: 0.0,
        taxCost: 0.0,
        orderDate: DateTime(2026, 4, 2),
      );
      expect(o1 == o2, isTrue);
    });
  });

  group('UI & navigation tests', () {
    setUp(() {
      Get.testMode = true;
      Get.reset();
    });

    tearDown(() {
      Get.reset();
    });

    testWidgets('ABreadcrumbsWithHeading renders without leading slashes or overflow', (tester) async {
      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: ABreadcrumbsWithHeading(
                heading: 'Edit Product',
                breadcrumbItems: [ARoutes.products, 'Edit Product'],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Edit Product'), findsWidgets);
      expect(find.text('Products'), findsOneWidget);
      expect(find.textContaining('/products'), findsNothing);
    });

    test('SidebarController activeItem starts at dashboard', () {
      final sidebar = Get.put(SidebarController());
      expect(sidebar.activeItem.value, ARoutes.dashboard);
    });

    testWidgets('Auth screens render cleanly on desktop and mobile without overflow',
        (tester) async {
      // Desktop viewport (1440x900)
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to Dekozy'), findsOneWidget);
      expect(find.text('Create account'), findsNothing);
      expect(find.text('Forgot password?'), findsOneWidget);

      await tester.pumpWidget(
        const GetMaterialApp(home: ForgetPasswordScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reset password'), findsOneWidget);
      expect(find.text('Send reset link'), findsOneWidget);

      await tester.pumpWidget(
        const GetMaterialApp(home: ResetPasswordScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Check your inbox'), findsOneWidget);
      expect(find.text('Back to sign in'), findsOneWidget);

      // Mobile viewport (390x844)
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();
      expect(find.text('DEKOZY'), findsOneWidget);
      expect(find.text('Sign in to Dekozy'), findsOneWidget);

      await tester.pumpWidget(
        const GetMaterialApp(home: ForgetPasswordScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reset password'), findsOneWidget);
    });

    testWidgets(
        'Sidebar hover does not mirror active styling and UI components render cleanly',
        (tester) async {
      final sidebar = Get.put(SidebarController());
      sidebar.changeActiveItems(ARoutes.products);
      sidebar.changeHoverItems(ARoutes.categories);
      expect(sidebar.isActive(ARoutes.products), isTrue);
      expect(sidebar.isHovering(ARoutes.categories), isTrue);

      // Hovering active route clears hover so two states never collide
      sidebar.changeHoverItems(ARoutes.products);
      expect(sidebar.hoverItem.value, '');

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 220,
                    child: AMenuItem(
                      route: ARoutes.products,
                      icon: Icons.shopping_bag_outlined,
                      itemName: 'Products',
                    ),
                  ),
                  SizedBox(height: 16),
                  ADashboardCard(
                    title: 'Sales total',
                    subTitle: '₹9,69,449.30',
                    headingIcon: Icons.wallet,
                    deltaPercent: 12,
                  ),
                  SizedBox(height: 12),
                  AOrderStatusBadge(status: OrderStatus.delivered),
                  SizedBox(height: 12),
                  ATableHeader(buttonText: 'Add Product'),
                  SizedBox(height: 12),
                  AUserAvatar(
                    name: 'Dekozy Admin',
                    darkFallback: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sales total'), findsOneWidget);
      expect(find.text('12%'), findsOneWidget);
      expect(find.text('Delivered'), findsOneWidget);
      expect(find.text('Add Product'), findsOneWidget);
      expect(find.text('DA'), findsOneWidget);
    });
  });
}
