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
import '../../providers/orders_provider.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/card_brand_badge.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/soft_surface.dart';
import '../orders/order_detail_screen.dart';

/// Demo card payment screen calling POST /api/Orders/{id}/pay.
/// Card fields sit right at the top with FocusNode chaining so all 4 fields remain
/// visible when the keyboard opens. Amount due lives in the sticky frosted bottom bar.
/// Card fields are never stored, logged, or printed.
class FakeCardScreen extends StatefulWidget {
  const FakeCardScreen({
    super.key,
    required this.order,
    required this.orderService,
    required this.cartService,
    required this.openedFromCheckout,
  });

  final OrderDetail order;
  final OrderService orderService;
  final CartService cartService;
  final bool openedFromCheckout;

  @override
  State<FakeCardScreen> createState() => _FakeCardScreenState();
}

class _FakeCardScreenState extends State<FakeCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _holderController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  final _holderFocus = FocusNode();
  final _numberFocus = FocusNode();
  final _expiryFocus = FocusNode();
  final _cvvFocus = FocusNode();

  CardBrand _cardBrand = CardBrand.unknown;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _holderController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _holderFocus.dispose();
    _numberFocus.dispose();
    _expiryFocus.dispose();
    _cvvFocus.dispose();
    super.dispose();
  }

  void _exitWithoutPaying() {
    if (widget.openedFromCheckout) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailScreen(
            orderId: widget.order.id,
            initialOrder: widget.order,
            orderService: widget.orderService,
            cartService: widget.cartService,
          ),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _submitPayment() async {
    FocusScope.of(context).unfocus();
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final paidOrder = await widget.orderService.payOrder(
        orderId: widget.order.id,
        cardHolderName: _holderController.text,
        cardNumber: _numberController.text,
        expiry: _expiryController.text,
        cvv: _cvvController.text,
      );

      if (!mounted) return;
      context.read<OrdersProvider>().upsertOrder(paidOrder);

      if (widget.openedFromCheckout) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => OrderDetailScreen(
              orderId: paidOrder.id,
              initialOrder: paidOrder,
              orderService: widget.orderService,
              cartService: widget.cartService,
            ),
          ),
        );
      } else {
        Navigator.of(context).pop(paidOrder);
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
        _errorMessage = 'Payment could not be completed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.openedFromCheckout,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (!_isSubmitting) {
          _exitWithoutPaying();
        }
      },
      child: AppBackground(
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
                                  onPressed:
                                      _isSubmitting ? null : _exitWithoutPaying,
                                ),
                                const SizedBox(width: AppSpace.m),
                                Expanded(
                                  child: Text(
                                    'Card payment',
                                    style: AppText.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.l),

                            // Card fields placed right at the top so all 4 stay visible above the keyboard.
                            AppTextField(
                              label: 'Name on card',
                              controller: _holderController,
                              focusNode: _holderFocus,
                              hintText: 'Mariam Hassan',
                              keyboardType: TextInputType.name,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              enableSuggestions: false,
                              validator: Validators.cardHolderName,
                              enabled: !_isSubmitting,
                              onFieldSubmitted: (_) =>
                                  _numberFocus.requestFocus(),
                            ),
                            const SizedBox(height: AppSpace.m),
                            AppTextField(
                              label: 'Card number',
                              controller: _numberController,
                              focusNode: _numberFocus,
                              hintText: '4242 4242 4242 4242',
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              enableSuggestions: false,
                              inputFormatters: [CardNumberInputFormatter()],
                              onChanged: (value) {
                                final next = detectCardBrand(value);
                                if (next != _cardBrand) {
                                  setState(() => _cardBrand = next);
                                }
                              },
                              suffixIcon: Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSpace.m,
                                  left: AppSpace.xs,
                                ),
                                child: CardBrandBadge(brand: _cardBrand),
                              ),
                              validator: Validators.cardNumber,
                              enabled: !_isSubmitting,
                              onFieldSubmitted: (_) =>
                                  _expiryFocus.requestFocus(),
                            ),
                            const SizedBox(height: AppSpace.m),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    label: 'Expiry',
                                    controller: _expiryController,
                                    focusNode: _expiryFocus,
                                    hintText: 'MM/YY',
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.next,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    inputFormatters: [
                                      CardExpiryInputFormatter(),
                                    ],
                                    validator: Validators.cardExpiry,
                                    enabled: !_isSubmitting,
                                    onFieldSubmitted: (_) =>
                                        _cvvFocus.requestFocus(),
                                  ),
                                ),
                                const SizedBox(width: AppSpace.m),
                                Expanded(
                                  child: AppTextField(
                                    label: 'CVV',
                                    controller: _cvvController,
                                    focusNode: _cvvFocus,
                                    hintText: '123',
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    obscureText: true,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(4),
                                    ],
                                    validator: Validators.cardCvv,
                                    enabled: !_isSubmitting,
                                    onFieldSubmitted: (_) => _submitPayment(),
                                  ),
                                ),
                              ],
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

                            const SizedBox(height: AppSpace.l),
                            // Demo test-card notice tucked below the card fields.
                            Container(
                              padding: const EdgeInsets.all(AppSpace.m),
                              decoration: const BoxDecoration(
                                color: AppColors.pendingBg,
                                borderRadius: AppRadius.mediumBorder,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.pendingText,
                                    size: AppSpace.l + AppSpace.xs,
                                  ),
                                  const SizedBox(width: AppSpace.s),
                                  Expanded(
                                    child: Text(
                                      'Demo payment screen. Card data is never stored. Use 4242 4242 4242 4242 to approve, or any card ending in 0000 to test a decline.',
                                      style: AppText.caption.copyWith(
                                        color: AppColors.pendingText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Sticky frosted bottom bar carries Amount due + Pay CTA cleanly above the keyboard.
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
                        AppSpace.xs,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Amount due', style: AppText.caption),
                                  Text(
                                    widget.order.orderNumber,
                                    style: AppText.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                              Text(
                                Formatters.price(widget.order.totalAmount),
                                style: AppText.heading.copyWith(
                                  color: AppColors.primary,
                                ),
                                maxLines: 1,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.m),
                          AppButton(
                            label:
                                'Pay ${Formatters.price(widget.order.totalAmount)}',
                            icon: Icons.lock_outline_rounded,
                            isLoading: _isSubmitting,
                            onPressed: _isSubmitting ? null : _submitPayment,
                          ),
                          Center(
                            child: TextButton(
                              onPressed:
                                  _isSubmitting ? null : _exitWithoutPaying,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(
                                  AppSpace.touchTarget * 2,
                                  AppSpace.touchTarget,
                                ),
                                foregroundColor: AppColors.textSecondary,
                              ),
                              child: Text(
                                'Pay later',
                                style: AppText.label.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
