import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';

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

/// Floating white capsule bottom navigation bar shared by Customer and Admin shells.
/// Keeps the design system's light surface, 56x32 10% primary active indicator pill,
/// 12px bold labels, and magenta badge dot inside a detached pill container.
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          0,
          AppSpace.l,
          AppSpace.m,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s,
            vertical: AppSpace.s,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.fullBorder,
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: _NavTabButton(
                    item: items[i],
                    isSelected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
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
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: AppBottomNav._pillWidth,
                height: AppBottomNav._pillHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: AppBottomNav._pillWidth,
                      height: AppBottomNav._pillHeight,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.navActivePill
                            : Colors.transparent,
                        borderRadius: AppRadius.fullBorder,
                      ),
                      child: Icon(
                        isSelected ? item.activeIcon : item.icon,
                        color: color,
                      ),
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
