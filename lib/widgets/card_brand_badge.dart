import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';

enum CardBrand { unknown, visa, mastercard }

/// Detects Visa (`4...`) or Mastercard (`51`–`55`, `2221`–`2720`) from raw input.
/// Never stores, logs, or prints card digits.
CardBrand detectCardBrand(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return CardBrand.unknown;

  if (digits.startsWith('4')) {
    return CardBrand.visa;
  }

  if (digits.length >= 2) {
    final prefix2 = int.tryParse(digits.substring(0, 2));
    if (prefix2 != null && prefix2 >= 51 && prefix2 <= 55) {
      return CardBrand.mastercard;
    }
  }

  if (digits.length >= 4) {
    final prefix4 = int.tryParse(digits.substring(0, 4));
    if (prefix4 != null && prefix4 >= 2221 && prefix4 <= 2720) {
      return CardBrand.mastercard;
    }
  }

  return CardBrand.unknown;
}

/// Minimal Visa / Mastercard badge rendered with zero external images or packages.
/// Explicit compact dimensions ensure the mark never stretches across a TextField.
class CardBrandBadge extends StatelessWidget {
  const CardBrandBadge({
    super.key,
    required this.brand,
  });

  final CardBrand brand;

  // Brand-specific mark colors (kept encapsulated inside this widget)
  static const Color _visaNavy = Color(0xFF1A1F71);
  static const Color _mcRed = Color(0xFFEB001B);
  static const Color _mcAmber = Color(0xFFF79E1B);

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: _buildMark(),
    );
  }

  Widget _buildMark() {
    switch (brand) {
      case CardBrand.visa:
        return Container(
          key: const ValueKey(CardBrand.visa),
          width: 44,
          height: 24,
          decoration: BoxDecoration(
            color: _visaNavy,
            borderRadius: BorderRadius.circular(AppSpace.s),
          ),
          alignment: Alignment.center,
          child: Text(
            'VISA',
            style: AppText.badge.copyWith(
              color: AppColors.surface,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
            maxLines: 1,
          ),
        );

      case CardBrand.mastercard:
        return Container(
          key: const ValueKey(CardBrand.mastercard),
          width: 40,
          height: 24,
          alignment: Alignment.center,
          child: SizedBox(
            width: 34,
            height: 20,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: _mcRed,
                      borderRadius: AppRadius.fullBorder,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: _mcAmber.withValues(alpha: 0.88),
                      borderRadius: AppRadius.fullBorder,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

      case CardBrand.unknown:
        return const SizedBox(
          key: ValueKey(CardBrand.unknown),
          width: 28,
          height: 24,
          child: Icon(
            Icons.credit_card_rounded,
            color: AppColors.textSecondary,
          ),
        );
    }
  }
}
