import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ibnsina_app/core/network/api_client.dart';
import 'package:ibnsina_app/core/network/api_exception.dart';
import 'package:ibnsina_app/core/network/token_storage.dart';
import 'package:ibnsina_app/core/utils/formatters.dart';
import 'package:ibnsina_app/core/utils/validators.dart';
import 'package:ibnsina_app/main.dart';
import 'package:ibnsina_app/models/cart.dart';
import 'package:ibnsina_app/models/category.dart';
import 'package:ibnsina_app/models/paged_result.dart';
import 'package:ibnsina_app/models/product.dart';
import 'package:ibnsina_app/models/user.dart';
import 'package:ibnsina_app/providers/auth_provider.dart';
import 'package:ibnsina_app/providers/cart_provider.dart';
import 'package:ibnsina_app/services/auth_service.dart';
import 'package:ibnsina_app/services/cart_service.dart';
import 'package:ibnsina_app/services/category_service.dart';
import 'package:ibnsina_app/services/product_service.dart';
import 'package:ibnsina_app/widgets/product_card.dart';
import 'package:ibnsina_app/widgets/quantity_selector.dart';
import 'package:material_ui/material_ui.dart';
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
  _FakeCategoryService(this.items)
      : super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final List<Category> items;

  @override
  Future<List<Category>> getAll() async => items;
}

class _FakeProductService extends ProductService {
  _FakeProductService(this.items)
      : super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final List<Product> items;

  @override
  Future<PagedResult<Product>> getProducts({
    String? search,
    int? categoryId,
    int page = 1,
    int pageSize = 20,
  }) async {
    return PagedResult<Product>(
      items: items,
      total: items.length,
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

  @override
  Future<Cart> getCart() async {
    getCartCalls++;
    return _cart;
  }
}

class _FakeAuthService extends AuthService {
  _FakeAuthService({this.meError, this.meUser})
      : super(ApiClient(tokenStorage: _InMemoryTokenStorage()));

  final ApiException? meError;
  final User? meUser;

  @override
  Future<User> getMe() async {
    if (meError != null) throw meError!;
    return meUser!;
  }
}

void main() {
  setUpAll(() {
    // Prevent network font fetches during headless widget tests.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('Formatters.price uses EGP prefix and two decimals', () {
    expect(Formatters.price(38), 'EGP 38.00');
    expect(Formatters.price(215.5), 'EGP 215.50');
  });

  test('Validators match backend password and optional phone rules', () {
    expect(Validators.registerPassword('Passw0rd!'), isNull);
    expect(Validators.registerPassword('weakpass'), isNotNull);
    expect(Validators.registerPassword('NoSpecial1'), isNotNull);

    expect(Validators.optionalPhone(''), isNull);
    expect(Validators.optionalPhone('+20 100-123-4567'), isNull);
    expect(Validators.optionalPhone('1234'), isNotNull);
  });

  test('Product and Cart models parse backend DTO fields accurately', () {
    final product = Product.fromJson({
      'id': 5,
      'name': 'Panadol 500mg',
      'description': 'Paracetamol tablets',
      'price': 38,
      'stock': 10,
      'category': 'Pain Relief',
      'categoryId': 1,
      'imageUrl': '/images/products/panadol.jpg',
      'stockStatus': 'Low',
    });

    expect(product.isLowStock, isTrue);
    expect(product.isOutOfStock, isFalse);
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
          'unitPrice': 38,
          'quantity': 5,
          'lineTotal': 190,
          'imageUrl': null,
          'stock': 2,
          'isAvailable': true,
        },
        {
          'id': 2,
          'productId': 9,
          'productName': 'Hidden Item',
          'unitPrice': 50,
          'quantity': 1,
          'lineTotal': 50,
          'imageUrl': null,
          'stock': 0,
          'isAvailable': false,
        },
      ],
      'totalAmount': 190,
      'itemCount': 6,
      'canCheckout': false,
    });

    expect(cart.items.first.exceedsStock, isTrue);
    expect(cart.hasStockIssues, isTrue);
    expect(cart.hasUnavailableItems, isTrue);
    expect(cart.canCheckout, isFalse);
  });

  test('CartProvider loads once per user id and clears on logout', () async {
    final fakeCartService = _FakeCartService(
      cart: const Cart(
        items: [],
        totalAmount: 76,
        itemCount: 2,
        canCheckout: true,
      ),
    );
    final cartProvider = CartProvider(cartService: fakeCartService);
    final user = User(
      id: 42,
      fullName: 'Mariam Hassan',
      email: 'mariam@example.com',
      role: 'User',
      createdAt: DateTime.utc(2026, 12, 1),
    );

    cartProvider.syncWithAuth(user);
    // Repeated notifications for the same user id must not fire duplicate GET /api/Cart calls.
    cartProvider.syncWithAuth(user);
    await Future<void>.delayed(Duration.zero);

    expect(fakeCartService.getCartCalls, 1);
    expect(cartProvider.itemCount, 2);

    cartProvider.syncWithAuth(null);
    expect(cartProvider.itemCount, 0);
    expect(cartProvider.totalAmount, 0);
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
    final authProvider = AuthProvider(
      authService: _FakeAuthService(),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    final cartProvider = CartProvider(cartService: _FakeCartService());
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
        categoryService: categoryService,
        productService: productService,
      ),
    );
    await tester.pumpAndSettle();

    // Onboarding slide 1 appears on first launch
    expect(
      find.text('Medicines and health products, delivered'),
      findsOneWidget,
    );

    // Skip onboarding -> lands on Login
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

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
    final authProvider = AuthProvider(
      authService: _FakeAuthService(
        meError: const ApiException(
          message: 'Cannot reach the server.',
        ),
      ),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    final cartProvider = CartProvider(cartService: _FakeCartService());
    await authProvider.init();

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        cartProvider: cartProvider,
        categoryService: _FakeCategoryService(const []),
        productService: _FakeProductService(const []),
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
    final cartProvider = CartProvider(cartService: _FakeCartService());
    await authProvider.init();

    await tester.pumpWidget(
      IbnSinaApp(
        authProvider: authProvider,
        cartProvider: cartProvider,
        categoryService: _FakeCategoryService(const []),
        productService: _FakeProductService(const []),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Admin Portal'), findsOneWidget);
    expect(find.text('IbnSina Admin'), findsOneWidget);

    await tester.tap(find.text('Switch to shopping'));
    await tester.pumpAndSettle();
    expect(find.text('Back to admin'), findsOneWidget);
  });
}
