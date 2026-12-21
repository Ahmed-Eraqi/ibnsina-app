import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';

/// Server-driven stock pill matching docs/design_system.html semantic color pairs.
class StockBadge extends StatelessWidget {
  const StockBadge({
    super.key,
    required this.stockStatus,
  });

  final String stockStatus;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color backgroundColor;
    final Color textColor;

    switch (stockStatus) {
      case 'Low':
        label = 'Low';
        backgroundColor = AppColors.lowBg;
        textColor = AppColors.lowText;
      case 'OutOfStock':
        label = 'Out of stock';
        backgroundColor = AppColors.mutedBg;
        textColor = AppColors.mutedText;
      default:
        label = 'In stock';
        backgroundColor = AppColors.successBg;
        textColor = AppColors.successText;
    }

    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.fullBorder,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppText.badge.copyWith(color: textColor),
        maxLines: 1,
      ),
    );
  }
}
