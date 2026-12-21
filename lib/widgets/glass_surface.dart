import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';

/// Frosted Liquid Glass surface used ONLY on floating chrome:
/// AppBottomNav capsule, pinned Home search bar, LoginScreen card,
/// and Product Details floating back button + sticky bottom bar.
/// Never use on scrolling product cards (those stay solid white).
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = AppRadius.largeBorder,
    this.color = AppColors.glassFill,
    this.blurSigma = 16,
    this.padding,
    this.showShadow = true,
    this.shadows = AppShadows.card,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final Color color;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final bool showShadow;
  final List<BoxShadow> shadows;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showShadow ? shadows : null,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: color,
              borderRadius: borderRadius,
              border: Border.all(color: AppColors.surface, width: 1.5),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
