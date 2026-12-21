import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';
import 'glass_surface.dart';

class AppBottomNavItem {
  const AppBottomNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;
}

/// Floating Frosted Liquid Glass capsule bottom navigation bar.
/// Features a smoothly sliding 56x32 active indicator pill, micro-haptics,
/// and a magenta count badge for items such as Cart.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double _pillWidth = 56;
  static const double _pillHeight = 32;
  static const double _barInnerHeight = 52;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          0,
          AppSpace.l,
          AppSpace.m,
        ),
        child: GlassSurface(
          borderRadius: AppRadius.fullBorder,
          color: AppColors.glassFill,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s,
            vertical: AppSpace.s,
          ),
          child: SizedBox(
            height: _barInnerHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slotWidth = constraints.maxWidth / items.length;
                final pillLeft =
                    (currentIndex * slotWidth) + (slotWidth - _pillWidth) / 2;

                return Stack(
                  children: [
                    // Sliding active indicator pill glides cleanly behind the icons.
                    AnimatedPositioned(
                      duration: disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      left: pillLeft,
                      top: 2,
                      child: Container(
                        width: _pillWidth,
                        height: _pillHeight,
                        decoration: const BoxDecoration(
                          color: AppColors.navActivePill,
                          borderRadius: AppRadius.fullBorder,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (int i = 0; i < items.length; i++)
                          Expanded(
                            child: _NavTabButton(
                              item: items[i],
                              isSelected: i == currentIndex,
                              onTap: () {
                                if (i != currentIndex) {
                                  HapticFeedback.selectionClick();
                                }
                                onTap(i);
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final AppBottomNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.fullBorder,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpace.touchTarget,
            minWidth: AppSpace.touchTarget,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              SizedBox(
                width: AppBottomNav._pillWidth,
                height: AppBottomNav._pillHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      isSelected ? item.activeIcon : item.icon,
                      color: color,
                    ),
                    if (item.badgeCount > 0)
                      Positioned(
                        top: -2,
                        right: 4,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.xs,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.badge,
                            borderRadius: AppRadius.fullBorder,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.badgeCount > 99 ? '99+' : '${item.badgeCount}',
                            style: AppText.badge.copyWith(
                              color: AppColors.surface,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                style: AppText.badge.copyWith(color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
