import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/network/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/customer_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/category_service.dart';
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

  final authProvider = AuthProvider(
    authService: authService,
    tokenStorage: tokenStorage,
    apiClient: apiClient,
  );
  final cartProvider = CartProvider(cartService: cartService);

  // Sync cart cleanly once per logged-in user id, and clear on logout/session expiry.
  authProvider.addListener(() {
    cartProvider.syncWithAuth(authProvider.user);
  });

  authProvider.init();

  runApp(
    IbnSinaApp(
      authProvider: authProvider,
      cartProvider: cartProvider,
      categoryService: categoryService,
      productService: productService,
    ),
  );
}

class IbnSinaApp extends StatelessWidget {
  const IbnSinaApp({
    super.key,
    required this.authProvider,
    required this.cartProvider,
    required this.categoryService,
    required this.productService,
  });

  final AuthProvider authProvider;
  final CartProvider cartProvider;
  final CategoryService categoryService;
  final ProductService productService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
      ],
      child: MaterialApp(
        title: 'IbnSina Pharma',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        scrollBehavior: const AppScrollBehavior(),
        home: _AppRoot(
          categoryService: categoryService,
          productService: productService,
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
  });

  final CategoryService categoryService;
  final ProductService productService;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing || auth.startupError != null) {
      return SplashScreen(
        errorMessage: auth.startupError,
        onRetry: auth.init,
        onContinueAsGuest: auth.continueAsGuestAfterStartupError,
      );
    }

    if (!auth.hasSeenOnboarding) {
      return const OnboardingScreen();
    }

    if (auth.showLoginAfterOnboarding) {
      return const LoginScreen(fromOnboarding: true);
    }

    if (auth.inAdminView) {
      return const AdminShell();
    }

    return CustomerShell(
      categoryService: categoryService,
      productService: productService,
    );
  }
}
