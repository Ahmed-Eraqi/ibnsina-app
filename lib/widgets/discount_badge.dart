import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';

/// Compact red discount pill (e.g. "-20%") using AppColors.danger and white text.
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({
    super.key,
    required this.discountPercent,
  });

  final int discountPercent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s + AppSpace.xs),
      decoration: const BoxDecoration(
        color: AppColors.danger,
        borderRadius: AppRadius.fullBorder,
      ),
      alignment: Alignment.center,
      child: Text(
        '-$discountPercent%',
        style: AppText.badge.copyWith(color: AppColors.surface),
        maxLines: 1,
      ),
    );
  }
}
