import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/order.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/soft_surface.dart';
import '../../widgets/status_chip.dart';
import '../checkout/fake_card_screen.dart';

/// Full order receipt screen: items snapshot, address, contact phone, payment details,
/// status/payment chips, Pay now (unpaid pending card orders), Cancel order (pending),
/// and resilient Order again.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({
    super.key,
    required this.orderId,
    required this.orderService,
    required this.cartService,
    this.initialOrder,
  });

  final int orderId;
  final OrderService orderService;
  final CartService cartService;
  final OrderDetail? initialOrder;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderDetail? _order;
  bool _isLoading = true;
  bool _isCancelling = false;
  bool _isReordering = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _order = widget.initialOrder;
    _isLoading = widget.initialOrder == null;
    _loadOrder(showSpinner: widget.initialOrder == null);
  }

  Future<void> _loadOrder({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final fresh = await widget.orderService.getById(widget.orderId);
      if (!mounted) return;
      context.read<OrdersProvider>().upsertOrder(fresh);
      setState(() {
        _order = fresh;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_order == null) {
          _errorMessage = error.message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_order == null) {
          _errorMessage = 'Could not load order details. Please try again.';
        }
      });
    }
  }

  Future<void> _payNow() async {
    final order = _order;
    if (order == null || !order.canPayNow) return;

    final updated = await Navigator.of(context).push<OrderDetail>(
      MaterialPageRoute(
        builder: (_) => FakeCardScreen(
          order: order,
          orderService: widget.orderService,
          cartService: widget.cartService,
          openedFromCheckout: false,
        ),
      ),
    );

    if (!mounted || updated == null) return;
    context.read<OrdersProvider>().upsertOrder(updated);
    setState(() => _order = updated);
    _showSnackBar('Payment completed.');
  }

  Future<void> _confirmCancel() async {
    final order = _order;
    if (order == null || !order.isPending || _isCancelling) return;

    final refundCopy = order.isPaid
        ? 'The items go back to stock and your card payment will be refunded.'
        : 'The items will be returned to stock.';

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
                Text('Cancel this order?', style: AppText.heading),
                const SizedBox(height: AppSpace.s),
                Text(
                  refundCopy,
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpace.l),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Keep order',
                        variant: AppButtonVariant.secondary,
                        small: true,
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: AppButton(
                        label: 'Cancel order',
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

    if (confirmed != true || !mounted) return;

    setState(() => _isCancelling = true);
    try {
      final cancelled =
          await context.read<OrdersProvider>().cancelOrder(order.id);
      if (!mounted) return;
      setState(() {
        _order = cancelled;
        _isCancelling = false;
      });
      final message = cancelled.paymentStatus == 'Refunded'
          ? 'Order cancelled. Your card payment has been refunded.'
          : 'Order cancelled.';
      _showSnackBar(message);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      _showSnackBar(error.message);
      // Reload order so the UI stays accurate if status changed (e.g. 409 Conflict).
      _loadOrder(showSpinner: false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      _showSnackBar('Could not cancel this order. Please try again.');
    }
  }

  /// Resilient "Order again": adds each item inside its own try/catch so one
  /// hidden or out-of-stock item never blocks the rest, then refreshes cart once.
  Future<void> _orderAgain() async {
    final order = _order;
    if (order == null || order.items.isEmpty || _isReordering) return;

    HapticFeedback.lightImpact();
    setState(() => _isReordering = true);

    var addedCount = 0;
    final skippedNames = <String>[];

    for (final item in order.items) {
      try {
        await widget.cartService.addItem(
          productId: item.productId,
          quantity: item.quantity,
        );
        addedCount++;
      } on ApiException {
        skippedNames.add(item.productName);
      } catch (_) {
        skippedNames.add(item.productName);
      }
    }

    if (!mounted) return;
    if (addedCount > 0) {
      await context.read<CartProvider>().loadCart(showSpinner: false);
    }

    if (!mounted) return;
    setState(() => _isReordering = false);

    if (addedCount == 0) {
      _showSnackBar('None of these items are currently available.');
    } else if (skippedNames.isEmpty) {
      final label = addedCount == 1 ? '1 item' : '$addedCount items';
      _showSnackBar('Added $label to your cart.');
    } else {
      final label = addedCount == 1 ? '1 item' : '$addedCount items';
      _showSnackBar(
        'Added $label to cart. Skipped unavailable: ${skippedNames.join(', ')}.',
      );
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.l,
                  AppSpace.m,
                  AppSpace.l,
                  AppSpace.s,
                ),
                child: Row(
                  children: [
                    SoftIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: Text(
                        'Order details',
                        style: AppText.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _order == null) {
      return AppEmptyState(
        icon: Icons.receipt_long_outlined,
        accentTopIcon: Icons.sync_problem_rounded,
        accentBottomIcon: Icons.refresh_rounded,
        title: 'Could not load order',
        message: _errorMessage!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh_rounded,
        onAction: () => _loadOrder(showSpinner: true),
      );
    }

    final order = _order!;
    final isBusy = _isCancelling || _isReordering;

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadOrder(showSpinner: false),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          AppSpace.s,
          AppSpace.l,
          AppSpace.xl,
        ),
        children: [
          // Header status card
          _CardSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.orderNumber, style: AppText.heading),
                const SizedBox(height: AppSpace.xs),
                Text(
                  Formatters.localDateTime(order.orderDate),
                  style: AppText.caption,
                ),
                const SizedBox(height: AppSpace.m),
                Wrap(
                  spacing: AppSpace.s,
                  runSpacing: AppSpace.s,
                  children: [
                    StatusChip.order(order.status),
                    StatusChip.payment(order.paymentStatus),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.m),

          // Delivery & Payment details
          _CardSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Delivery & payment', style: AppText.heading),
                const SizedBox(height: AppSpace.m),
                _DetailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Delivery address',
                  value: order.shippingAddress,
                ),
                if (order.contactPhone != null &&
                    order.contactPhone!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpace.m),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Contact phone',
                    value: order.contactPhone!,
                  ),
                ],
                const SizedBox(height: AppSpace.m),
                _DetailRow(
                  icon: order.paymentMethod == PaymentMethods.card
                      ? Icons.credit_card_rounded
                      : Icons.payments_outlined,
                  label: 'Payment method',
                  value: PaymentMethods.label(order.paymentMethod),
                ),
                if (order.paymentReference != null &&
                    order.paymentReference!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpace.m),
                  _DetailRow(
                    icon: Icons.confirmation_number_outlined,
                    label: 'Payment reference',
                    value: order.paymentReference!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.m),

          // Items snapshot
          _CardSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Items (${order.items.length})',
                  style: AppText.heading,
                ),
                const SizedBox(height: AppSpace.m),
                for (int i = 0; i < order.items.length; i++) ...[
                  _OrderItemRow(item: order.items[i]),
                  if (i < order.items.length - 1) ...[
                    const SizedBox(height: AppSpace.m),
                    const Divider(),
                    const SizedBox(height: AppSpace.m),
                  ],
                ],
                const SizedBox(height: AppSpace.m),
                const Divider(),
                const SizedBox(height: AppSpace.m),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: AppText.heading),
                    Text(
                      Formatters.price(order.totalAmount),
                      style: AppText.title.copyWith(color: AppColors.primary),
                      maxLines: 1,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.l),

          // Actions
          if (order.canPayNow) ...[
            AppButton(
              label: 'Pay now',
              icon: Icons.credit_card_rounded,
              onPressed: isBusy ? null : _payNow,
            ),
            const SizedBox(height: AppSpace.m),
          ],
          AppButton(
            label: 'Order again',
            variant: order.canPayNow
                ? AppButtonVariant.secondary
                : AppButtonVariant.primary,
            icon: Icons.replay_rounded,
            isLoading: _isReordering,
            onPressed: isBusy ? null : _orderAgain,
          ),
          if (order.isPending) ...[
            const SizedBox(height: AppSpace.m),
            AppButton(
              label: 'Cancel order',
              variant: AppButtonVariant.danger,
              icon: Icons.cancel_outlined,
              isLoading: _isCancelling,
              onPressed: isBusy ? null : _confirmCancel,
            ),
          ],
        ],
      ),
    );
  }
}

class _CardSurface extends StatelessWidget {
  const _CardSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.largeBorder,
        border: Border.all(color: AppColors.surface, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent, size: AppSpace.l + AppSpace.xs),
        const SizedBox(width: AppSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.caption),
              const SizedBox(height: AppSpace.xs),
              Text(value, style: AppText.body),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              Text(
                '${item.quantity} x ${Formatters.price(item.unitPrice)}',
                style: AppText.caption,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.m),
        Text(
          Formatters.price(item.subtotal),
          style: AppText.price,
          maxLines: 1,
        ),
      ],
    );
  }
}
