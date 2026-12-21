import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_space.dart';

/// Reusable IbnSina logo tile framed cleanly inside a rounded white container.
/// Uses anti-aliased clipping and an inner ClipRRect so white image corners never
/// poke outside the rounded container on gradient or ambient backgrounds.
class AppLogoTile extends StatelessWidget {
  const AppLogoTile({
    super.key,
    this.size = AppSpace.touchTarget,
    this.padding = AppSpace.xs,
    this.radius = AppRadius.medium,
  });

  final double size;
  final double padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.inner(radius, padding),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.local_pharmacy_rounded,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
