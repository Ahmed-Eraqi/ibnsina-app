import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/cart.dart';
import '../../models/category.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/discount_badge.dart';
import '../../widgets/product_image.dart';
import '../../widgets/quantity_selector.dart';

/// Cart tab connected to CartProvider.
/// Handles guest prompt, loading/empty/error states, quantity steppers,
/// discounted prices & savings, unavailable/stock-dropped warnings,
/// clear cart confirmation, and Checkout navigation.
class CartTab extends StatelessWidget {
  const CartTab({
    super.key,
    required this.quickCategories,
    required this.onSignInTap,
    required this.onBrowseProducts,
    required this.onSelectCategory,
    required this.onCheckout,
  });

  final List<Category> quickCategories;
  final VoidCallback onSignInTap;
  final VoidCallback onBrowseProducts;
  final ValueChanged<Category> onSelectCategory;
  final VoidCallback onCheckout;

  Future<void> _updateQuantity(
    BuildContext context,
    CartItem item,
    int nextQuantity,
  ) async {
    try {
      await context.read<CartProvider>().updateQuantity(
            cartItemId: item.id,
            quantity: nextQuantity,
          );
    } on ApiException catch (error) {
      if (!context.mounted) return;
      _showSnackBar(context, error.message);
    } catch (_) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Could not update quantity. Please try again.');
    }
  }

  Future<void> _removeItem(BuildContext context, CartItem item) async {
    try {
      await context.read<CartProvider>().removeItem(item.id);
      if (!context.mounted) return;
      _showSnackBar(context, 'Removed from cart');
    } on ApiException catch (error) {
      if (!context.mounted) return;
      _showSnackBar(context, error.message);
    } catch (_) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Could not remove item. Please try again.');
    }
  }

  Future<void> _confirmClearCart(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.largeBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Clear your cart?', style: AppText.heading),
                const SizedBox(height: AppSpace.s),
                Text(
                  'All items currently in your cart will be removed.',
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpace.l),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Keep items',
                        variant: AppButtonVariant.secondary,
                        small: true,
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: AppButton(
                        label: 'Clear cart',
                        variant: AppButtonVariant.danger,
                        small: true,
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<CartProvider>().clearCart();
      if (!context.mounted) return;
      _showSnackBar(context, 'Cart cleared');
    } on ApiException catch (error) {
      if (!context.mounted) return;
      _showSnackBar(context, error.message);
    } catch (_) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Could not clear cart. Please try again.');
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
          icon: Icons.shopping_cart_outlined,
          accentTopIcon: Icons.medication_rounded,
          accentBottomIcon: Icons.local_pharmacy_outlined,
          title: 'Sign in to view your cart',
          message:
              'Browse products freely and sign in whenever you are ready to order.',
          actionLabel: 'Sign in',
          actionIcon: Icons.login_rounded,
          onAction: onSignInTap,
          bottomPadding: bottomPadding,
        ),
      );
    }

    final cartProvider = context.watch<CartProvider>();
    final cart = cartProvider.cart;

    if (cartProvider.isLoading && cart.isEmpty) {
      return const SafeArea(
        bottom: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (cartProvider.errorMessage != null && cart.isEmpty) {
      return SafeArea(
        bottom: false,
        child: AppEmptyState(
          icon: Icons.wifi_off_rounded,
          accentTopIcon: Icons.sync_problem_rounded,
          accentBottomIcon: Icons.refresh_rounded,
          title: 'Could not load your cart',
          message: cartProvider.errorMessage!,
          actionLabel: 'Try again',
          actionIcon: Icons.refresh_rounded,
          onAction: () => cartProvider.loadCart(),
          bottomPadding: bottomPadding,
        ),
      );
    }

    if (cart.isEmpty) {
      return SafeArea(
        bottom: false,
        child: AppEmptyState(
          icon: Icons.shopping_bag_outlined,
          accentTopIcon: Icons.medication_rounded,
          accentBottomIcon: Icons.health_and_safety_outlined,
          title: 'Your cart is empty',
          message:
              'Add medicines and health essentials to start an order from IbnSina Pharma.',
          actionLabel: 'Browse products',
          actionIcon: Icons.storefront_outlined,
          onAction: onBrowseProducts,
          quickCategories: quickCategories,
          onCategoryTap: onSelectCategory,
          bottomPadding: bottomPadding,
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: () => cartProvider.loadCart(showSpinner: false),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.l,
            AppSpace.l,
            AppSpace.l,
            bottomPadding,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My cart', style: AppText.title),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        cart.itemCount == 1
                            ? '1 item'
                            : '${cart.itemCount} items',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: cartProvider.isClearing
                      ? null
                      : () => _confirmClearCart(context),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      AppSpace.touchTarget,
                      AppSpace.touchTarget,
                    ),
                    foregroundColor: AppColors.primary,
                  ),
                  child: Text(
                    'Clear cart',
                    style: AppText.label.copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.m),
            for (final item in cart.items) ...[
              _CartRowCard(
                item: item,
                isBusy: cartProvider.isItemBusy(item.id),
                onQuantityChanged: (qty) => _updateQuantity(context, item, qty),
                onRemove: () => _removeItem(context, item),
              ),
              const SizedBox(height: AppSpace.m),
            ],
            const SizedBox(height: AppSpace.xs),
            _CartSummaryCard(
              cart: cart,
              onCheckout: onCheckout,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartRowCard extends StatelessWidget {
  const _CartRowCard({
    required this.item,
    required this.isBusy,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final CartItem item;
  final bool isBusy;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isUnavailable = !item.isAvailable;

    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mediumBorder,
        border: Border.all(color: AppColors.surface, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 64,
            height: 64,
            // No heroTag inside CartTab to avoid IndexedStack Hero collisions.
            child: ProductImage(
              imageUrl: item.resolvedImageUrl,
              borderRadius: AppRadius.inner(AppRadius.medium, AppSpace.s),
              iconSize: AppSpace.xl,
              opacity: isUnavailable ? 0.45 : 1.0,
            ),
          ),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: AppText.bodyStrong,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpace.xs),
                if (isUnavailable)
                  Text(
                    'No longer available',
                    style: AppText.caption.copyWith(color: AppColors.danger),
                  )
                else ...[
                  if (item.hasDiscount) ...[
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            Formatters.price(item.originalLineTotal!),
                            style: AppText.caption.copyWith(
                              color: AppColors.textSecondary,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpace.s),
                        DiscountBadge(discountPercent: item.discountPercent!),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      Formatters.price(item.lineTotal),
                      style: AppText.price.copyWith(color: AppColors.danger),
                      maxLines: 1,
                    ),
                  ] else
                    Text(
                      Formatters.price(item.lineTotal),
                      style: AppText.price,
                      maxLines: 1,
                    ),
                  if (item.exceedsStock) ...[
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      'Only ${item.stock} in stock',
                      style: AppText.caption.copyWith(color: AppColors.danger),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s),
          if (isUnavailable)
            TextButton(
              onPressed: isBusy ? null : onRemove,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AppSpace.touchTarget,
                  AppSpace.touchTarget,
                ),
                foregroundColor: AppColors.danger,
              ),
              child: Text(
                'Remove',
                style: AppText.label.copyWith(color: AppColors.danger),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                QuantitySelector(
                  quantity: item.quantity,
                  maxStock: item.stock,
                  enabled: !isBusy,
                  compact: true,
                  onChanged: onQuantityChanged,
                ),
                IconButton(
                  onPressed: isBusy ? null : onRemove,
                  tooltip: 'Remove item',
                  constraints: const BoxConstraints(
                    minWidth: AppSpace.touchTarget,
                    minHeight: AppSpace.touchTarget,
                  ),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CartSummaryCard extends StatelessWidget {
  const _CartSummaryCard({
    required this.cart,
    required this.onCheckout,
  });

  final Cart cart;
  final VoidCallback onCheckout;

  String? get _blockedReason {
    if (cart.canCheckout) return null;
    if (cart.hasUnavailableItems) {
      return 'Remove unavailable items to continue.';
    }
    if (cart.hasStockIssues) {
      return 'Adjust item quantities to available stock to continue.';
    }
    return 'Cart cannot be checked out right now.';
  }

  @override
  Widget build(BuildContext context) {
    final blockedReason = _blockedReason;

    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.largeBorder,
        border: Border.all(color: AppColors.surface, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cart.totalSavings > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.m,
                vertical: AppSpace.s,
              ),
              decoration: const BoxDecoration(
                color: AppColors.successBg,
                borderRadius: AppRadius.mediumBorder,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_offer_outlined,
                    color: AppColors.successText,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Text(
                      'You save ${Formatters.price(cart.totalSavings)}',
                      style: AppText.label.copyWith(
                        color: AppColors.successText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.m),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: AppText.body.copyWith(color: AppColors.textSecondary),
              ),
              Text(
                Formatters.price(cart.totalAmount),
                style: AppText.title.copyWith(color: AppColors.primary),
                maxLines: 1,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.m),
          AppButton(
            label: 'Checkout',
            onPressed: cart.canCheckout ? onCheckout : null,
          ),
          if (blockedReason != null) ...[
            const SizedBox(height: AppSpace.s),
            Text(
              blockedReason,
              style: AppText.caption.copyWith(color: AppColors.danger),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
