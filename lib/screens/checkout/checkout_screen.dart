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
import '../../core/utils/input_formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/soft_surface.dart';
import '../orders/order_detail_screen.dart';
import 'fake_card_screen.dart';

/// Checkout screen: prefilled address & phone, save-address option, Cash/Card selector,
/// live order summary, sticky keyboard-aware primary CTA, and pushReplacement navigation
/// so CheckoutScreen is removed from the back stack as soon as the order is placed.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.orderService,
    required this.cartService,
    this.onOrderCreated,
  });

  final OrderService orderService;
  final CartService cartService;
  final VoidCallback? onOrderCreated;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;

  bool _saveAddress = false;
  String _paymentMethod = PaymentMethods.cashOnDelivery;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _addressController = TextEditingController(text: user?.address ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    // Default saveAddress on when the user doesn't have a saved address yet.
    _saveAddress = (user?.address == null || user!.address!.trim().isEmpty);
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    FocusScope.of(context).unfocus();
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final order = await widget.orderService.checkout(
        shippingAddress: _addressController.text,
        saveAddress: _saveAddress,
        contactPhone: _phoneController.text,
        paymentMethod: _paymentMethod,
      );

      if (!mounted) return;

      final cartProvider = context.read<CartProvider>();
      final ordersProvider = context.read<OrdersProvider>();
      final authProvider = context.read<AuthProvider>();

      ordersProvider.upsertOrder(order);
      // Switch the underlying shell to the Orders tab so swiping back from OrderDetailScreen lands there.
      widget.onOrderCreated?.call();
      // Reload cart immediately so the floating bottom nav badge resets to 0.
      await cartProvider.loadCart(showSpinner: false);
      if (_saveAddress) {
        await authProvider.reloadProfile();
      }

      if (!mounted) return;

      if (_paymentMethod == PaymentMethods.card) {
        // Remove CheckoutScreen from the back stack immediately so back never returns here.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => FakeCardScreen(
              order: order,
              orderService: widget.orderService,
              cartService: widget.cartService,
              openedFromCheckout: true,
            ),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => OrderDetailScreen(
              orderId: order.id,
              initialOrder: order,
              orderService: widget.orderService,
              cartService: widget.cartService,
            ),
          ),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Could not place your order. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>().cart;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: true,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.l,
                      AppSpace.m,
                      AppSpace.l,
                      AppSpace.xl,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              SoftIconButton(
                                icon: Icons.arrow_back_ios_new_rounded,
                                tooltip: 'Back',
                                onPressed: _isSubmitting
                                    ? null
                                    : () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: AppSpace.m),
                              Expanded(
                                child: Text(
                                  'Checkout',
                                  style: AppText.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.l),

                          // Delivery section
                          Text('Delivery details', style: AppText.heading),
                          const SizedBox(height: AppSpace.m),
                          AppTextField(
                            label: 'Delivery address',
                            controller: _addressController,
                            hintText: 'Street, building, floor, area, city',
                            keyboardType: TextInputType.streetAddress,
                            textInputAction: TextInputAction.next,
                            maxLines: 3,
                            minLines: 2,
                            validator: Validators.shippingAddress,
                            enabled: !_isSubmitting,
                          ),
                          const SizedBox(height: AppSpace.xs),
                          InkWell(
                            onTap: _isSubmitting
                                ? null
                                : () {
                                    HapticFeedback.selectionClick();
                                    setState(
                                      () => _saveAddress = !_saveAddress,
                                    );
                                  },
                            borderRadius: AppRadius.mediumBorder,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: AppSpace.touchTarget,
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: _saveAddress,
                                    activeColor: AppColors.primary,
                                    onChanged: _isSubmitting
                                        ? null
                                        : (value) {
                                            HapticFeedback.selectionClick();
                                            setState(
                                              () =>
                                                  _saveAddress = value ?? false,
                                            );
                                          },
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Save as my delivery address',
                                      style: AppText.body,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpace.s),
                          AppTextField(
                            label: 'Contact phone, optional',
                            controller: _phoneController,
                            hintText: '01xxxxxxxxx',
                            helperText:
                                'Used by the courier when your order arrives.',
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [PhoneInputFormatter()],
                            validator: Validators.optionalPhone,
                            enabled: !_isSubmitting,
                            onFieldSubmitted: (_) =>
                                FocusScope.of(context).unfocus(),
                          ),
                          const SizedBox(height: AppSpace.xl),

                          // Payment method section
                          Text('Payment method', style: AppText.heading),
                          const SizedBox(height: AppSpace.m),
                          _PaymentOptionCard(
                            title: 'Cash on delivery',
                            subtitle: 'Pay in cash when your order arrives.',
                            icon: Icons.payments_outlined,
                            selected:
                                _paymentMethod == PaymentMethods.cashOnDelivery,
                            enabled: !_isSubmitting,
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              HapticFeedback.selectionClick();
                              setState(
                                () => _paymentMethod =
                                    PaymentMethods.cashOnDelivery,
                              );
                            },
                          ),
                          const SizedBox(height: AppSpace.m),
                          _PaymentOptionCard(
                            title: 'Card',
                            subtitle: 'Pay now using the demo card screen.',
                            icon: Icons.credit_card_rounded,
                            selected: _paymentMethod == PaymentMethods.card,
                            enabled: !_isSubmitting,
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              HapticFeedback.selectionClick();
                              setState(
                                () => _paymentMethod = PaymentMethods.card,
                              );
                            },
                          ),
                          const SizedBox(height: AppSpace.xl),

                          // Order summary card
                          Container(
                            padding: const EdgeInsets.all(AppSpace.l),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppRadius.largeBorder,
                              border: Border.all(
                                color: AppColors.surface,
                                width: 1.5,
                              ),
                              boxShadow: AppShadows.card,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Items (${cart.itemCount})',
                                      style: AppText.body.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      Formatters.price(cart.totalAmount),
                                      style: AppText.bodyStrong,
                                    ),
                                  ],
                                ),
                                if (cart.totalSavings > 0) ...[
                                  const SizedBox(height: AppSpace.s),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'You save',
                                        style: AppText.body.copyWith(
                                          color: AppColors.successText,
                                        ),
                                      ),
                                      Text(
                                        Formatters.price(cart.totalSavings),
                                        style: AppText.bodyStrong.copyWith(
                                          color: AppColors.successText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: AppSpace.m),
                                const Divider(),
                                const SizedBox(height: AppSpace.m),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Total', style: AppText.heading),
                                    Text(
                                      Formatters.price(cart.totalAmount),
                                      style: AppText.title.copyWith(
                                        color: AppColors.primary,
                                      ),
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          if (_errorMessage != null) ...[
                            const SizedBox(height: AppSpace.m),
                            Container(
                              padding: const EdgeInsets.all(AppSpace.m),
                              decoration: const BoxDecoration(
                                color: AppColors.lowBg,
                                borderRadius: AppRadius.mediumBorder,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppColors.danger,
                                    size: AppSpace.l + AppSpace.xs,
                                  ),
                                  const SizedBox(width: AppSpace.s),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: AppText.caption.copyWith(
                                        color: AppColors.danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Sticky frosted bottom bar rises cleanly above the keyboard.
              GlassSurface(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.large),
                  topRight: Radius.circular(AppRadius.large),
                ),
                color: AppColors.glassFill,
                shadows: AppShadows.bottomBar,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.l,
                      AppSpace.m,
                      AppSpace.l,
                      AppSpace.m,
                    ),
                    child: AppButton(
                      label: _paymentMethod == PaymentMethods.card
                          ? 'Continue to card payment'
                          : 'Place order',
                      isLoading: _isSubmitting,
                      onPressed: _isSubmitting || !cart.canCheckout
                          ? null
                          : _placeOrder,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  const _PaymentOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mediumBorder,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 2 : 1,
        ),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.mediumBorder,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: AppRadius.mediumBorder,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.m),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpace.m),
                Icon(
                  icon,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.bodyStrong),
                      const SizedBox(height: AppSpace.xs),
                      Text(subtitle, style: AppText.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
