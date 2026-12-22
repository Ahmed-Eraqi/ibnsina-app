import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Approved gradients from docs/PLAN.md and docs/design_system.html.
/// Gradients are used only on main buttons, round add buttons, the unified Auth
/// header, the admin dashboard header, image placeholders, and the shared ambient
/// background — never on product cards.
class AppGradients {
  AppGradients._();

  /// 135-degree primary gradient (top-left to bottom-right).
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primary, AppColors.primaryEnd],
  );

  /// Soft blue tint used inside product image placeholders when no image exists.
  static const LinearGradient imagePlaceholder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.pendingBg, AppColors.infoBg],
  );

  /// Three radial washes for onboarding, login, and splash (logo colors).
  static List<RadialGradient> get ambientStrong => [
        RadialGradient(
          center: const Alignment(-0.76, -0.84),
          radius: 0.92,
          colors: [
            AppColors.sky.withValues(alpha: 0.40),
            AppColors.sky.withValues(alpha: 0.0),
          ],
        ),
        RadialGradient(
          center: const Alignment(0.84, -0.64),
          radius: 0.84,
          colors: [
            AppColors.ambientMagenta.withValues(alpha: 0.24),
            AppColors.ambientMagenta.withValues(alpha: 0.0),
          ],
        ),
        RadialGradient(
          center: const Alignment(0.40, 0.92),
          radius: 0.96,
          colors: [
            AppColors.indigo.withValues(alpha: 0.28),
            AppColors.indigo.withValues(alpha: 0.0),
          ],
        ),
      ];

  /// Three subtle blue-only radial washes for every other screen (including admin).
  static List<RadialGradient> get ambientSoft => [
        RadialGradient(
          center: const Alignment(-0.76, -0.84),
          radius: 0.92,
          colors: [
            AppColors.sky.withValues(alpha: 0.22),
            AppColors.sky.withValues(alpha: 0.0),
          ],
        ),
        RadialGradient(
          center: const Alignment(0.84, -0.64),
          radius: 0.84,
          colors: [
            AppColors.indigo.withValues(alpha: 0.14),
            AppColors.indigo.withValues(alpha: 0.0),
          ],
        ),
        RadialGradient(
          center: const Alignment(0.40, 0.92),
          radius: 0.96,
          colors: [
            AppColors.accent.withValues(alpha: 0.14),
            AppColors.accent.withValues(alpha: 0.0),
          ],
        ),
      ];
}
