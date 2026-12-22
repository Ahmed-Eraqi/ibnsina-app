import 'package:material_ui/material_ui.dart';

/// Maps a category name to a consistent Material icon across Home and Empty States.
IconData iconForCategoryName(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('pain')) return Icons.medication_outlined;
  if (lower.contains('vitamin') || lower.contains('supplement')) {
    return Icons.wb_sunny_outlined;
  }
  if (lower.contains('medical') || lower.contains('suppl')) {
    return Icons.medical_services_outlined;
  }
  if (lower.contains('skin')) return Icons.spa_outlined;
  if (lower.contains('hair')) return Icons.face_retouching_natural_outlined;
  if (lower.contains('baby')) return Icons.child_friendly_outlined;
  return Icons.local_pharmacy_outlined;
}
