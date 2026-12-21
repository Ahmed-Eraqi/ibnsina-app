import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_space.dart';

/// Soft raised (neumorphic) round or square icon button from docs/design_system.html.
/// Reserved for small controls: back buttons, icon tiles, category tiles, steppers.
class SoftIconButton extends StatelessWidget {
  const SoftIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.isRound = true,
    this.visualSize = AppSpace.touchTarget,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool isRound;
  final double visualSize;

  @override
  Widget build(BuildContext context) {
    final borderRadius =
        isRound ? AppRadius.fullBorder : AppRadius.mediumBorder;
    final isDisabled = onPressed == null;

    final button = SizedBox(
      width: AppSpace.touchTarget,
      height: AppSpace.touchTarget,
      child: Center(
        child: Opacity(
          opacity: isDisabled ? 0.4 : 1,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: borderRadius,
              child: Container(
                width: visualSize,
                height: visualSize,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: borderRadius,
                  border: Border.all(color: AppColors.surface, width: 1.5),
                  boxShadow: AppShadows.soft,
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
