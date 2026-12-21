import 'package:material_ui/material_ui.dart';

/// Corner radius tokens from docs/design_system.html.
class AppRadius {
  AppRadius._();

  static const double large = 28;
  static const double medium = 20;
  static const double full = 999;

  static const BorderRadius largeBorder = BorderRadius.all(
    Radius.circular(large),
  );
  static const BorderRadius mediumBorder = BorderRadius.all(
    Radius.circular(medium),
  );
  static const BorderRadius fullBorder = BorderRadius.all(
    Radius.circular(full),
  );

  /// Computes a nested shape's corner radius (outer radius minus padding)
  /// so inner tiles align smoothly with their parent card.
  static BorderRadius inner(double outerRadius, double padding) {
    final value = (outerRadius - padding).clamp(0.0, outerRadius);
    return BorderRadius.all(Radius.circular(value));
  }
}
