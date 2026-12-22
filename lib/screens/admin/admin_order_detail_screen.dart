import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_space.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/admin_models.dart';
import '../../models/order.dart';
import '../../providers/admin_provider.dart';
import '../../services/admin_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_empty_state.dart';
import '../../widgets/soft_surface.dart';
import '../../widgets/status_chip.dart';

/// Admin order management screen: buyer details (deduplicating identical phones),
/// items snapshot, forward-only status transition (with unpaid-card shipping guard),
/// and Pending order cancellation (with stock restore + automatic refund).
class AdminOrderDetailScreen extends StatefulWidget {
  const AdminOrderDetailScreen({
    super.key,
    required this.orderId,
    required this.adminService,
  });

  final int orderId;
  final AdminService adminService;

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  AdminOrderDetail? _order;
  bool _isLoading = true;
  bool _isUpdatingStatus = false;
  bool _isCancelling = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final order = await widget.adminService.getOrderById(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = order;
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

  Future<void> _advanceStatus() async {
    final order = _order;
    final nextStatus = order?.nextStatus;
    if (order == null ||
        nextStatus == null ||
        order.isBlockedFromShipping ||
        _isUpdatingStatus) {
      return;
    }

    setState(() => _isUpdatingStatus = true);
    try {
      final updated =
          await widget.adminService.updateOrderStatus(order.id, nextStatus);
      if (!mounted) return;
      context.read<AdminProvider>().notifyOrdersChanged();
      setState(() {
        _order = updated;
        _isUpdatingStatus = false;
      });
      _showSnackBar('Order marked as $nextStatus.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isUpdatingStatus = false);
      _showSnackBar(error.message);
      _loadOrder(showSpinner: false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUpdatingStatus = false);
      _showSnackBar('Could not update order status. Please try again.');
    }
  }

  Future<void> _confirmCancel() async {
    final order = _order;
    if (order == null || !order.isPending || _isCancelling) return;

    final refundCopy = order.isPaid
        ? 'The items will be restored to stock and the customer card payment will be marked Refunded.'
        : 'The items will be restored to stock.';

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
      final cancelled = await widget.adminService.cancelOrder(order.id);
      if (!mounted) return;
      context.read<AdminProvider>().notifyOrdersChanged();
      setState(() {
        _order = cancelled;
        _isCancelling = false;
      });
      final message = cancelled.paymentStatus == 'Refunded'
          ? 'Order cancelled, stock restored, and payment refunded.'
          : 'Order cancelled and stock restored.';
      _showSnackBar(message);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      _showSnackBar(error.message);
      _loadOrder(showSpinner: false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      _showSnackBar('Could not cancel order. Please try again.');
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
                        'Manage order',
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
    final isBusy = _isUpdatingStatus || _isCancelling;
    final contactPhone = order.contactPhone?.trim();
    final customerPhone = order.customerPhone?.trim();
    final hasContactPhone = contactPhone != null && contactPhone.isNotEmpty;
    final hasCustomerPhone = customerPhone != null && customerPhone.isNotEmpty;
    final phonesMatch = hasContactPhone &&
        hasCustomerPhone &&
        contactPhone == customerPhone;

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
          // Order summary header
          _AdminCard(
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

          // Customer & delivery info
          _AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customer & delivery', style: AppText.heading),
                const SizedBox(height: AppSpace.m),
                _DetailLine(
                  icon: Icons.person_outline_rounded,
                  label: 'Customer',
                  value: order.customerName,
                ),
                const SizedBox(height: AppSpace.m),
                _DetailLine(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: order.customerEmail,
                ),
                if (phonesMatch) ...[
                  const SizedBox(height: AppSpace.m),
                  _DetailLine(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: contactPhone,
                  ),
                ] else ...[
                  if (hasContactPhone) ...[
                    const SizedBox(height: AppSpace.m),
                    _DetailLine(
                      icon: Icons.phone_in_talk_outlined,
                      label: 'Delivery phone',
                      value: contactPhone,
                    ),
                  ],
                  if (hasCustomerPhone) ...[
                    const SizedBox(height: AppSpace.m),
                    _DetailLine(
                      icon: Icons.phone_outlined,
                      label: 'Account phone',
                      value: customerPhone,
                    ),
                  ],
                ],
                const SizedBox(height: AppSpace.m),
                _DetailLine(
                  icon: Icons.location_on_outlined,
                  label: 'Shipping address',
                  value: order.shippingAddress,
                ),
                const SizedBox(height: AppSpace.m),
                _DetailLine(
                  icon: order.paymentMethod == PaymentMethods.card
                      ? Icons.credit_card_rounded
                      : Icons.payments_outlined,
                  label: 'Payment method',
                  value: PaymentMethods.label(order.paymentMethod),
                ),
                if (order.paymentReference != null &&
                    order.paymentReference!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpace.m),
                  _DetailLine(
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
          _AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Items (${order.items.length})', style: AppText.heading),
                const SizedBox(height: AppSpace.m),
                for (int i = 0; i < order.items.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.items[i].productName,
                              style: AppText.bodyStrong,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              '${order.items[i].quantity} x ${Formatters.price(order.items[i].unitPrice)}',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.m),
                      Text(
                        Formatters.price(order.items[i].subtotal),
                        style: AppText.price,
                        maxLines: 1,
                      ),
                    ],
                  ),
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

          // Forward-only status transition
          if (order.nextStatus != null) ...[
            if (order.isBlockedFromShipping) ...[
              Container(
                padding: const EdgeInsets.all(AppSpace.m),
                decoration: const BoxDecoration(
                  color: AppColors.warnBg,
                  borderRadius: AppRadius.mediumBorder,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.warnText,
                      size: AppSpace.l + AppSpace.xs,
                    ),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: Text(
                        'Waiting for card payment before shipping.',
                        style: AppText.caption.copyWith(
                          color: AppColors.warnText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.m),
            ],
            AppButton(
              label: order.isPending ? 'Mark as Shipped' : 'Mark as Delivered',
              icon: order.isPending
                  ? Icons.local_shipping_outlined
                  : Icons.check_circle_outline_rounded,
              isLoading: _isUpdatingStatus,
              onPressed: (isBusy || order.isBlockedFromShipping)
                  ? null
                  : _advanceStatus,
            ),
            if (order.isShipped &&
                order.paymentMethod == PaymentMethods.cashOnDelivery &&
                !order.isPaid) ...[
              const SizedBox(height: AppSpace.s),
              Text(
                'Marking as delivered will automatically mark Cash on delivery as Paid.',
                style: AppText.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ],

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

class _AdminCard extends StatelessWidget {
  const _AdminCard({required this.child});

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

class _DetailLine extends StatelessWidget {
  const _DetailLine({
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
