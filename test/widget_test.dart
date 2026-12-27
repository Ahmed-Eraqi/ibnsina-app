import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ibnsina_app/core/config/api_config.dart';
import 'package:ibnsina_app/core/network/api_client.dart';
import 'package:ibnsina_app/core/network/api_exception.dart';
import 'package:ibnsina_app/core/network/token_storage.dart';
import 'package:ibnsina_app/core/theme/app_text.dart';
import 'package:ibnsina_app/core/utils/formatters.dart';
import 'package:ibnsina_app/core/utils/input_formatters.dart';
import 'package:ibnsina_app/core/utils/validators.dart';
import 'package:ibnsina_app/main.dart';
import 'package:ibnsina_app/models/admin_models.dart';
import 'package:ibnsina_app/models/auth_response.dart';
import 'package:ibnsina_app/models/cart.dart';
import 'package:ibnsina_app/models/category.dart';
import 'package:ibnsina_app/models/order.dart';
import 'package:ibnsina_app/models/paged_result.dart';
import 'package:ibnsina_app/models/product.dart';
import 'package:ibnsina_app/models/promo_banner.dart';
import 'package:ibnsina_app/models/user.dart';
import 'package:ibnsina_app/providers/admin_provider.dart';
import 'package:ibnsina_app/providers/auth_provider.dart';
import 'package:ibnsina_app/providers/cart_provider.dart';
import 'package:ibnsina_app/providers/orders_provider.dart';
import 'package:ibnsina_app/screens/admin/admin_banners_screen.dart';
import 'package:ibnsina_app/screens/admin/admin_categories_screen.dart';
import 'package:ibnsina_app/screens/admin/admin_product_form_screen.dart';
import 'package:ibnsina_app/screens/admin/admin_products_tab.dart';
import 'package:ibnsina_app/screens/auth/login_screen.dart';
import 'package:ibnsina_app/screens/checkout/checkout_screen.dart';
import 'package:ibnsina_app/screens/checkout/fake_card_screen.dart';
import 'package:ibnsina_app/services/admin_service.dart';
import 'package:ibnsina_app/services/auth_service.dart';
import 'package:ibnsina_app/services/cart_service.dart';
import 'package:ibnsina_app/services/category_service.dart';
import 'package:ibnsina_app/services/order_service.dart';
import 'package:ibnsina_app/services/product_service.dart';
import 'package:ibnsina_app/widgets/app_button.dart';
import 'package:ibnsina_app/widgets/app_logo_tile.dart';
import 'package:ibnsina_app/widgets/card_brand_badge.dart';
import 'package:ibnsina_app/widgets/product_card.dart';
import 'package:ibnsina_app/widgets/quantity_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryTokenStorage extends TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
  }
}

class _FakeCategoryService extends CategoryService {
  _FakeCategoryService(List<Category> initialItems)
      : items = List<Category>.from(initialItems),
        super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final List<Category> items;
  int getAllCalls = 0;

  @override
  Future<List<Category>> getAll() async {
    getAllCalls++;
    return List<Category>.from(items);
  }
}

class _FakeProductService extends ProductService {
  _FakeProductService(this.items, {this.banners = const []})
      : super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final List<Product> items;
  final List<PromoBanner> banners;
  int? lastCategoryId;
  String? lastSearch;

  @override
  Future<List<PromoBanner>> getActiveBanners() async => banners;

  @override
  Future<PagedResult<Product>> getProducts({
    String? search,
    int? categoryId,
    int page = 1,
    int pageSize = 20,
  }) async {
    lastSearch = search;
    lastCategoryId = categoryId;
    final filtered = items.where((p) {
      if (categoryId != null && p.categoryId != categoryId) return false;
      if (search != null &&
          search.isNotEmpty &&
          !p.name.toLowerCase().contains(search.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
    return PagedResult<Product>(
      items: filtered,
      total: filtered.length,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<Product> getById(int id) async =>
      items.firstWhere((item) => item.id == id);
}

class _FakeCartService extends CartService {
  _FakeCartService({Cart? cart})
      : _cart = cart ?? const Cart.empty(),
        super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final Cart _cart;
  int getCartCalls = 0;
  int addItemCalls = 0;
  int? lastAddedProductId;

  @override
  Future<Cart> getCart() async {
    getCartCalls++;
    return _cart;
  }

  @override
  Future<CartItem> addItem({
    required int productId,
    required int quantity,
  }) async {
    addItemCalls++;
    lastAddedProductId = productId;
    return CartItem(
      id: addItemCalls,
      productId: productId,
      productName: 'Panadol 500mg',
      unitPrice: 38,
      quantity: quantity,
      lineTotal: 38.0 * quantity,
      stock: 20,
      isAvailable: true,
    );
  }
}

class _FakeOrderService extends OrderService {
  _FakeOrderService({List<OrderSummary>? orders, this.createdOrder})
      : _orders = orders ?? const [],
        super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final List<OrderSummary> _orders;
  final OrderDetail? createdOrder;
  int getMyOrdersCalls = 0;

  @override
  Future<List<OrderSummary>> getMyOrders() async {
    getMyOrdersCalls++;
    return _orders;
  }

  @override
  Future<OrderDetail> checkout({
    required String shippingAddress,
    required bool saveAddress,
    String? contactPhone,
    required String paymentMethod,
  }) async {
    return createdOrder!;
  }

  @override
  Future<OrderDetail> getById(int orderId) async {
    return createdOrder!;
  }
}

class _FakeAdminService extends AdminService {
  _FakeAdminService({
    AdminSummary? summary,
    List<AdminProduct>? products,
    this.productsTotal,
    this.categoryStore,
    this.bannerStore,
    this.createCategoryError,
    this.deleteCategoryError,
  })  : _summary = summary ??
            const AdminSummary(
              pendingOrders: 2,
              lowStockCount: 3,
              outOfStockCount: 1,
              totalSales: 1250.5,
              customerCount: 14,
              ordersByStatus: OrderStatusCounts(
                pending: 2,
                shipped: 1,
                delivered: 5,
                cancelled: 1,
              ),
              recentOrders: [],
            ),
        _products = products ?? const [],
        super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final AdminSummary _summary;
  final List<AdminProduct> _products;
  final int? productsTotal;
  final List<Category>? categoryStore;
  final List<PromoBanner>? bannerStore;
  ApiException? createCategoryError;
  ApiException? deleteCategoryError;

  int getSummaryCalls = 0;
  int getProductsCalls = 0;
  double? lastUpdatedDiscountPrice = -1;
  double? lastUpdatedRegularPrice;
  String? lastUpdatedImageUrl = '__unset__';
  String? lastUploadedFolder;
  String? lastCreatedBannerActionType;
  int? lastCreatedBannerTargetId;
  Future<String> Function(String filePath, String folder)? uploadImageHandler;

  @override
  Future<AdminSummary> getSummary() async {
    getSummaryCalls++;
    return _summary;
  }

  @override
  Future<PagedResult<AdminOrderSummary>> getOrders({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    return PagedResult<AdminOrderSummary>(
      items: const [],
      total: 0,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<PagedResult<AdminProduct>> getProducts({
    String? search,
    int? categoryId,
    bool? isActive,
    int page = 1,
    int pageSize = 20,
  }) async {
    getProductsCalls++;
    return PagedResult<AdminProduct>(
      items: page == 1 ? _products : const [],
      total: productsTotal ?? _products.length,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<List<User>> getUsers() async => const [];

  @override
  Future<Category> createCategory({
    required String name,
    String? description,
  }) async {
    if (createCategoryError != null) throw createCategoryError!;
    final created = Category(
      id: (categoryStore?.length ?? 0) + 10,
      name: name.trim(),
      description:
          (description == null || description.trim().isEmpty)
              ? null
              : description.trim(),
    );
    categoryStore?.add(created);
    return created;
  }

  @override
  Future<Category> updateCategory(
    int categoryId, {
    required String name,
    String? description,
  }) async {
    final updated = Category(
      id: categoryId,
      name: name.trim(),
      description:
          (description == null || description.trim().isEmpty)
              ? null
              : description.trim(),
    );
    if (categoryStore != null) {
      final idx = categoryStore!.indexWhere((c) => c.id == categoryId);
      if (idx >= 0) categoryStore![idx] = updated;
    }
    return updated;
  }

  @override
  Future<void> deleteCategory(int categoryId) async {
    if (deleteCategoryError != null) throw deleteCategoryError!;
    categoryStore?.removeWhere((c) => c.id == categoryId);
  }

  @override
  Future<List<PromoBanner>> getAdminBanners() async {
    return List<PromoBanner>.from(bannerStore ?? const []);
  }

  @override
  Future<PromoBanner> createBanner({
    required String title,
    String? subtitle,
    required String imageUrl,
    required String actionType,
    int? targetId,
    required int sortOrder,
    required bool isActive,
  }) async {
    lastCreatedBannerActionType = actionType;
    lastCreatedBannerTargetId = targetId;
    final created = PromoBanner(
      id: (bannerStore?.length ?? 0) + 1,
      title: title.trim(),
      subtitle:
          (subtitle == null || subtitle.trim().isEmpty) ? null : subtitle.trim(),
      imageUrl: imageUrl.trim(),
      actionType: actionType,
      targetId: actionType == PromoBannerActionTypes.none ? null : targetId,
      sortOrder: sortOrder,
      isActive: isActive,
    );
    bannerStore?.add(created);
    return created;
  }

  @override
  Future<PromoBanner> updateBannerVisibility(
    int bannerId,
    bool isActive,
  ) async {
    final idx = bannerStore?.indexWhere((b) => b.id == bannerId) ?? -1;
    final existing = bannerStore![idx];
    final updated = PromoBanner(
      id: existing.id,
      title: existing.title,
      subtitle: existing.subtitle,
      imageUrl: existing.imageUrl,
      actionType: existing.actionType,
      targetId: existing.targetId,
      sortOrder: existing.sortOrder,
      isActive: isActive,
    );
    bannerStore![idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteBanner(int bannerId) async {
    bannerStore?.removeWhere((b) => b.id == bannerId);
  }

  @override
  Future<String> uploadImage(
    String filePath, {
    String folder = 'products',
  }) async {
    lastUploadedFolder = folder;
    if (uploadImageHandler != null) {
      return uploadImageHandler!(filePath, folder);
    }
    return '/images/$folder/uploaded.jpg';
  }

  @override
  Future<Product> updateProduct({
    required int productId,
    required String name,
    String? description,
    required double price,
    double? discountPrice,
    required int categoryId,
    String? imageUrl,
  }) async {
    lastUpdatedRegularPrice = price;
    lastUpdatedDiscountPrice = discountPrice;
    lastUpdatedImageUrl = imageUrl;
    return Product(
      id: productId,
      name: name,
      description: description,
      price: discountPrice ?? price,
      originalPrice: discountPrice != null ? price : null,
      stock: 10,
      category: 'Pain Relief',
      categoryId: categoryId,
      imageUrl: imageUrl,
      stockStatus: 'Low',
    );
  }
}

class _FakeAuthService extends AuthService {
  _FakeAuthService({
    this.meError,
    this.meUser,
    this.loginError,
    this.registerError,
  }) : super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final ApiException? meError;
  final User? meUser;
  ApiException? loginError;
  ApiException? registerError;

  @override
  Future<User> getMe() async {
    if (meError != null) throw meError!;
    return meUser!;
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    if (loginError != null) throw loginError!;
    final user = meUser ??
        User(
          id: 7,
          fullName: 'Customer Account',
          email: email.trim(),
          role: 'User',
          createdAt: DateTime.utc(2026, 12, 1),
        );
    return AuthResponse(
      token: 'fake-access-token',
      refreshToken: 'fake-refresh-token',
      expiresAt: DateTime.utc(2026, 12, 23),
      user: user,
    );
  }

  @override
  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    if (registerError != null) throw registerError!;
    final user = User(
      id: 8,
      fullName: fullName.trim(),
      email: email.trim(),
      role: 'User',
      createdAt: DateTime.utc(2026, 12, 22),
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
    );
    return AuthResponse(
      token: 'fake-access-token',
      refreshToken: 'fake-refresh-token',
      expiresAt: DateTime.utc(2026, 12, 23),
      user: user,
    );
  }

  @override
  Future<User> updateProfile({
    required String fullName,
    String? phone,
    String? address,
  }) async {
    return User(
      id: meUser?.id ?? 1,
      fullName: fullName.trim(),
      email: meUser?.email ?? 'mariam@example.com',
      role: meUser?.role ?? 'User',
      createdAt: meUser?.createdAt ?? DateTime.utc(2026, 12, 1),
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      address: address?.trim().isEmpty == true ? null : address?.trim(),
    );
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Use bundled offline Nunito fonts from assets/google_fonts/ (zero network fetches).
    GoogleFonts.config.allowRuntimeFetching = false;
    // Preload every weight used in AppText so FontLoader completes before tests assert.
    AppText.body;
    AppText.caption;
    AppText.heading;
    AppText.display;
    await GoogleFonts.pendingFonts();
  });

  test('Formatters.price uses EGP prefix and two decimals', () {
    expect(Formatters.price(38), 'EGP 38.00');
    expect(Formatters.price(215.5), 'EGP 215.50');
  });

  test('ApiConfig defaults to localhost:5055 and strips trailing slashes cleanly',
      () {
    expect(ApiConfig.baseUrl, 'http://localhost:5055');
    expect(
      ApiConfig.normalizeBaseUrl('https://api.example.com///'),
      'https://api.example.com',
    );
    expect(
      ApiConfig.resolveImageUrl(
        '/images/products/p1.jpg',
        overrideBaseUrl: 'https://api.example.com/',
      ),
      'https://api.example.com/images/products/p1.jpg',
    );
    expect(
      ApiConfig.resolveImageUrl(
        'images/banners/b1.jpg',
        overrideBaseUrl: 'https://api.example.com/',
      ),
      'https://api.example.com/images/banners/b1.jpg',
    );
    expect(
      ApiConfig.resolveImageUrl('https://cdn.example.com/img.png'),
      'https://cdn.example.com/img.png',
    );
    expect(ApiConfig.resolveImageUrl('   '), isNull);
  });

  test('Validators match backend password, phone, address, and card rules', () {
    expect(Validators.registerPassword('Passw0rd!'), isNull);
    expect(Validators.registerPassword('weakpass'), isNotNull);
    expect(Validators.registerPassword('NoSpecial1'), isNotNull);

    expect(Validators.optionalPhone(''), isNull);
    expect(Validators.optionalPhone('01012345678'), isNull);
    expect(Validators.optionalPhone('010-1234-5678'), isNull);
    expect(Validators.optionalPhone('010123456789'), isNotNull);
    expect(Validators.optionalPhone('1234'), isNotNull);

    expect(Validators.shippingAddress('123 Nile St, Cairo'), isNull);
    expect(Validators.shippingAddress('123'), isNotNull);

    expect(Validators.cardNumber('4242 4242 4242 4242'), isNull);
    expect(Validators.cardNumber('1234'), isNotNull);

    final refDate = DateTime.utc(2026, 12, 21);
    expect(Validators.cardExpiry('12/26', nowUtc: refDate), isNull);
    expect(Validators.cardExpiry('11/26', nowUtc: refDate), isNotNull);
    expect(Validators.cardExpiry('13/28', nowUtc: refDate), isNotNull);

    expect(Validators.cardCvv('123'), isNull);
    expect(Validators.cardCvv('1234'), isNull);
    expect(Validators.cardCvv('12'), isNotNull);
  });

  test('Product, Cart, and Order models parse Batch 2 DTO fields accurately',
      () {
    final product = Product.fromJson({
      'id': 5,
      'name': 'Panadol 500mg',
      'description': 'Paracetamol tablets',
      'price': 30,
      'originalPrice': 38,
      'discountPercent': 21,
      'stock': 10,
      'category': 'Pain Relief',
      'categoryId': 1,
      'imageUrl': '/images/products/panadol.jpg',
      'stockStatus': 'Low',
    });

    expect(product.hasDiscount, isTrue);
    expect(product.originalPrice, 38);
    expect(product.discountPercent, 21);
    expect(product.isLowStock, isTrue);
    expect(
      product.resolvedImageUrl,
      'http://localhost:5055/images/products/panadol.jpg',
    );

    final cart = Cart.fromJson({
      'items': [
        {
          'id': 1,
          'productId': 5,
          'productName': 'Panadol 500mg',
          'unitPrice': 30,
          'originalUnitPrice': 38,
          'discountPercent': 21,
          'quantity': 5,
          'lineTotal': 150,
          'imageUrl': null,
          'stock': 2,
          'isAvailable': true,
        },
        {
          'id': 2,
          'productId': 9,
          'productName': 'Hidden Item',
          'unitPrice': 50,
          'originalUnitPrice': null,
          'discountPercent': null,
          'quantity': 1,
          'lineTotal': 50,
          'imageUrl': null,
          'stock': 0,
          'isAvailable': false,
        },
      ],
      'totalAmount': 150,
      'totalSavings': 40,
      'itemCount': 6,
      'canCheckout': false,
    });

    expect(cart.totalSavings, 40);
    expect(cart.items.first.hasDiscount, isTrue);
    expect(cart.items.first.originalLineTotal, 190);
    expect(cart.items.first.exceedsStock, isTrue);
    expect(cart.hasStockIssues, isTrue);
    expect(cart.hasUnavailableItems, isTrue);
    expect(cart.canCheckout, isFalse);

    final order = OrderDetail.fromJson({
      'id': 12,
      'orderNumber': 'ORD-20261221-ABCDEF',
      'orderDate': '2026-12-21T10:00:00Z',
      'status': 'Pending',
      'totalAmount': 150,
      'shippingAddress': '12 Nile St, Maadi, Cairo',
      'contactPhone': '01001234567',
      'paymentMethod': 'Card',
      'paymentStatus': 'Unpaid',
      'paymentReference': null,
      'items': [
        {
          'productId': 5,
          'productName': 'Panadol 500mg',
          'unitPrice': 30,
          'quantity': 5,
          'subtotal': 150,
        },
      ],
    });

    expect(order.isPending, isTrue);
    expect(order.canPayNow, isTrue);
    expect(order.contactPhone, '01001234567');
    expect(order.items.single.subtotal, 150);
  });

  test('CartProvider and OrdersProvider load once per user and clear on logout',
      () async {
    final fakeCartService = _FakeCartService(
      cart: const Cart(
        items: [],
        totalAmount: 76,
        totalSavings: 10,
        itemCount: 2,
        canCheckout: true,
      ),
    );
    final fakeOrderService = _FakeOrderService(
      orders: [
        OrderSummary(
          id: 1,
          orderNumber: 'ORD-20261221-111111',
          orderDate: DateTime.utc(2026, 12, 21),
          status: 'Pending',
          totalAmount: 76,
          itemCount: 1,
          paymentMethod: 'CashOnDelivery',
          paymentStatus: 'Unpaid',
        ),
      ],
    );

    final cartProvider = CartProvider(cartService: fakeCartService);
    final ordersProvider = OrdersProvider(orderService: fakeOrderService);
    final user = User(
      id: 42,
      fullName: 'Mariam Hassan',
      email: 'mariam@example.com',
      role: 'User',
      createdAt: DateTime.utc(2026, 12, 1),
    );

    cartProvider.syncWithAuth(user);
    cartProvider.syncWithAuth(user);
    ordersProvider.syncWithAuth(user);
    ordersProvider.syncWithAuth(user);
    await Future<void>.delayed(Duration.zero);

    expect(fakeCartService.getCartCalls, 1);
    expect(fakeOrderService.getMyOrdersCalls, 1);
    expect(cartProvider.itemCount, 2);
    expect(ordersProvider.orders.length, 1);

    cartProvider.syncWithAuth(null);
    ordersProvider.syncWithAuth(null);
    expect(cartProvider.itemCount, 0);
    expect(ordersProvider.orders, isEmpty);
  });

  test('AuthProvider.updateProfile updates cached user immediately', () async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    await storage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final apiClient = ApiClient(tokenStorage: storage);
    final authProvider = AuthProvider(
      authService: _FakeAuthService(
        meUser: User(
          id: 7,
          fullName: 'Old Name',
          email: 'mariam@example.com',
          role: 'User',
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      ),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    await authProvider.init();

    await authProvider.updateProfile(
      fullName: 'Mariam Hassan',
      phone: '01001234567',
      address: '12 Nile St, Cairo',
    );

    expect(authProvider.user?.fullName, 'Mariam Hassan');
    expect(authProvider.user?.phone, '01001234567');
    expect(authProvider.user?.address, '12 Nile St, Cairo');
  });

  testWidgets(
      'ProductCard renders discount badge and stacked strikethrough price without overflow',
      (tester) async {
    const discounted = Product(
      id: 11,
      name: 'Centrum Adults 30 Tablets',
      price: 172,
      originalPrice: 215,
      discountPercent: 20,
      stock: 15,
      category: 'Vitamins',
      categoryId: 2,
      stockStatus: 'Low',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 170,
            height: 256,
            child: ProductCard(
              product: discounted,
              onTap: () {},
              onAddTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('-20%'), findsOneWidget);
    expect(find.text('EGP 215.00'), findsOneWidget);
    expect(find.text('EGP 172.00'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
  });

  testWidgets(
      'ProductCard out-of-stock fades only image tile and disables add button',
      (tester) async {
    var addTapped = false;
    const outOfStockProduct = Product(
      id: 10,
      name: 'Baby Shampoo 300ml',
      price: 95,
      stock: 0,
      category: 'Baby Care',
      categoryId: 6,
      stockStatus: 'OutOfStock',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 256,
            child: ProductCard(
              product: outOfStockProduct,
              onTap: () {},
              onAddTap: () => addTapped = true,
            ),
          ),
        ),
      ),
    );

    // Only the image tile uses Opacity(0.45); name, price, and badge stay outside Opacity.
    final imageOpacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(imageOpacity.opacity, 0.45);
    expect(find.text('Baby Shampoo 300ml'), findsOneWidget);
    expect(find.text('Out of stock'), findsOneWidget);
    expect(find.text('EGP 95.00'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(addTapped, isFalse);
  });

  testWidgets('QuantitySelector keeps minus enabled when quantity > stock',
      (tester) async {
    int? latestQuantity;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuantitySelector(
            quantity: 4,
            maxStock: 2,
            onChanged: (value) => latestQuantity = value,
          ),
        ),
      ),
    );

    // Plus must be disabled when quantity exceeds stock
    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(latestQuantity, isNull);

    // Minus must remain enabled so the user can step quantity back down
    await tester.tap(find.byIcon(Icons.remove_rounded));
    expect(latestQuantity, 3);
  });

  testWidgets('First launch shows Onboarding -> Login -> Guest CustomerShell',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _InMemoryTokenStorage();
    final apiClient = ApiClient(tokenStorage: storage);
    final cartService = _FakeCartService();
    final orderService = _FakeOrderService();
    final authProvider = AuthProvider(
      authService: _FakeAuthService(),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    final cartProvider = CartProvider(cartService: cartService);
    final ordersProvider = OrdersProvider(orderService: orderService);
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);
    await authProvider.init();

    final categoryService = _FakeCategoryService(const [
      Category(id: 1, name: 'Pain Relief', description: 'Tablets and syrups'),
    ]);
    final productService = _FakeProductService(const [
      Product(
        id: 1,
        name: 'Panadol 500mg',
        price: 38,
        stock: 25,
        category: 'Pain Relief',
        categoryId: 1,
        stockStatus: 'InStock',
      ),
    ]);

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        cartProvider: cartProvider,
        ordersProvider: ordersProvider,
        adminProvider: adminProvider,
        categoryService: categoryService,
        productService: productService,
        cartService: cartService,
        orderService: orderService,
        adminService: adminService,
      ),
    );
    await tester.pumpAndSettle();

    // Onboarding slide 1 appears on first launch
    expect(
      find.text('Medicines and health products, delivered'),
      findsOneWidget,
    );

    // Skip onboarding -> lands on unified Auth screen (Sign In tab default)
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sign in to manage your cart and orders'),
      findsOneWidget,
    );
    expect(find.text('Sign Up'), findsOneWidget);

    // Skip Login -> lands on Guest CustomerShell with live categories & products
    await tester.tap(find.text('Skip and browse products'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Pain Relief'), findsOneWidget);
    expect(find.text('Panadol 500mg'), findsOneWidget);
  });

  testWidgets(
      'Startup offline error keeps tokens and offers Retry / Continue as guest',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    await storage.saveTokens(
      accessToken: 'stored-access',
      refreshToken: 'stored-refresh',
    );
    final apiClient = ApiClient(tokenStorage: storage);
    final cartService = _FakeCartService();
    final orderService = _FakeOrderService();
    final authProvider = AuthProvider(
      authService: _FakeAuthService(
        meError: const ApiException(
          message: 'Cannot reach the server.',
        ),
      ),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    final cartProvider = CartProvider(cartService: cartService);
    final ordersProvider = OrdersProvider(orderService: orderService);
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);
    await authProvider.init();

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        cartProvider: cartProvider,
        ordersProvider: ordersProvider,
        adminProvider: adminProvider,
        categoryService: _FakeCategoryService(const []),
        productService: _FakeProductService(const []),
        cartService: cartService,
        orderService: orderService,
        adminService: adminService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not restore your session'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);

    // Stored tokens must remain intact on non-401 network errors
    expect(await storage.getRefreshToken(), 'stored-refresh');

    // Tapping Continue as guest opens CustomerShell without wiping tokens
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(await storage.getRefreshToken(), 'stored-refresh');
  });

  testWidgets('Admin session lands on AdminShell and switches to shopping',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    await storage.saveTokens(
      accessToken: 'admin-access',
      refreshToken: 'admin-refresh',
    );
    final apiClient = ApiClient(tokenStorage: storage);
    final cartService = _FakeCartService();
    final orderService = _FakeOrderService();
    final authProvider = AuthProvider(
      authService: _FakeAuthService(
        meUser: User(
          id: 1,
          fullName: 'IbnSina Admin',
          email: 'admin@ibnsina.com',
          role: 'Admin',
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      ),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    final cartProvider = CartProvider(cartService: cartService);
    final ordersProvider = OrdersProvider(orderService: orderService);
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);
    await authProvider.init();
    adminProvider.syncWithAuth(authProvider.user);

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        cartProvider: cartProvider,
        ordersProvider: ordersProvider,
        adminProvider: adminProvider,
        categoryService: _FakeCategoryService(const []),
        productService: _FakeProductService(const []),
        cartService: cartService,
        orderService: orderService,
        adminService: adminService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('IbnSina Admin'), findsOneWidget);
    expect(find.text('EGP 1250.50'), findsOneWidget);

    await tester.tap(find.text('Switch to shopping'));
    await tester.pumpAndSettle();
    expect(find.text('Back to admin'), findsOneWidget);
  });

  testWidgets(
      'Empty Cart quick-jump clears search, selects category, and avoids duplicate category fetches',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    await storage.saveTokens(
      accessToken: 'user-access',
      refreshToken: 'user-refresh',
    );
    final apiClient = ApiClient(tokenStorage: storage);
    final cartService = _FakeCartService();
    final orderService = _FakeOrderService();
    final authProvider = AuthProvider(
      authService: _FakeAuthService(
        meUser: User(
          id: 7,
          fullName: 'Mariam Hassan',
          email: 'mariam@example.com',
          role: 'User',
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      ),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    final cartProvider = CartProvider(cartService: cartService);
    final ordersProvider = OrdersProvider(orderService: orderService);
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);
    await authProvider.init();
    cartProvider.syncWithAuth(authProvider.user);
    ordersProvider.syncWithAuth(authProvider.user);
    adminProvider.syncWithAuth(authProvider.user);

    final categoryService = _FakeCategoryService(const [
      Category(id: 1, name: 'Pain Relief'),
      Category(id: 2, name: 'Skin Care'),
    ]);
    final productService = _FakeProductService(const [
      Product(
        id: 1,
        name: 'Panadol 500mg',
        price: 38,
        stock: 20,
        category: 'Pain Relief',
        categoryId: 1,
        stockStatus: 'InStock',
      ),
      Product(
        id: 2,
        name: 'Nivea Soft Cream',
        price: 79,
        stock: 15,
        category: 'Skin Care',
        categoryId: 2,
        stockStatus: 'InStock',
      ),
    ]);

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        cartProvider: cartProvider,
        ordersProvider: ordersProvider,
        adminProvider: adminProvider,
        categoryService: categoryService,
        productService: productService,
        cartService: cartService,
        orderService: orderService,
        adminService: adminService,
      ),
    );
    await tester.pumpAndSettle();

    // Categories loaded once in CustomerShell, shared with both Home and Cart.
    expect(categoryService.getAllCalls, 1);

    // Type an active search on Home
    await tester.enterText(find.byType(TextField), 'Panadol');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(productService.lastSearch, 'Panadol');

    // Switch to Cart tab -> sees upgraded Empty Cart + quick-jump category chips
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Browse by category'), findsOneWidget);

    // Tap Skin Care chip inside Empty Cart -> switches to Home, clears search, filters category 2
    await tester.tap(find.text('Skin Care').last);
    await tester.pumpAndSettle();

    expect(productService.lastSearch, isNull);
    expect(productService.lastCategoryId, 2);
    expect(find.text('Nivea Soft Cream'), findsOneWidget);
    expect(categoryService.getAllCalls, 1);
  });

  testWidgets('Android back on non-Home tab returns to Home tab',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    final apiClient = ApiClient(tokenStorage: storage);
    final cartService = _FakeCartService();
    final orderService = _FakeOrderService();
    final authProvider = AuthProvider(
      authService: _FakeAuthService(),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    final cartProvider = CartProvider(cartService: cartService);
    final ordersProvider = OrdersProvider(orderService: orderService);
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);
    await authProvider.init();

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        cartProvider: cartProvider,
        ordersProvider: ordersProvider,
        adminProvider: adminProvider,
        categoryService: _FakeCategoryService(const []),
        productService: _FakeProductService(const []),
        cartService: cartService,
        orderService: orderService,
        adminService: adminService,
      ),
    );
    await tester.pumpAndSettle();

    // Go to Orders tab
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to view your orders'), findsOneWidget);

    // Simulate Android back / swipe-back -> returns to Home instead of exiting
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Search products'), findsOneWidget);
  });

  test('detectCardBrand identifies Visa and Mastercard prefixes accurately', () {
    expect(detectCardBrand(''), CardBrand.unknown);
    expect(detectCardBrand('4'), CardBrand.visa);
    expect(detectCardBrand('4242 4242 4242 4242'), CardBrand.visa);

    expect(detectCardBrand('51'), CardBrand.mastercard);
    expect(detectCardBrand('5500 0000 0000 0004'), CardBrand.mastercard);
    expect(detectCardBrand('5012'), CardBrand.unknown);
    expect(detectCardBrand('5612'), CardBrand.unknown);

    expect(detectCardBrand('2221'), CardBrand.mastercard);
    expect(detectCardBrand('2500 1234 5678 9012'), CardBrand.mastercard);
    expect(detectCardBrand('2720'), CardBrand.mastercard);
    expect(detectCardBrand('2220'), CardBrand.unknown);
    expect(detectCardBrand('2721'), CardBrand.unknown);
  });

  test('Card and phone input formatters enforce length caps cleanly', () {
    final cardFormatter = CardNumberInputFormatter();
    final cardFormatted = cardFormatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '42424242424242429999'),
    );
    // Strictly capped at 16 digits grouped in 4s (19 chars including 3 spaces)
    expect(cardFormatted.text, '4242 4242 4242 4242');

    final expiryFormatter = CardExpiryInputFormatter();
    final expiryFormatted = expiryFormatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '122899'),
    );
    expect(expiryFormatted.text, '12/28');

    final phoneFormatter = PhoneInputFormatter();
    final phoneFormatted = phoneFormatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '010123456789999'),
    );
    expect(phoneFormatted.text, '01012345678');
    expect(phoneFormatted.text.length, 11);
  });

  testWidgets(
      'CheckoutScreen replaces itself with OrderDetailScreen so back skips Checkout',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    await storage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final apiClient = ApiClient(tokenStorage: storage);

    final createdOrder = OrderDetail(
      id: 99,
      orderNumber: 'ORD-20261222-ABC123',
      orderDate: DateTime.utc(2026, 12, 22, 10, 0),
      status: 'Pending',
      totalAmount: 38,
      shippingAddress: '12 Nile St, Maadi, Cairo',
      contactPhone: '01001234567',
      paymentMethod: PaymentMethods.cashOnDelivery,
      paymentStatus: 'Unpaid',
      items: const [
        OrderItem(
          productId: 1,
          productName: 'Panadol 500mg',
          unitPrice: 38,
          quantity: 1,
          subtotal: 38,
        ),
      ],
    );

    final fakeCartService = _FakeCartService(
      cart: const Cart(
        items: [
          CartItem(
            id: 1,
            productId: 1,
            productName: 'Panadol 500mg',
            unitPrice: 38,
            quantity: 1,
            lineTotal: 38,
            stock: 10,
            isAvailable: true,
          ),
        ],
        totalAmount: 38,
        itemCount: 1,
        canCheckout: true,
      ),
    );
    final fakeOrderService = _FakeOrderService(createdOrder: createdOrder);
    final authProvider = AuthProvider(
      authService: _FakeAuthService(
        meUser: User(
          id: 7,
          fullName: 'Mariam Hassan',
          email: 'mariam@example.com',
          role: 'User',
          createdAt: DateTime.utc(2026, 12, 1),
          phone: '01001234567',
          address: '12 Nile St, Maadi, Cairo',
        ),
      ),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    await authProvider.init();

    final cartProvider = CartProvider(cartService: fakeCartService);
    cartProvider.syncWithAuth(authProvider.user);
    final ordersProvider = OrdersProvider(orderService: fakeOrderService);
    ordersProvider.syncWithAuth(authProvider.user);

    var switchedToOrders = false;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
          ChangeNotifierProvider<OrdersProvider>.value(value: ordersProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => CheckoutScreen(
                          orderService: fakeOrderService,
                          cartService: fakeCartService,
                          onOrderCreated: () => switchedToOrders = true,
                        ),
                      ),
                    );
                  },
                  child: const Text('Root Cart Host'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open Checkout from root host
    await tester.tap(find.text('Root Cart Host'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout'), findsOneWidget);

    // Place Cash order -> replaces Checkout with OrderDetailScreen and switches tab
    await tester.tap(find.text('Place order'));
    await tester.pumpAndSettle();
    expect(switchedToOrders, isTrue);
    expect(find.text('Order details'), findsOneWidget);
    expect(find.text('ORD-20261222-ABC123'), findsOneWidget);

    // Pressing back returns directly to Root Cart Host (Checkout is gone)
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Root Cart Host'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('FakeCardScreen shows live Visa/Mastercard badge and caps at 16 digits',
      (tester) async {
    final fakeCartService = _FakeCartService();
    final fakeOrderService = _FakeOrderService();
    final order = OrderDetail(
      id: 50,
      orderNumber: 'ORD-20261222-CARD01',
      orderDate: DateTime.utc(2026, 12, 22),
      status: 'Pending',
      totalAmount: 100,
      shippingAddress: '12 Nile St, Cairo',
      paymentMethod: PaymentMethods.card,
      paymentStatus: 'Unpaid',
      items: const [],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<OrdersProvider>(
        create: (_) => OrdersProvider(orderService: fakeOrderService),
        child: MaterialApp(
          home: FakeCardScreen(
            order: order,
            orderService: fakeOrderService,
            cartService: fakeCartService,
            openedFromCheckout: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Card number field is the second TextFormField
    final cardNumberField = find.byType(TextFormField).at(1);

    await tester.enterText(cardNumberField, '4242424242424242999');
    await tester.pumpAndSettle();
    final cardEditable = tester.widget<EditableText>(
      find.descendant(
        of: cardNumberField,
        matching: find.byType(EditableText),
      ),
    );
    final visaFinder = find.byKey(const ValueKey(CardBrand.visa));
    expect(find.text('VISA'), findsOneWidget);
    expect(visaFinder, findsOneWidget);
    expect(cardEditable.controller.text, '4242 4242 4242 4242');

    // Assert VISA badge renders at compact size and never stretches across the text field.
    final fieldWidth = tester.getSize(cardNumberField).width;
    final visaSize = tester.getSize(visaFinder);
    expect(visaSize.width, lessThanOrEqualTo(48));
    expect(visaSize.width, lessThan(fieldWidth / 3));

    await tester.enterText(cardNumberField, '5200123456789012');
    await tester.pumpAndSettle();
    final mcFinder = find.byKey(const ValueKey(CardBrand.mastercard));
    expect(mcFinder, findsOneWidget);
    expect(tester.getSize(mcFinder).width, lessThanOrEqualTo(48));
    expect(find.text('VISA'), findsNothing);
    expect(cardEditable.controller.text, '5200 1234 5678 9012');
  });

  test('AdminSummary, AdminOrderDetail, and AdminProduct parse Batch 3 DTOs',
      () {
    final summary = AdminSummary.fromJson({
      'pendingOrders': 3,
      'lowStockCount': 4,
      'outOfStockCount': 2,
      'totalSales': 4500.75,
      'customerCount': 18,
      'ordersByStatus': {
        'pending': 3,
        'shipped': 2,
        'delivered': 9,
        'cancelled': 1,
      },
      'recentOrders': [
        {
          'id': 20,
          'orderNumber': 'ORD-20261222-999999',
          'orderDate': '2026-12-22T10:00:00Z',
          'status': 'Pending',
          'totalAmount': 215,
          'itemCount': 2,
          'paymentMethod': 'Card',
          'paymentStatus': 'Unpaid',
          'customerName': 'Mariam Hassan',
          'customerEmail': 'mariam@example.com',
          'customerPhone': '01012345678',
        },
      ],
    });

    expect(summary.totalSales, 4500.75);
    expect(summary.ordersByStatus.delivered, 9);
    expect(summary.recentOrders.single.customerName, 'Mariam Hassan');

    final unpaidCardOrder = AdminOrderDetail.fromJson({
      'id': 20,
      'orderNumber': 'ORD-20261222-999999',
      'orderDate': '2026-12-22T10:00:00Z',
      'status': 'Pending',
      'totalAmount': 215,
      'shippingAddress': '12 Nile St, Cairo',
      'contactPhone': '01012345678',
      'paymentMethod': 'Card',
      'paymentStatus': 'Unpaid',
      'paymentReference': null,
      'customerName': 'Mariam Hassan',
      'customerEmail': 'mariam@example.com',
      'customerPhone': '01012345678',
      'items': const [],
    });

    expect(unpaidCardOrder.isBlockedFromShipping, isTrue);
    expect(unpaidCardOrder.nextStatus, 'Shipped');

    // Discounted AdminProduct: regularPrice comes from originalPrice, discountPrice from price
    final discounted = AdminProduct.fromJson({
      'id': 1,
      'name': 'Centrum',
      'description': 'Daily vitamins',
      'price': 172,
      'originalPrice': 215,
      'discountPercent': 20,
      'stock': 8,
      'category': 'Vitamins',
      'categoryId': 2,
      'imageUrl': null,
      'stockStatus': 'Low',
      'isActive': true,
    });
    expect(discounted.regularPrice, 215);
    expect(discounted.discountPrice, 172);

    // Non-discounted AdminProduct: regularPrice comes from price, discountPrice is null
    final regular = AdminProduct.fromJson({
      'id': 2,
      'name': 'Panadol',
      'description': null,
      'price': 38,
      'originalPrice': null,
      'discountPercent': null,
      'stock': 30,
      'category': 'Pain Relief',
      'categoryId': 1,
      'imageUrl': null,
      'stockStatus': 'InStock',
      'isActive': false,
    });
    expect(regular.regularPrice, 38);
    expect(regular.discountPrice, isNull);
    expect(regular.isActive, isFalse);
  });

  test('AdminProvider never fetches for non-admin users and clears on logout',
      () async {
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);

    final customer = User(
      id: 9,
      fullName: 'Regular Customer',
      email: 'user@example.com',
      role: 'User',
      createdAt: DateTime.utc(2026, 12, 1),
    );
    adminProvider.syncWithAuth(customer);
    await Future<void>.delayed(Duration.zero);
    expect(adminService.getSummaryCalls, 0);
    expect(adminProvider.summary, isNull);

    final admin = User(
      id: 1,
      fullName: 'IbnSina Admin',
      email: 'admin@ibnsina.com',
      role: 'Admin',
      createdAt: DateTime.utc(2026, 12, 1),
    );
    adminProvider.syncWithAuth(admin);
    adminProvider.syncWithAuth(admin);
    await Future<void>.delayed(Duration.zero);
    expect(adminService.getSummaryCalls, 1);
    expect(adminProvider.summary, isNotNull);

    adminProvider.syncWithAuth(null);
    expect(adminProvider.summary, isNull);
  });

  testWidgets(
      'AdminProductFormScreen prefills regular/discount prices and sends null when cleared',
      (tester) async {
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);
    const existing = AdminProduct(
      id: 5,
      name: 'Centrum Adults',
      description: 'Daily vitamins',
      price: 172,
      originalPrice: 215,
      discountPercent: 20,
      stock: 10,
      category: 'Vitamins',
      categoryId: 2,
      stockStatus: 'Low',
      isActive: true,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AdminProvider>.value(
        value: adminProvider,
        child: MaterialApp(
          home: AdminProductFormScreen(
            adminService: adminService,
            categories: const [
              Category(id: 1, name: 'Pain Relief'),
              Category(id: 2, name: 'Vitamins'),
            ],
            existingProduct: existing,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Prefills regular price (215) and discount price (172) from AdminProductDto
    expect(find.text('215'), findsOneWidget);
    expect(find.text('172'), findsOneWidget);

    // Clear the discount price field and save -> sends discountPrice: null (never 0)
    final discountField = find.byType(TextFormField).at(3);
    await tester.enterText(discountField, '');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(adminService.lastUpdatedRegularPrice, 215);
    expect(adminService.lastUpdatedDiscountPrice, isNull);
  });

  testWidgets(
      'AdminProductsTab hides bottom loading spinner when all items are loaded',
      (tester) async {
    const items = [
      AdminProduct(
        id: 1,
        name: 'Panadol 500mg',
        price: 38,
        stock: 25,
        category: 'Pain Relief',
        categoryId: 1,
        stockStatus: 'InStock',
        isActive: true,
      ),
      AdminProduct(
        id: 2,
        name: 'Centrum Adults',
        price: 172,
        originalPrice: 215,
        discountPercent: 20,
        stock: 8,
        category: 'Vitamins',
        categoryId: 2,
        stockStatus: 'Low',
        isActive: true,
      ),
    ];
    final adminService = _FakeAdminService(
      products: items,
      productsTotal: items.length,
    );
    final categoryService = _FakeCategoryService(const [
      Category(id: 1, name: 'Pain Relief'),
      Category(id: 2, name: 'Vitamins'),
    ]);
    final adminProvider = AdminProvider(adminService: adminService);

    await tester.pumpWidget(
      ChangeNotifierProvider<AdminProvider>.value(
        value: adminProvider,
        child: MaterialApp(
          home: Scaffold(
            body: AdminProductsTab(
              adminService: adminService,
              categoryService: categoryService,
              categories: categoryService.items,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Panadol 500mg'), findsOneWidget);
    expect(find.text('Centrum Adults'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Dragging past the bottom must not trigger an extra page load or spinner.
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(adminService.getProductsCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
      'AdminCategoriesScreen handles duplicate-name 409, non-empty delete 409, and live sync',
      (tester) async {
    final categoryService = _FakeCategoryService(const [
      Category(id: 1, name: 'Pain Relief', description: 'Tablets and syrups'),
    ]);
    final adminService = _FakeAdminService(
      categoryStore: categoryService.items,
      createCategoryError: const ApiException(
        statusCode: 409,
        message: 'A category with this name already exists.',
      ),
      deleteCategoryError: const ApiException(
        statusCode: 409,
        message: 'This category still has products. Move or remove them first.',
      ),
    );
    final adminProvider = AdminProvider(adminService: adminService);
    var syncCalls = 0;

    await tester.pumpWidget(
      ChangeNotifierProvider<AdminProvider>.value(
        value: adminProvider,
        child: MaterialApp(
          home: AdminCategoriesScreen(
            adminService: adminService,
            categoryService: categoryService,
            onCategoriesChanged: () => syncCalls++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pain Relief'), findsOneWidget);
    expect(find.text('Tablets and syrups'), findsOneWidget);

    // 1. Add duplicate category -> shows inline 409 Conflict error
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Pain Relief');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(
      find.text('A category with this name already exists.'),
      findsOneWidget,
    );

    // Clear the error and create a unique category -> updates list & notifies parent
    adminService.createCategoryError = null;
    await tester.enterText(find.byType(TextFormField).first, 'First Aid');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('First Aid'), findsOneWidget);
    expect(syncCalls, 1);

    // 2. Rename category -> updates list, notifies parent, and bumps AdminProvider.productsVersion
    final initialVersion = adminProvider.productsVersion;
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Pain & Fever Relief',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Pain & Fever Relief'), findsOneWidget);
    expect(syncCalls, 2);
    expect(adminProvider.productsVersion, initialVersion + 1);

    // 3. Delete category that still has products -> shows inline 409 Conflict message
    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(
      find.text('This category still has products. Move or remove them first.'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Unified Auth screen switches Sign In / Sign Up tabs, shows updated hints, and clears stale errors',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    final apiClient = ApiClient(tokenStorage: storage);
    final authService = _FakeAuthService(
      loginError: const ApiException(
        statusCode: 401,
        message: 'Invalid email or password.',
      ),
    );
    final authProvider = AuthProvider(
      authService: authService,
      tokenStorage: storage,
      apiClient: apiClient,
    );
    await authProvider.init();

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: const MaterialApp(
          home: LoginScreen(fromOnboarding: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Default Sign In tab shows updated email hint and Sign In CTA
    expect(find.text('Enter your email'), findsOneWidget);
    expect(
      find.text('Sign in to manage your cart and orders'),
      findsOneWidget,
    );
    expect(find.widgetWithText(AppButton, 'Sign In'), findsOneWidget);

    // Trigger an inline API error on Sign In
    await tester.enterText(
      find.byType(TextFormField).first,
      'customer@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'WrongPass1!');
    await tester.tap(find.widgetWithText(AppButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password.'), findsOneWidget);

    // Switching to Sign Up tab clears the stale error and displays updated Sign Up hints
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password.'), findsNothing);
    expect(
      find.text('Create an account to shop and track orders'),
      findsOneWidget,
    );
    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your phone number'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Create account'), findsOneWidget);
  });

  testWidgets(
      'Skip and browse products from Cart or Profile switches CustomerShell to Home while Back stays put',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    final apiClient = ApiClient(tokenStorage: storage);
    final cartService = _FakeCartService();
    final orderService = _FakeOrderService();
    final authProvider = AuthProvider(
      authService: _FakeAuthService(),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    final cartProvider = CartProvider(cartService: cartService);
    final ordersProvider = OrdersProvider(orderService: orderService);
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);
    await authProvider.init();

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        cartProvider: cartProvider,
        ordersProvider: ordersProvider,
        adminProvider: adminProvider,
        categoryService: _FakeCategoryService(const []),
        productService: _FakeProductService(const []),
        cartService: cartService,
        orderService: orderService,
        adminService: adminService,
      ),
    );
    await tester.pumpAndSettle();

    // 1. Go to Profile tab -> open Auth -> tap Back -> stays on Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to your account'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Skip and browse products'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to your account'), findsOneWidget);

    // 2. Go to Cart tab -> open Auth -> tap Skip and browse products -> switches to Home (tab 0)
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to view your cart'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Skip and browse products'));
    await tester.tap(find.text('Skip and browse products'));
    await tester.pumpAndSettle();

    expect(find.text('Search products'), findsOneWidget);
  });

  testWidgets('Guest quick-add auto-adds item after both Sign In and Sign Up',
      (tester) async {
    Future<void> verifyQuickAdd({required bool useSignUp}) async {
      SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
      final storage = _InMemoryTokenStorage();
      final apiClient = ApiClient(tokenStorage: storage);
      final cartService = _FakeCartService();
      final orderService = _FakeOrderService();
      final authProvider = AuthProvider(
        authService: _FakeAuthService(),
        tokenStorage: storage,
        apiClient: apiClient,
      );
      final cartProvider = CartProvider(cartService: cartService);
      final ordersProvider = OrdersProvider(orderService: orderService);
      final adminService = _FakeAdminService();
      final adminProvider = AdminProvider(adminService: adminService);
      await authProvider.init();

      await tester.pumpWidget(
        IbnSinaApp(
          key: ValueKey('quick_add_$useSignUp'),
          authProvider: authProvider,
          cartProvider: cartProvider,
          ordersProvider: ordersProvider,
          adminProvider: adminProvider,
          categoryService: _FakeCategoryService(const []),
          productService: _FakeProductService(const [
            Product(
              id: 42,
              name: 'Panadol 500mg',
              price: 38,
              stock: 20,
              category: 'Pain Relief',
              categoryId: 1,
              stockStatus: 'InStock',
            ),
          ]),
          cartService: cartService,
          orderService: orderService,
          adminService: adminService,
        ),
      );
      await tester.pumpAndSettle();

      // Scroll product card into view on the 800x600 test viewport, then tap '+'
      final addButton = find.byIcon(Icons.add_rounded);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -240));
      await tester.pumpAndSettle();
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      if (useSignUp) {
        await tester.tap(find.text('Sign Up'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).at(0), 'Ahmed Ali');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'ahmed@example.com',
        );
        await tester.enterText(find.byType(TextFormField).at(2), '01012345678');
        await tester.enterText(find.byType(TextFormField).at(3), 'Passw0rd!');
        final submit = find.widgetWithText(AppButton, 'Create account');
        await tester.ensureVisible(submit);
        await tester.tap(submit);
      } else {
        await tester.enterText(
          find.byType(TextFormField).at(0),
          'customer@example.com',
        );
        await tester.enterText(find.byType(TextFormField).at(1), 'Passw0rd!');
        final submit = find.widgetWithText(AppButton, 'Sign In');
        await tester.ensureVisible(submit);
        await tester.tap(submit);
      }

      await tester.pumpAndSettle();
      expect(cartService.addItemCalls, 1);
      expect(cartService.lastAddedProductId, 42);
    }

    await verifyQuickAdd(useSignUp: false);
    await verifyQuickAdd(useSignUp: true);
  });

  testWidgets(
      'Auth screen collapses header and pins Sign In / Create account above open keyboard without overflow',
      (tester) async {
    // Use realistic portrait phone dimensions (390x820) with a 300px simulated keyboard.
    tester.view.physicalSize = const Size(390, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    final storage = _InMemoryTokenStorage();
    final apiClient = ApiClient(tokenStorage: storage);
    final authService = _FakeAuthService(
      loginError: const ApiException(
        statusCode: 401,
        message: 'Invalid email or password.',
      ),
      registerError: const ApiException(
        statusCode: 409,
        message: 'An account with this email already exists.',
      ),
    );
    final authProvider = AuthProvider(
      authService: authService,
      tokenStorage: storage,
      apiClient: apiClient,
    );
    await authProvider.init();

    Widget buildWithKeyboard(double keyboardInset) {
      return ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(390, 820),
              viewInsets: EdgeInsets.only(bottom: keyboardInset),
            ),
            child: const LoginScreen(fromOnboarding: false),
          ),
        ),
      );
    }

    // 1. Expanded state (keyboard closed): 76px logo and visible subtitle
    await tester.pumpWidget(buildWithKeyboard(0));
    await tester.pumpAndSettle();
    expect(tester.widget<AppLogoTile>(find.byType(AppLogoTile)).size, 76);
    expect(
      find.text('Sign in to manage your cart and orders'),
      findsOneWidget,
    );

    // 2. Open keyboard (300px) on Sign In tab: header collapses to 34px logo aligned with back button
    await tester.pumpWidget(buildWithKeyboard(300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final compactLogo = tester.widget<AppLogoTile>(find.byType(AppLogoTile));
    expect(compactLogo.size, closeTo(34, 0.5));
    expect(
      find.text('Sign in to manage your cart and orders'),
      findsNothing,
    );

    final backCenterY =
        tester.getCenter(find.byIcon(Icons.arrow_back_rounded)).dy;
    final logoCenterY = tester.getCenter(find.byType(AppLogoTile)).dy;
    expect(logoCenterY, closeTo(backCenterY, 1.0));

    // Pinned Sign In CTA stays strictly above the 300px keyboard (y <= 520)
    final signInCta = find.widgetWithText(AppButton, 'Sign In');
    final signInRect = tester.getRect(signInCta);
    expect(signInRect.top, greaterThanOrEqualTo(0));
    expect(signInRect.bottom, lessThanOrEqualTo(820 - 300));

    // Trigger inline error banner while keyboard stays open -> zero overflow & CTA remains pinned
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'customer@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'WrongPass1!');
    await tester.tap(signInCta);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Invalid email or password.'), findsOneWidget);
    expect(tester.getRect(signInCta).bottom, lessThanOrEqualTo(820 - 300));

    // 3. Switch to Sign Up tab with keyboard open (300px) -> 4 fields scroll, CTA stays pinned above keyboard
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final createCta = find.widgetWithText(AppButton, 'Create account');
    final createRect = tester.getRect(createCta);
    expect(createRect.top, greaterThanOrEqualTo(0));
    expect(createRect.bottom, lessThanOrEqualTo(820 - 300));

    // Trigger inline Sign Up error while keyboard stays open -> zero overflow & CTA stays pinned
    await tester.enterText(find.byType(TextFormField).at(0), 'Ahmed Ali');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'ahmed@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '01012345678');
    await tester.enterText(find.byType(TextFormField).at(3), 'Passw0rd!');
    await tester.tap(createCta);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
    expect(tester.getRect(createCta).bottom, lessThanOrEqualTo(820 - 300));
  });

  testWidgets(
      'AdminProductFormScreen uploads picked image, blocks save while uploading, handles error, and removes cleanly',
      (tester) async {
    final uploadCompleter = Completer<String>();
    final adminService = _FakeAdminService()
      ..uploadImageHandler = (_, _) => uploadCompleter.future;
    final adminProvider = AdminProvider(adminService: adminService);

    const existing = AdminProduct(
      id: 5,
      name: 'Panadol 500mg',
      description: 'Pain relief',
      price: 38,
      stock: 20,
      category: 'Pain Relief',
      categoryId: 1,
      imageUrl: '/images/products/old.jpg',
      stockStatus: 'InStock',
      isActive: true,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AdminProvider>.value(
        value: adminProvider,
        child: MaterialApp(
          home: AdminProductFormScreen(
            adminService: adminService,
            categories: const [Category(id: 1, name: 'Pain Relief')],
            existingProduct: existing,
            imagePicker: (_) async => '/tmp/panadol_new.jpg',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Trigger Gallery pick -> shows Uploading overlay & disables Save button while in flight
    final galleryBtn = find.text('Gallery');
    await tester.ensureVisible(galleryBtn);
    await tester.tap(galleryBtn);
    await tester.pump();

    expect(find.text('Uploading image...'), findsOneWidget);
    final saveDuringUpload = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Save changes'),
    );
    expect(saveDuringUpload.onPressed, isNull);

    // Complete upload -> preview updates & Save re-enables
    uploadCompleter.complete('/images/products/new-guid.jpg');
    await tester.pumpAndSettle();

    expect(find.text('Uploading image...'), findsNothing);
    expect(adminService.lastUploadedFolder, 'products');
    expect(find.text('Remove'), findsOneWidget);

    // 2. Upload failure -> shows inline error cleanly and preserves the uploaded URL
    adminService.uploadImageHandler = (_, _) async {
      throw const ApiException(
        statusCode: 413,
        message: 'Image is too large. Please choose a file under 5 MB.',
      );
    };
    await tester.ensureVisible(find.text('Camera'));
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();

    expect(
      find.text('Image is too large. Please choose a file under 5 MB.'),
      findsOneWidget,
    );
    expect(find.text('Remove'), findsOneWidget);

    // Save now -> submits the preserved uploaded URL
    await tester.tap(find.widgetWithText(AppButton, 'Save changes'));
    await tester.pumpAndSettle();
    expect(adminService.lastUpdatedImageUrl, '/images/products/new-guid.jpg');
  });

  testWidgets(
      'AdminProductFormScreen removing image clears imageUrl to null on save',
      (tester) async {
    final adminService = _FakeAdminService();
    final adminProvider = AdminProvider(adminService: adminService);

    const existing = AdminProduct(
      id: 9,
      name: 'Centrum Adults',
      price: 215,
      stock: 10,
      category: 'Vitamins',
      categoryId: 2,
      imageUrl: '/images/products/centrum.jpg',
      stockStatus: 'Low',
      isActive: true,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AdminProvider>.value(
        value: adminProvider,
        child: MaterialApp(
          home: AdminProductFormScreen(
            adminService: adminService,
            categories: const [Category(id: 2, name: 'Vitamins')],
            existingProduct: existing,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final removeBtn = find.text('Remove');
    await tester.ensureVisible(removeBtn);
    await tester.tap(removeBtn);
    await tester.pumpAndSettle();

    expect(find.text('Remove'), findsNothing);

    await tester.tap(find.widgetWithText(AppButton, 'Save changes'));
    await tester.pumpAndSettle();
    expect(adminService.lastUpdatedImageUrl, isNull);
  });

  testWidgets(
      'HomeTab collapses banner carousel when empty and handles Category banner taps',
      (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});

    // 1. Empty banners -> carousel collapses cleanly while products still render
    final emptyStorage = _InMemoryTokenStorage();
    final emptyAuth = AuthProvider(
      authService: _FakeAuthService(),
      tokenStorage: emptyStorage,
      apiClient: ApiClient(tokenStorage: emptyStorage),
    );
    await emptyAuth.init();
    final emptyCartService = _FakeCartService();
    final emptyOrderService = _FakeOrderService();
    final emptyAdminService = _FakeAdminService();

    await tester.pumpWidget(
      IbnSinaApp(
        key: const ValueKey('home_empty_banners'),
        authProvider: emptyAuth,
        cartProvider: CartProvider(cartService: emptyCartService),
        ordersProvider: OrdersProvider(orderService: emptyOrderService),
        adminProvider: AdminProvider(adminService: emptyAdminService),
        categoryService: _FakeCategoryService(const [
          Category(id: 1, name: 'Pain Relief'),
          Category(id: 2, name: 'Skin Care'),
        ]),
        productService: _FakeProductService(
          const [
            Product(
              id: 1,
              name: 'Panadol 500mg',
              price: 38,
              stock: 20,
              category: 'Pain Relief',
              categoryId: 1,
              stockStatus: 'InStock',
            ),
          ],
          banners: const [],
        ),
        cartService: emptyCartService,
        orderService: emptyOrderService,
        adminService: emptyAdminService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsNothing);
    expect(find.text('Panadol 500mg'), findsOneWidget);

    // 2. Active Category banner -> renders title/subtitle and tapping filters to category 2
    final liveStorage = _InMemoryTokenStorage();
    final liveAuth = AuthProvider(
      authService: _FakeAuthService(),
      tokenStorage: liveStorage,
      apiClient: ApiClient(tokenStorage: liveStorage),
    );
    await liveAuth.init();
    final liveProductService = _FakeProductService(
      const [
        Product(
          id: 1,
          name: 'Panadol 500mg',
          price: 38,
          stock: 20,
          category: 'Pain Relief',
          categoryId: 1,
          stockStatus: 'InStock',
        ),
        Product(
          id: 2,
          name: 'Nivea Soft Cream',
          price: 79,
          stock: 15,
          category: 'Skin Care',
          categoryId: 2,
          stockStatus: 'InStock',
        ),
      ],
      banners: const [
        PromoBanner(
          id: 10,
          title: 'Glow Up Skin Care',
          subtitle: 'Save on daily moisturizers',
          imageUrl: '/images/banners/skincare.jpg',
          actionType: PromoBannerActionTypes.category,
          targetId: 2,
          sortOrder: 0,
          isActive: true,
        ),
      ],
    );

    await tester.pumpWidget(
      IbnSinaApp(
        key: const ValueKey('home_live_banners'),
        authProvider: liveAuth,
        cartProvider: CartProvider(cartService: emptyCartService),
        ordersProvider: OrdersProvider(orderService: emptyOrderService),
        adminProvider: AdminProvider(adminService: emptyAdminService),
        categoryService: _FakeCategoryService(const [
          Category(id: 1, name: 'Pain Relief'),
          Category(id: 2, name: 'Skin Care'),
        ]),
        productService: liveProductService,
        cartService: emptyCartService,
        orderService: emptyOrderService,
        adminService: emptyAdminService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Glow Up Skin Care'), findsOneWidget);
    expect(find.text('Save on daily moisturizers'), findsOneWidget);

    await tester.tap(find.text('Glow Up Skin Care'));
    await tester.pumpAndSettle();

    expect(liveProductService.lastCategoryId, 2);
    expect(find.text('Nivea Soft Cream'), findsOneWidget);
  });

  testWidgets(
      'AdminBannersScreen creates banner with banners upload + Category target, toggles visibility, and deletes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final banners = <PromoBanner>[];
    final adminService = _FakeAdminService(bannerStore: banners);
    final categoryService = _FakeCategoryService(const [
      Category(id: 1, name: 'Pain Relief'),
      Category(id: 2, name: 'Skin Care'),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: AdminBannersScreen(
          adminService: adminService,
          categoryService: categoryService,
          imagePicker: (_) async => '/tmp/promo.jpg',
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Empty state shown initially
    expect(find.text('No banners yet'), findsOneWidget);

    // Open Add banner form
    await tester.tap(find.text('Add banner').first);
    await tester.pumpAndSettle();

    // Pick & upload banner image -> uses folder: 'banners'
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(adminService.lastUploadedFolder, 'banners');

    // Fill Title and pick Category tap action
    await tester.enterText(find.byType(TextFormField).at(0), 'Winter Relief');
    final categoryOption = find.text('Category');
    await tester.ensureVisible(categoryOption);
    await tester.tap(categoryOption);
    await tester.pumpAndSettle();

    // Save banner
    await tester.tap(find.widgetWithText(AppButton, 'Create banner'));
    await tester.pumpAndSettle();

    expect(adminService.lastCreatedBannerActionType, 'Category');
    expect(adminService.lastCreatedBannerTargetId, 1);
    expect(find.text('Winter Relief'), findsOneWidget);
    expect(find.text('Order 0'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);

    // Toggle visibility off -> displays Hidden tag
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Hidden'), findsWidgets);

    // Delete banner -> confirms and returns to empty state
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('No banners yet'), findsOneWidget);
  });
}
