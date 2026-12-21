import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_gradients.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';
import 'press_bounce.dart';

enum AppButtonVariant { primary, secondary, danger }

/// Standard button implementing design_system.html variants:
/// primary (gradient), secondary (outline), danger (red outline), disabled, and loading.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.small = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool small;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;
    final visualHeight =
        small ? AppSpace.smallButtonHeight : AppSpace.buttonHeight;

    final BoxDecoration decoration;
    final Color foregroundColor;

    if (onPressed == null && !isLoading) {
      decoration = const BoxDecoration(
        color: AppColors.disabledBg,
        borderRadius: AppRadius.mediumBorder,
      );
      foregroundColor = AppColors.disabledText;
    } else {
      switch (variant) {
        case AppButtonVariant.primary:
          decoration = const BoxDecoration(
            gradient: AppGradients.primary,
            borderRadius: AppRadius.mediumBorder,
          );
          foregroundColor = AppColors.surface;
        case AppButtonVariant.secondary:
          decoration = BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.mediumBorder,
            border: Border.all(color: AppColors.primary, width: 1.5),
          );
          foregroundColor = AppColors.primary;
        case AppButtonVariant.danger:
          decoration = BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.mediumBorder,
            border: Border.all(color: AppColors.danger, width: 1.5),
          );
          foregroundColor = AppColors.danger;
      }
    }

    final textStyle = (small ? AppText.label : AppText.button).copyWith(
      color: foregroundColor,
    );

    final buttonBody = PressBounce(
      enabled: !isDisabled,
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isDisabled ? null : onPressed,
            borderRadius: AppRadius.mediumBorder,
            child: SizedBox(
              height: visualHeight,
              width: small ? null : double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: small ? AppSpace.xl : AppSpace.l,
                ),
                child: Row(
                  mainAxisSize: small ? MainAxisSize.min : MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isLoading) ...[
                      SizedBox(
                        width: AppSpace.l,
                        height: AppSpace.l,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: foregroundColor,
                        ),
                      ),
                      const SizedBox(width: AppSpace.s),
                    ] else if (icon != null) ...[
                      Icon(
                        icon,
                        color: foregroundColor,
                        size: AppSpace.l + AppSpace.xs,
                      ),
                      const SizedBox(width: AppSpace.s),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: textStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Ensure small buttons (40px visual height) still meet the 48px minimum tap target.
    if (!small) return buttonBody;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSpace.touchTarget,
        minWidth: AppSpace.touchTarget,
      ),
      child: Center(
        widthFactor: 1,
        child: buttonBody,
      ),
    );
  }
}
