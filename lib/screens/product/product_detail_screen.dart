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
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/product_service.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_button.dart';
import '../../widgets/discount_badge.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/press_bounce.dart';
import '../../widgets/product_image.dart';
import '../../widgets/quantity_selector.dart';
import '../../widgets/stock_badge.dart';
import '../auth/login_screen.dart';

/// Full-screen product page with Hero image transition, floating frosted glass back button,
/// fresh GET /api/Products/{id} details, quantity stepper, and sticky frosted glass total bar.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.initialProduct,
    required this.productService,
    this.heroTag,
  });

  final Product initialProduct;
  final ProductService productService;
  final String? heroTag;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product _product;
  int _quantity = 1;
  bool _isLoadingDetail = true;
  bool _isAdding = false;
  String? _detailError;

  @override
  void initState() {
    super.initState();
    _product = widget.initialProduct;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _isLoadingDetail = true;
      _detailError = null;
    });

    try {
      final fresh = await widget.productService.getById(widget.initialProduct.id);
      if (!mounted) return;
      setState(() {
        _product = fresh;
        if (fresh.stock > 0 && _quantity > fresh.stock) {
          _quantity = fresh.stock;
        }
        _isLoadingDetail = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetail = false;
        _detailError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetail = false;
        _detailError = 'Could not load full product details.';
      });
    }
  }

  Future<void> _addToCart() async {
    if (_isAdding || _product.isOutOfStock) return;

    final auth = context.read<AuthProvider>();

    if (!auth.isLoggedIn) {
      final result = await Navigator.of(context).push<AuthResult>(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(fromOnboarding: false),
        ),
      );

      if (!mounted) return;
      if (result == AuthResult.browseHome) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }

      // Only auto-add if Sign In or Sign Up succeeded AND the account is a customer.
      if (result != AuthResult.authenticated || auth.isAdmin) return;
    }

    HapticFeedback.lightImpact();
    setState(() => _isAdding = true);

    try {
      await context.read<CartProvider>().addItem(
            productId: _product.id,
            quantity: _quantity,
          );
      if (!mounted) return;
      _showSnackBar('Added to cart');
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Could not add item to cart. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = _product.isOutOfStock;
    final total = _product.price * _quantity;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.l,
                    AppSpace.m,
                    AppSpace.l,
                    AppSpace.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 260,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ProductImage(
                              imageUrl: _product.resolvedImageUrl,
                              borderRadius: AppRadius.largeBorder,
                              heroTag: widget.heroTag,
                              iconSize: AppSpace.xxl * 2,
                              opacity: isOutOfStock ? 0.45 : 1.0,
                            ),
                            Positioned(
                              top: AppSpace.m,
                              left: AppSpace.m,
                              child: _GlassBackButton(
                                onTap: () => Navigator.of(context).pop(),
                              ),
                            ),
                            Positioned(
                              top: AppSpace.l,
                              right: AppSpace.m,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_product.hasDiscount) ...[
                                    DiscountBadge(
                                      discountPercent:
                                          _product.discountPercent!,
                                    ),
                                    const SizedBox(width: AppSpace.s),
                                  ],
                                  StockBadge(
                                    stockStatus: _product.stockStatus,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.l),
                      Text(_product.category, style: AppText.label),
                      const SizedBox(height: AppSpace.xs),
                      Text(_product.name, style: AppText.title),
                      const SizedBox(height: AppSpace.s),
                      if (_product.hasDiscount)
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpace.m,
                          runSpacing: AppSpace.xs,
                          children: [
                            Text(
                              Formatters.price(_product.price),
                              style: AppText.title.copyWith(
                                color: AppColors.danger,
                              ),
                              maxLines: 1,
                            ),
                            Text(
                              Formatters.price(_product.originalPrice!),
                              style: AppText.body.copyWith(
                                color: AppColors.textSecondary,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                            ),
                          ],
                        )
                      else
                        Text(
                          Formatters.price(_product.price),
                          style: AppText.title.copyWith(
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                        ),
                      const SizedBox(height: AppSpace.l),
                      Text('Description', style: AppText.heading),
                      const SizedBox(height: AppSpace.s),
                      _buildDescriptionSection(),
                      const SizedBox(height: AppSpace.xl),
                      if (!isOutOfStock)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Quantity', style: AppText.bodyStrong),
                                const SizedBox(height: AppSpace.xs),
                                Text(
                                  '${_product.stock} available',
                                  style: AppText.caption,
                                ),
                              ],
                            ),
                            QuantitySelector(
                              quantity: _quantity,
                              maxStock: _product.stock,
                              enabled: !_isAdding,
                              onChanged: (value) {
                                setState(() => _quantity = value);
                              },
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // Sticky Frosted Liquid Glass bottom bar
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
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Total', style: AppText.caption),
                          Text(
                            Formatters.price(total),
                            style: AppText.heading.copyWith(
                              color: AppColors.text,
                            ),
                            maxLines: 1,
                          ),
                        ],
                      ),
                      const SizedBox(width: AppSpace.l),
                      Expanded(
                        child: AppButton(
                          label: isOutOfStock ? 'Out of stock' : 'Add to cart',
                          isLoading: _isAdding,
                          onPressed:
                              isOutOfStock || _isAdding ? null : _addToCart,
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
    );
  }

  Widget _buildDescriptionSection() {
    final description = _product.description?.trim();
    if (description != null && description.isNotEmpty) {
      return Text(
        description,
        style: AppText.body.copyWith(color: AppColors.textSecondary),
      );
    }

    if (_isLoadingDetail) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpace.s),
        child: SizedBox(
          width: AppSpace.xl,
          height: AppSpace.xl,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    if (_detailError != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              _detailError!,
              style: AppText.body.copyWith(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: _loadDetails,
            style: TextButton.styleFrom(
              minimumSize: const Size(
                AppSpace.touchTarget,
                AppSpace.touchTarget,
              ),
            ),
            child: Text(
              'Retry',
              style: AppText.label.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      );
    }

    return Text(
      'Follow the directions on the package or consult your pharmacist.',
      style: AppText.body.copyWith(color: AppColors.textSecondary),
    );
  }
}

class _GlassBackButton extends StatelessWidget {
  const _GlassBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressBounce(
      child: Tooltip(
        message: 'Back',
        child: GlassSurface(
          borderRadius: AppRadius.fullBorder,
          color: AppColors.glassFill,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadius.fullBorder,
              child: const SizedBox(
                width: AppSpace.touchTarget,
                height: AppSpace.touchTarget,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
