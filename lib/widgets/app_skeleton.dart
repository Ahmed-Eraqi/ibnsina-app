import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_space.dart';

/// Pulsing grey skeleton card shown while the 2-column product grid loads.
/// Uses a single AnimationController and stops pulsing when reduced motion is enabled.
class AppSkeletonCard extends StatefulWidget {
  const AppSkeletonCard({super.key});

  @override
  State<AppSkeletonCard> createState() => _AppSkeletonCardState();
}

class _AppSkeletonCardState extends State<AppSkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.45,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 1.0;
    } else if (!disableAnimations && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }

    return Container(
      padding: const EdgeInsets.all(AppSpace.s),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mediumBorder,
        border: Border.all(color: AppColors.surface, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: FadeTransition(
        opacity: _controller,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 116,
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: AppRadius.inner(AppRadius.medium, AppSpace.s),
              ),
            ),
            const SizedBox(height: AppSpace.m),
            Container(
              height: AppSpace.m,
              margin: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
              decoration: const BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: AppRadius.fullBorder,
              ),
            ),
            const SizedBox(height: AppSpace.s),
            FractionallySizedBox(
              widthFactor: 0.62,
              child: Container(
                height: AppSpace.m,
                margin: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                decoration: const BoxDecoration(
                  color: AppColors.skeleton,
                  borderRadius: AppRadius.fullBorder,
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: AppSpace.l,
                    margin: const EdgeInsets.only(
                      left: AppSpace.xs,
                      right: AppSpace.l,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.skeleton,
                      borderRadius: AppRadius.fullBorder,
                    ),
                  ),
                ),
                const SizedBox(
                  width: AppSpace.smallButtonHeight,
                  height: AppSpace.smallButtonHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.skeleton,
                      borderRadius: AppRadius.fullBorder,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
