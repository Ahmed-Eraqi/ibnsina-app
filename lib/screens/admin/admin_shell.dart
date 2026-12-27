import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/category.dart';
import '../../services/admin_service.dart';
import '../../services/category_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_bottom_nav.dart';
import 'admin_dashboard_tab.dart';
import 'admin_orders_tab.dart';
import 'admin_products_tab.dart';
import 'admin_users_tab.dart';

/// 4-tab Admin shell matching the Customer shell's floating Frosted Liquid Glass
/// capsule bottom bar (Dashboard, Orders, Products, Users) and PopScope swipe-back.
class AdminShell extends StatefulWidget {
  const AdminShell({
    super.key,
    required this.adminService,
    required this.categoryService,
  });

  final AdminService adminService;
  final CategoryService categoryService;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _currentTab = 0;
  String? _selectedOrderStatus;
  List<Category> _categories = const [];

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
      // Categories are only needed for the Add/Edit product form dropdown.
    }
  }

  void _jumpToOrders(String? status) {
    setState(() {
      _selectedOrderStatus = status;
      _currentTab = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    const navItems = [
      AppBottomNavItem(
        label: 'Dashboard',
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
      ),
      AppBottomNavItem(
        label: 'Orders',
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
      ),
      AppBottomNavItem(
        label: 'Products',
        icon: Icons.inventory_2_outlined,
        activeIcon: Icons.inventory_2_rounded,
      ),
      AppBottomNavItem(
        label: 'Users',
        icon: Icons.people_outline_rounded,
        activeIcon: Icons.people_rounded,
      ),
    ];

    return PopScope(
      canPop: _currentTab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        HapticFeedback.selectionClick();
        setState(() => _currentTab = 0);
      },
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: IndexedStack(
            index: _currentTab,
            children: [
              AdminDashboardTab(
                adminService: widget.adminService,
                categoryService: widget.categoryService,
                onJumpToOrders: _jumpToOrders,
                onJumpToUsers: () => setState(() => _currentTab = 3),
              ),
              AdminOrdersTab(
                adminService: widget.adminService,
                selectedStatus: _selectedOrderStatus,
                onStatusSelected: (status) {
                  setState(() => _selectedOrderStatus = status);
                },
              ),
              AdminProductsTab(
                adminService: widget.adminService,
                categoryService: widget.categoryService,
                categories: _categories,
                onCategoriesChanged: _loadCategories,
              ),
              const AdminUsersTab(),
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
