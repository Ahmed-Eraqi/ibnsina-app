import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';

/// Semantic status chip matching docs/design_system.html for Order & Payment statuses.
/// Always uses a soft background paired with dark text for contrast.
class StatusChip extends StatelessWidget {
  const StatusChip._({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  /// Order status chip: Pending, Shipped, Delivered, Cancelled.
  factory StatusChip.order(String status, {Key? key}) {
    switch (status) {
      case 'Shipped':
        return StatusChip._(
          key: key,
          label: 'Shipped',
          backgroundColor: AppColors.infoBg,
          textColor: AppColors.infoText,
        );
      case 'Delivered':
        return StatusChip._(
          key: key,
          label: 'Delivered',
          backgroundColor: AppColors.successBg,
          textColor: AppColors.successText,
        );
      case 'Cancelled':
        return StatusChip._(
          key: key,
          label: 'Cancelled',
          backgroundColor: AppColors.mutedBg,
          textColor: AppColors.mutedText,
        );
      default:
        return StatusChip._(
          key: key,
          label: 'Pending',
          backgroundColor: AppColors.pendingBg,
          textColor: AppColors.pendingText,
        );
    }
  }

  /// Payment status chip: Unpaid, Paid, Refunded.
  factory StatusChip.payment(String paymentStatus, {Key? key}) {
    switch (paymentStatus) {
      case 'Paid':
        return StatusChip._(
          key: key,
          label: 'Paid',
          backgroundColor: AppColors.successBg,
          textColor: AppColors.successText,
        );
      case 'Refunded':
        return StatusChip._(
          key: key,
          label: 'Refunded',
          backgroundColor: AppColors.accentBg,
          textColor: AppColors.accentText,
        );
      default:
        return StatusChip._(
          key: key,
          label: 'Unpaid',
          backgroundColor: AppColors.warnBg,
          textColor: AppColors.warnText,
        );
    }
  }

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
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
