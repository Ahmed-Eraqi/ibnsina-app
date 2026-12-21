import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Nunito typography scale from docs/design_system.html.
/// Headings/names use 1.25 line height; body copy uses 1.5 for readability.
class AppText {
  AppText._();

  static TextStyle get display => GoogleFonts.nunito(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: AppColors.text,
      );

  static TextStyle get title => GoogleFonts.nunito(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: AppColors.text,
      );

  static TextStyle get heading => GoogleFonts.nunito(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AppColors.text,
      );

  static TextStyle get body => GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.text,
      );

  static TextStyle get bodyStrong => GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AppColors.text,
      );

  static TextStyle get label => GoogleFonts.nunito(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AppColors.textSecondary,
      );

  static TextStyle get caption => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AppColors.textSecondary,
      );

  static TextStyle get price => GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: AppColors.primary,
      );

  static TextStyle get button => GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AppColors.surface,
      );

  static TextStyle get badge => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AppColors.text,
      );
}
