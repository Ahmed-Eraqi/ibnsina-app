import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/network/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/orders_provider.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/customer_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/category_service.dart';
import 'services/order_service.dart';
import 'services/product_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock the app to portrait mode per the project specification.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Draw edge-to-edge behind transparent system bars so AppBackground fills the display.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage: tokenStorage);
  final authService = AuthService(apiClient);
  final categoryService = CategoryService(apiClient);
  final productService = ProductService(apiClient);
  final cartService = CartService(apiClient);
  final orderService = OrderService(apiClient);

  final authProvider = AuthProvider(
    authService: authService,
    tokenStorage: tokenStorage,
    apiClient: apiClient,
  );
  final cartProvider = CartProvider(cartService: cartService);
  final ordersProvider = OrdersProvider(orderService: orderService);

  // Sync cart and orders cleanly once per logged-in user id, and clear on logout/session expiry.
  authProvider.addListener(() {
    final user = authProvider.user;
    cartProvider.syncWithAuth(user);
    ordersProvider.syncWithAuth(user);
  });

  authProvider.init();

  runApp(
    IbnSinaApp(
      authProvider: authProvider,
      cartProvider: cartProvider,
      ordersProvider: ordersProvider,
      categoryService: categoryService,
      productService: productService,
      cartService: cartService,
      orderService: orderService,
    ),
  );
}

class IbnSinaApp extends StatelessWidget {
  const IbnSinaApp({
    super.key,
    required this.authProvider,
    required this.cartProvider,
    required this.ordersProvider,
    required this.categoryService,
    required this.productService,
    required this.cartService,
    required this.orderService,
  });

  final AuthProvider authProvider;
  final CartProvider cartProvider;
  final OrdersProvider ordersProvider;
  final CategoryService categoryService;
  final ProductService productService;
  final CartService cartService;
  final OrderService orderService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
        ChangeNotifierProvider<OrdersProvider>.value(value: ordersProvider),
      ],
      child: MaterialApp(
        title: 'IbnSina Pharma',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        scrollBehavior: const AppScrollBehavior(),
        home: _AppRoot(
          categoryService: categoryService,
          productService: productService,
          cartService: cartService,
          orderService: orderService,
        ),
      ),
    );
  }
}

/// Picks the active root experience based on onboarding state, startup restore, and role.
class _AppRoot extends StatelessWidget {
  const _AppRoot({
    required this.categoryService,
    required this.productService,
    required this.cartService,
    required this.orderService,
  });

  final CategoryService categoryService;
  final ProductService productService;
  final CartService cartService;
  final OrderService orderService;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final Widget screen;
    if (auth.isInitializing || auth.startupError != null) {
      screen = SplashScreen(
        key: const ValueKey('root_splash'),
        errorMessage: auth.startupError,
        onRetry: auth.init,
        onContinueAsGuest: auth.continueAsGuestAfterStartupError,
      );
    } else if (!auth.hasSeenOnboarding) {
      screen = const OnboardingScreen(key: ValueKey('root_onboarding'));
    } else if (auth.showLoginAfterOnboarding) {
      screen = const LoginScreen(
        key: ValueKey('root_login'),
        fromOnboarding: true,
      );
    } else if (auth.inAdminView) {
      screen = const AdminShell(key: ValueKey('root_admin'));
    } else {
      screen = CustomerShell(
        key: const ValueKey('root_customer'),
        categoryService: categoryService,
        productService: productService,
        cartService: cartService,
        orderService: orderService,
      );
    }

    // Smooth cross-fade out of SplashScreen into Onboarding or Home.
    return AnimatedSwitcher(
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: screen,
    );
  }
}
