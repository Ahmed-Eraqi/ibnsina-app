import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Shadow tokens from docs/design_system.html.
class AppShadows {
  AppShadows._();

  /// Subtle elevation for white cards, sheets, and rows.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.cardShadow,
      offset: Offset(0, 8),
      blurRadius: 24,
    ),
  ];

  /// Soft raised (neumorphic) shadow used only on small round/square controls
  /// such as back buttons, category tiles, and stepper buttons.
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: AppColors.softShadowDark,
      offset: Offset(6, 6),
      blurRadius: 14,
    ),
    BoxShadow(
      color: AppColors.surface,
      offset: Offset(-6, -6),
      blurRadius: 14,
    ),
  ];

  /// Upward shadow for fixed bottom bars and bottom navigation.
  static const List<BoxShadow> bottomBar = [
    BoxShadow(
      color: AppColors.navShadow,
      offset: Offset(0, -6),
      blurRadius: 20,
    ),
  ];
}
