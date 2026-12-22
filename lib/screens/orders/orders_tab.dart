import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/status_chip.dart';
import 'order_detail_screen.dart';

/// Orders history tab synced to OrdersProvider.
/// Displays guest sign-in prompt, loading/empty/error states, and pull-to-refresh
/// order summary cards with bottom clearance above the floating capsule nav bar.
class OrdersTab extends StatelessWidget {
  const OrdersTab({
    super.key,
    required this.orderService,
    required this.cartService,
    required this.onSignInTap,
    required this.onBrowseProducts,
  });

  final OrderService orderService;
  final CartService cartService;
  final VoidCallback onSignInTap;
  final VoidCallback onBrowseProducts;

  void _openOrderDetail(BuildContext context, OrderSummary summary) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => OrderDetailScreen(
          orderId: summary.id,
          orderService: orderService,
          cartService: cartService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final bottomPadding =
        MediaQuery.paddingOf(context).bottom + AppSpace.floatingNavClearance;

    if (!isLoggedIn) {
      return SafeArea(
        bottom: false,
        child: AppEmptyState(
          icon: Icons.receipt_long_outlined,
          accentTopIcon: Icons.local_shipping_outlined,
          accentBottomIcon: Icons.check_circle_outline_rounded,
          title: 'Sign in to view your orders',
          message:
              'Track pending deliveries, view receipts, and reorder past purchases.',
          actionLabel: 'Sign in',
          actionIcon: Icons.login_rounded,
          onAction: onSignInTap,
          bottomPadding: bottomPadding,
        ),
      );
    }

    final ordersProvider = context.watch<OrdersProvider>();
    final orders = ordersProvider.orders;

    if (ordersProvider.isLoading && orders.isEmpty) {
      return const SafeArea(
        bottom: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (ordersProvider.errorMessage != null && orders.isEmpty) {
      return SafeArea(
        bottom: false,
        child: AppEmptyState(
          icon: Icons.wifi_off_rounded,
          accentTopIcon: Icons.sync_problem_rounded,
          accentBottomIcon: Icons.refresh_rounded,
          title: 'Could not load your orders',
          message: ordersProvider.errorMessage!,
          actionLabel: 'Try again',
          actionIcon: Icons.refresh_rounded,
          onAction: () => ordersProvider.loadOrders(),
          bottomPadding: bottomPadding,
        ),
      );
    }

    if (orders.isEmpty) {
      return SafeArea(
        bottom: false,
        child: AppEmptyState(
          icon: Icons.receipt_long_outlined,
          accentTopIcon: Icons.local_shipping_outlined,
          accentBottomIcon: Icons.medication_rounded,
          title: 'No orders yet',
          message:
              'When you place an order, you can track its delivery and payment status here.',
          actionLabel: 'Browse products',
          actionIcon: Icons.storefront_outlined,
          onAction: onBrowseProducts,
          bottomPadding: bottomPadding,
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: () => ordersProvider.loadOrders(showSpinner: false),
        child: ListView.separated(
          padding: EdgeInsets.fromLTRB(
            AppSpace.l,
            AppSpace.l,
            AppSpace.l,
            bottomPadding,
          ),
          itemCount: orders.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.m),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My orders', style: AppText.title),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    orders.length == 1
                        ? '1 order'
                        : '${orders.length} orders',
                    style: AppText.caption,
                  ),
                ],
              );
            }

            final order = orders[index - 1];
            return _OrderSummaryCard(
              order: order,
              onTap: () => _openOrderDetail(context, order),
            );
          },
        ),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.order,
    required this.onTap,
  });

  final OrderSummary order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final itemsText =
        order.itemCount == 1 ? '1 item' : '${order.itemCount} items';

    return Container(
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
                  children: [
                    Expanded(
                      child: Text(
                        order.orderNumber,
                        style: AppText.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  '${Formatters.localDateTime(order.orderDate)}  •  $itemsText',
                  style: AppText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpace.m),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: AppSpace.s,
                        runSpacing: AppSpace.xs,
                        children: [
                          StatusChip.order(order.status),
                          StatusChip.payment(order.paymentStatus),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Text(
                      Formatters.price(order.totalAmount),
                      style: AppText.price,
                      maxLines: 1,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
