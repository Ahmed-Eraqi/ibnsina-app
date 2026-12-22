import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_space.dart';
import '../core/theme/app_text.dart';
import '../core/utils/category_icons.dart';
import '../models/category.dart';
import 'app_button.dart';
import 'press_bounce.dart';

/// Reusable empty and guest-prompt state with a layered ambient glow,
/// 96x96 raised emblem with subtle floating accent badges, primary CTA button,
/// and optional quick-jump live category chips.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.actionIcon,
    this.accentTopIcon = Icons.medication_rounded,
    this.accentBottomIcon = Icons.verified_outlined,
    this.quickCategories = const [],
    this.onCategoryTap,
    this.bottomPadding = AppSpace.xl,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final IconData? actionIcon;
  final IconData accentTopIcon;
  final IconData accentBottomIcon;
  final List<Category> quickCategories;
  final ValueChanged<Category>? onCategoryTap;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final showCategories = quickCategories.isNotEmpty && onCategoryTap != null;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.xl,
          AppSpace.xl,
          bottomPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LayeredEmblem(
              mainIcon: icon,
              accentTopIcon: accentTopIcon,
              accentBottomIcon: accentBottomIcon,
            ),
            const SizedBox(height: AppSpace.l),
            Text(
              title,
              style: AppText.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.s),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                message,
                style: AppText.body.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: AppButton(
                label: actionLabel,
                icon: actionIcon,
                onPressed: onAction,
              ),
            ),
            if (showCategories) ...[
              const SizedBox(height: AppSpace.xl),
              Text('Browse by category', style: AppText.label),
              const SizedBox(height: AppSpace.m),
              Wrap(
                spacing: AppSpace.s,
                runSpacing: AppSpace.s,
                alignment: WrapAlignment.center,
                children: [
                  for (final category in quickCategories.take(6))
                    _QuickCategoryChip(
                      category: category,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onCategoryTap!(category);
                      },
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LayeredEmblem extends StatelessWidget {
  const _LayeredEmblem({
    required this.mainIcon,
    required this.accentTopIcon,
    required this.accentBottomIcon,
  });

  final IconData mainIcon;
  final IconData accentTopIcon;
  final IconData accentBottomIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 152,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft ambient halo behind the raised emblem
          Container(
            width: 136,
            height: 136,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.sky.withValues(alpha: 0.24),
                  AppColors.indigo.withValues(alpha: 0.08),
                  AppColors.sky.withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
          // Center 96x96 raised white tile
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.largeBorder,
              border: Border.all(color: AppColors.surface, width: 1.5),
              boxShadow: AppShadows.soft,
            ),
            child: Icon(
              mainIcon,
              color: AppColors.primary,
              size: 44,
            ),
          ),
          // Top-right subtle floating accent pill
          Positioned(
            top: 12,
            right: 16,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.pendingBg,
                borderRadius: AppRadius.fullBorder,
                border: Border.all(color: AppColors.surface, width: 2),
                boxShadow: AppShadows.card,
              ),
              child: Icon(
                accentTopIcon,
                color: AppColors.primary,
                size: 18,
              ),
            ),
          ),
          // Bottom-left subtle floating accent pill
          Positioned(
            bottom: 14,
            left: 18,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: AppRadius.fullBorder,
                border: Border.all(color: AppColors.surface, width: 2),
                boxShadow: AppShadows.card,
              ),
              child: Icon(
                accentBottomIcon,
                color: AppColors.successText,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCategoryChip extends StatelessWidget {
  const _QuickCategoryChip({
    required this.category,
    required this.onTap,
  });

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressBounce(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpace.touchTarget,
          minWidth: AppSpace.touchTarget,
        ),
        child: Center(
          widthFactor: 1,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadius.fullBorder,
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.fullBorder,
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.card,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      iconForCategoryName(category.name),
                      color: AppColors.primary,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpace.s),
                    Text(
                      category.name,
                      style: AppText.label.copyWith(color: AppColors.text),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
