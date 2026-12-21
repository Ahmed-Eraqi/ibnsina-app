import 'package:material_ui/material_ui.dart';

/// All color tokens from docs/design_system.html.
/// Widgets should always reference these tokens instead of hard-coding hex values.
class AppColors {
  AppColors._();

  // Core brand & surface colors
  static const Color primary = Color(0xFF00518A);
  static const Color primaryEnd = Color(0xFF006AA8);
  // Use accent for icons and progress only — not behind white text (4.2:1 contrast).
  static const Color accent = Color(0xFF0083BF);
  static const Color sky = Color(0xFF57C1E9);
  static const Color indigo = Color(0xFF4D5FAB);
  static const Color background = Color(0xFFF3F3F3);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF1B2733);
  static const Color textSecondary = Color(0xFF5F6B7A);
  static const Color border = Color(0xFFE3E6EA);
  static const Color badge = Color(0xFFAD3190);
  static const Color danger = Color(0xFFB3261E);

  // Semantic status pairs (soft background + dark text for contrast)
  static const Color successBg = Color(0xFFE3F3EA);
  static const Color successText = Color(0xFF1D5C3A);

  static const Color lowBg = Color(0xFFFDE6E1);
  static const Color lowText = Color(0xFF8A3A2C);

  static const Color mutedBg = Color(0xFFE9EBEE);
  static const Color mutedText = Color(0xFF5F6B7A);

  static const Color pendingBg = Color(0xFFE1F3FB);
  static const Color pendingText = Color(0xFF0B5D86);

  static const Color infoBg = Color(0xFFE6E9F6);
  static const Color infoText = Color(0xFF3A4A8F);

  static const Color warnBg = Color(0xFFFDF1D8);
  static const Color warnText = Color(0xFF7A5A0B);

  static const Color accentBg = Color(0xFFF1E4F0);
  static const Color accentText = Color(0xFF7B3A76);

  // Neutral UI states & shadow tints from the design system
  static const Color disabledBg = Color(0xFFDFE3E8);
  static const Color disabledText = Color(0xFF6B7683);
  static const Color disabledIcon = Color(0xFF8A94A0);
  static const Color inputDisabledBg = Color(0xFFECEEF1);
  static const Color skeleton = Color(0xFFE6E9ED);
  static const Color spinnerTrack = Color(0xFFD6E3EE);
  static const Color dotInactive = Color(0xFFC9D1D9);
  static const Color scrim = Color(0x731B2733);
  static const Color ambientMagenta = Color(0xFFCA5BA2);
  static const Color cardShadow = Color(0x14001E3C);
  static const Color softShadowDark = Color(0x1A001E3C);
  static const Color navShadow = Color(0x0F001E3C);
  // Translucent white used only on floating Frosted Liquid Glass chrome & onboarding frame
  static const Color glassFill = Color(0xC2FFFFFF); // ~76% white
  static const Color glassSearchFill = Color(0xC7FFFFFF); // ~78% white
  static const Color onboardingFrameFill = Color(0x99FFFFFF);
  static const Color navActivePill = Color(0x1A00518A);

  // Logo spectrum (used on onboarding, login, and splash only)
  static const List<Color> logoSpectrum = [
    Color(0xFF4D5FAB),
    Color(0xFF9B97CA),
    Color(0xFF9F58A3),
    Color(0xFFC18DBF),
    Color(0xFFAD3190),
    Color(0xFFCA5BA2),
    Color(0xFFF48474),
    Color(0xFF57C1E9),
    Color(0xFF0083BF),
  ];
}
