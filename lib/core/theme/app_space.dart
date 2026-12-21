/// Spacing and sizing tokens from docs/design_system.html (4-point scale).
class AppSpace {
  AppSpace._();

  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;

  // Standard control dimensions for accessibility and consistency
  static const double touchTarget = 48;
  static const double buttonHeight = 52;
  static const double smallButtonHeight = 40;
  static const double inputHeight = 52;
  // Extra scroll clearance so the last item scrolls cleanly above the floating bottom bar
  static const double floatingNavClearance = 104;
}
