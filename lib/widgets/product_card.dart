import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_gradients.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';
import '../core/utils/formatters.dart';
import '../models/product.dart';
import 'discount_badge.dart';
import 'press_bounce.dart';
import 'product_image.dart';
import 'stock_badge.dart';

/// 2-column grid product card matching docs/design_system.html.
/// Stays solid white (#FFFFFF). For out-of-stock items, fades ONLY the image tile
/// and disables/fades the `+` button so name, price, and badge remain readable.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddTap,
    this.heroTag,
    this.isAdding = false,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddTap;
  final String? heroTag;
  final bool isAdding;

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.isOutOfStock;
    final canAdd = !isOutOfStock && !isAdding;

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
            padding: const EdgeInsets.all(AppSpace.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 116,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProductImage(
                        imageUrl: product.resolvedImageUrl,
                        borderRadius: AppRadius.inner(
                          AppRadius.medium,
                          AppSpace.s,
                        ),
                        heroTag: heroTag,
                        opacity: isOutOfStock ? 0.45 : 1.0,
                      ),
                      Positioned(
                        top: AppSpace.s,
                        left: AppSpace.s,
                        child: StockBadge(stockStatus: product.stockStatus),
                      ),
                      if (product.hasDiscount)
                        Positioned(
                          top: AppSpace.s,
                          right: AppSpace.s,
                          child: DiscountBadge(
                            discountPercent: product.discountPercent!,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.s),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                  child: Text(
                    product.name,
                    style: AppText.bodyStrong,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppSpace.xs),
                        child: product.hasDiscount
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    Formatters.price(product.originalPrice!),
                                    style: AppText.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      decoration: TextDecoration.lineThrough,
                                      decorationColor: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    Formatters.price(product.price),
                                    style: AppText.price.copyWith(
                                      color: AppColors.danger,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              )
                            : Text(
                                Formatters.price(product.price),
                                style: AppText.price,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                    ),
                    _AddCircleButton(
                      enabled: canAdd,
                      isOutOfStock: isOutOfStock,
                      isLoading: isAdding,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onAddTap();
                      },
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

/// 40px visual round gradient add button centered inside a 48x48 touch target.
class _AddCircleButton extends StatelessWidget {
  const _AddCircleButton({
    required this.enabled,
    required this.isOutOfStock,
    required this.isLoading,
    required this.onTap,
  });

  final bool enabled;
  final bool isOutOfStock;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressBounce(
      enabled: enabled,
      child: SizedBox(
        width: AppSpace.touchTarget,
        height: AppSpace.touchTarget,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: AppRadius.fullBorder,
            child: Center(
              child: Container(
                width: AppSpace.smallButtonHeight,
                height: AppSpace.smallButtonHeight,
                decoration: BoxDecoration(
                  gradient: isOutOfStock ? null : AppGradients.primary,
                  color: isOutOfStock ? AppColors.disabledBg : null,
                  borderRadius: AppRadius.fullBorder,
                ),
                child: isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(AppSpace.s + AppSpace.xs),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.surface,
                        ),
                      )
                    : Icon(
                        Icons.add_rounded,
                        color: isOutOfStock
                            ? AppColors.disabledIcon
                            : AppColors.surface,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
