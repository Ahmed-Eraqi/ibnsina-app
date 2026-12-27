import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/admin_models.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_service.dart';
import '../../services/category_service.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/app_logo_tile.dart';
import '../../widgets/press_bounce.dart';
import 'admin_banners_screen.dart';
import 'admin_low_stock_screen.dart';
import 'admin_order_detail_screen.dart';
import 'admin_orders_tab.dart';

/// Admin Dashboard tab displaying GET /api/admin/summary:
/// primary gradient header (Switch to shopping + Sign out), KPI cards,
/// order status breakdown (tappable to filter Orders), and last 5 recent orders.
class AdminDashboardTab extends StatelessWidget {
  const AdminDashboardTab({
    super.key,
    required this.adminService,
    required this.categoryService,
    required this.onJumpToOrders,
    required this.onJumpToUsers,
  });

  final AdminService adminService;
  final CategoryService categoryService;
  final ValueChanged<String?> onJumpToOrders;
  final VoidCallback onJumpToUsers;

  void _openLowStock(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminLowStockScreen(adminService: adminService),
      ),
    );
  }

  void _openBanners(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminBannersScreen(
          adminService: adminService,
          categoryService: categoryService,
        ),
      ),
    );
  }

  void _openOrderDetail(BuildContext context, int orderId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AdminOrderDetailScreen(
          orderId: orderId,
          adminService: adminService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final admin = context.watch<AdminProvider>();
    final summary = admin.summary;
    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + AppSpace.floatingNavClearance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Gradient header is explicitly allowed on the Admin Dashboard.
        Container(
          decoration: const BoxDecoration(
            gradient: AppGradients.primary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(AppRadius.large),
              bottomRight: Radius.circular(AppRadius.large),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.l,
                AppSpace.m,
                AppSpace.l,
                AppSpace.l,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const AppLogoTile(),
                      const SizedBox(width: AppSpace.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin Dashboard',
                              style: AppText.caption.copyWith(
                                color: AppColors.surface,
                              ),
                            ),
                            Text(
                              auth.user?.fullName ?? 'Administrator',
                              style: AppText.title.copyWith(
                                color: AppColors.surface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: auth.logout,
                        tooltip: 'Sign out',
                        constraints: const BoxConstraints(
                          minWidth: AppSpace.touchTarget,
                          minHeight: AppSpace.touchTarget,
                        ),
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.m),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: PressBounce(
                      child: Material(
                        color: AppColors.surface,
                        borderRadius: AppRadius.fullBorder,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            auth.switchToShopping();
                          },
                          borderRadius: AppRadius.fullBorder,
                          child: const SizedBox(
                            height: AppSpace.touchTarget,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpace.l,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.storefront_outlined,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  SizedBox(width: AppSpace.s),
                                  _HeaderActionLabel('Switch to shopping'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: _buildBody(context, admin, summary, bottomPadding),
        ),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    AdminProvider admin,
    AdminSummary? summary,
    double bottomPadding,
  ) {
    if (admin.isLoadingSummary && summary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (admin.summaryError != null && summary == null) {
      return AppEmptyState(
        icon: Icons.wifi_off_rounded,
        accentTopIcon: Icons.sync_problem_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'Could not load dashboard',
        message: admin.summaryError!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh_rounded,
        onAction: () => admin.loadSummary(),
        bottomPadding: bottomPadding,
      );
    }

    if (summary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => admin.loadSummary(showSpinner: false),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.l,
          AppSpace.l,
          bottomPadding,
        ),
        children: [
          // Hero KPI: Total Sales (Delivered orders only)
          Container(
            padding: const EdgeInsets.all(AppSpace.l),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.largeBorder,
              border: Border.all(color: AppColors.surface, width: 1.5),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                Container(
                  width: AppSpace.touchTarget,
                  height: AppSpace.touchTarget,
                  decoration: const BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: AppRadius.mediumBorder,
                  ),
                  child: const Icon(
                    Icons.payments_outlined,
                    color: AppColors.successText,
                  ),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total sales', style: AppText.label),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        Formatters.price(summary.totalSales),
                        style: AppText.display.copyWith(
                          color: AppColors.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Delivered orders only',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.m),

          // 2x2 KPI tiles
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  icon: Icons.pending_actions_rounded,
                  iconBg: AppColors.pendingBg,
                  iconColor: AppColors.pendingText,
                  label: 'Pending orders',
                  value: '${summary.pendingOrders}',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onJumpToOrders('Pending');
                  },
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: _KpiTile(
                  icon: Icons.people_outline_rounded,
                  iconBg: AppColors.infoBg,
                  iconColor: AppColors.infoText,
                  label: 'Customers',
                  value: '${summary.customerCount}',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onJumpToUsers();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.m),
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  icon: Icons.inventory_2_outlined,
                  iconBg: AppColors.lowBg,
                  iconColor: AppColors.lowText,
                  label: 'Low stock',
                  value: '${summary.lowStockCount}',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _openLowStock(context);
                  },
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: _KpiTile(
                  icon: Icons.remove_shopping_cart_outlined,
                  iconBg: AppColors.mutedBg,
                  iconColor: AppColors.mutedText,
                  label: 'Out of stock',
                  value: '${summary.outOfStockCount}',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _openLowStock(context);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.m),

          // Quick action: Manage Home Banners
          PressBounce(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.mediumBorder,
                border: Border.all(color: AppColors.surface, width: 1.5),
                boxShadow: AppShadows.card,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: AppRadius.mediumBorder,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _openBanners(context);
                  },
                  borderRadius: AppRadius.mediumBorder,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.l),
                    child: Row(
                      children: [
                        Container(
                          width: AppSpace.touchTarget,
                          height: AppSpace.touchTarget,
                          decoration: const BoxDecoration(
                            color: AppColors.accentBg,
                            borderRadius: AppRadius.mediumBorder,
                          ),
                          child: const Icon(
                            Icons.view_carousel_outlined,
                            color: AppColors.accentText,
                          ),
                        ),
                        const SizedBox(width: AppSpace.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Home banners', style: AppText.bodyStrong),
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                'Manage carousel images, order, and tap actions',
                                style: AppText.caption,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xl),

          // Orders by status breakdown
          Text('Orders by status', style: AppText.heading),
          const SizedBox(height: AppSpace.m),
          Container(
            padding: const EdgeInsets.all(AppSpace.m),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.largeBorder,
              border: Border.all(color: AppColors.surface, width: 1.5),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatusCountChip(
                        label: 'Pending',
                        count: summary.ordersByStatus.pending,
                        bg: AppColors.pendingBg,
                        fg: AppColors.pendingText,
                        onTap: () => onJumpToOrders('Pending'),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: _StatusCountChip(
                        label: 'Shipped',
                        count: summary.ordersByStatus.shipped,
                        bg: AppColors.infoBg,
                        fg: AppColors.infoText,
                        onTap: () => onJumpToOrders('Shipped'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s),
                Row(
                  children: [
                    Expanded(
                      child: _StatusCountChip(
                        label: 'Delivered',
                        count: summary.ordersByStatus.delivered,
                        bg: AppColors.successBg,
                        fg: AppColors.successText,
                        onTap: () => onJumpToOrders('Delivered'),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: _StatusCountChip(
                        label: 'Cancelled',
                        count: summary.ordersByStatus.cancelled,
                        bg: AppColors.mutedBg,
                        fg: AppColors.mutedText,
                        onTap: () => onJumpToOrders('Cancelled'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),

          // Recent orders (last 5)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent orders', style: AppText.heading),
              TextButton(
                onPressed: () => onJumpToOrders(null),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    AppSpace.touchTarget,
                    AppSpace.touchTarget,
                  ),
                ),
                child: Text(
                  'View all',
                  style: AppText.label.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s),
          if (summary.recentOrders.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpace.l),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.mediumBorder,
                boxShadow: AppShadows.card,
              ),
              child: Text(
                'No orders have been placed yet.',
                style: AppText.body.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            )
          else
            for (final order in summary.recentOrders) ...[
              AdminOrderSummaryCard(
                order: order,
                onTap: () => _openOrderDetail(context, order.id),
              ),
              const SizedBox(height: AppSpace.m),
            ],
        ],
      ),
    );
  }
}

class _HeaderActionLabel extends StatelessWidget {
  const _HeaderActionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppText.label.copyWith(color: AppColors.primary),
      maxLines: 1,
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressBounce(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mediumBorder,
          border: Border.all(color: AppColors.surface, width: 1.5),
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.mediumBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.mediumBorder,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: AppRadius.mediumBorder,
                        ),
                        child: Icon(icon, color: iconColor, size: 22),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.m),
                  Text(
                    value,
                    style: AppText.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    label,
                    style: AppText.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusCountChip extends StatelessWidget {
  const _StatusCountChip({
    required this.label,
    required this.count,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressBounce(
      child: Material(
        color: bg,
        borderRadius: AppRadius.mediumBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          borderRadius: AppRadius.mediumBorder,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpace.touchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.m,
                vertical: AppSpace.s,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: AppText.label.copyWith(color: fg)),
                  Text(
                    '$count',
                    style: AppText.heading.copyWith(color: fg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
