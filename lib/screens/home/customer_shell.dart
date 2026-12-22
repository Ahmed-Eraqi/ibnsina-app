import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../providers/cart_provider.dart';
import '../../services/cart_service.dart';
import '../../services/category_service.dart';
import '../../services/order_service.dart';
import '../../services/product_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_bottom_nav.dart';
import '../auth/login_screen.dart';
import '../cart/cart_tab.dart';
import '../checkout/checkout_screen.dart';
import '../orders/orders_tab.dart';
import '../profile/profile_tab.dart';
import 'home_tab.dart';

/// Main customer shell hosting the Home, Cart, Orders, and Profile tabs
/// above the floating Frosted Liquid Glass capsule bottom bar.
/// Owns shared live categories once (avoiding duplicate fetches between Home and Cart)
/// and intercepts Android back / swipe-back on non-Home tabs to return to Home.
class CustomerShell extends StatefulWidget {
  const CustomerShell({
    super.key,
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
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _currentTab = 0;
  List<Category> _categories = const [];
  int? _selectedCategoryId;
  int _clearSearchSignal = 0;
  bool _isOpeningCheckout = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final items = await widget.categoryService.getAll();
      if (!mounted) return;
      setState(() => _categories = items);
    } catch (_) {
      // Products can still load and display even if categories fail temporarily.
    }
  }

  void _jumpToCategory(Category category) {
    setState(() {
      _currentTab = 0;
      _selectedCategoryId = category.id;
      // Signal HomeTab to clear any active search text and reload with this category.
      _clearSearchSignal++;
    });
  }

  Future<void> _openLogin() async {
    final result = await Navigator.of(context).push<AuthResult>(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(fromOnboarding: false),
      ),
    );
    if (!mounted) return;
    if (result == AuthResult.browseHome) {
      setState(() => _currentTab = 0);
    }
  }

  Future<void> _openCheckout() async {
    if (_isOpeningCheckout) return;
    _isOpeningCheckout = true;
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => CheckoutScreen(
            orderService: widget.orderService,
            cartService: widget.cartService,
            onOrderCreated: () {
              if (!mounted) return;
              setState(() => _currentTab = 2);
            },
          ),
        ),
      );
    } finally {
      _isOpeningCheckout = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().itemCount;

    final navItems = [
      const AppBottomNavItem(
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      AppBottomNavItem(
        label: 'Cart',
        icon: Icons.shopping_cart_outlined,
        activeIcon: Icons.shopping_cart_rounded,
        badgeCount: cartCount,
      ),
      const AppBottomNavItem(
        label: 'Orders',
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
      ),
      const AppBottomNavItem(
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return PopScope(
      canPop: _currentTab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        HapticFeedback.selectionClick();
        setState(() => _currentTab = 0);
      },
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          // Let scrollable content glide cleanly behind the floating frosted capsule bar.
          extendBody: true,
          body: IndexedStack(
            index: _currentTab,
            children: [
              HomeTab(
                productService: widget.productService,
                categories: _categories,
                selectedCategoryId: _selectedCategoryId,
                clearSearchSignal: _clearSearchSignal,
                onCategorySelected: (categoryId) {
                  setState(() => _selectedCategoryId = categoryId);
                },
                onRefreshCategories: _loadCategories,
                onSignInTap: _openLogin,
                onAvatarTap: () => setState(() => _currentTab = 3),
              ),
              CartTab(
                quickCategories: _categories,
                onSignInTap: _openLogin,
                onBrowseProducts: () => setState(() => _currentTab = 0),
                onSelectCategory: _jumpToCategory,
                onCheckout: _openCheckout,
              ),
              OrdersTab(
                orderService: widget.orderService,
                cartService: widget.cartService,
                onSignInTap: _openLogin,
                onBrowseProducts: () => setState(() => _currentTab = 0),
              ),
              ProfileTab(onSignInTap: _openLogin),
            ],
          ),
          bottomNavigationBar: AppBottomNav(
            items: navItems,
            currentIndex: _currentTab,
            onTap: (index) => setState(() => _currentTab = index),
          ),
        ),
      ),
    );
  }
}
