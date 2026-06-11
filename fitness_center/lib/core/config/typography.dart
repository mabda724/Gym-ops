import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme.dart';

/// Standardized typography hierarchy
class AppTypography {
  // ─── Dark Mode ──────────────────────────────────────────
  static TextStyle displayLargeDark = GoogleFonts.inter(
    color: AppColors.darkText, fontSize: 32, fontWeight: FontWeight.w800,
    letterSpacing: -1.0, height: 1.1,
  );
  static TextStyle displayMediumDark = GoogleFonts.inter(
    color: AppColors.darkText, fontSize: 24, fontWeight: FontWeight.w700,
    letterSpacing: -0.5, height: 1.2,
  );
  static TextStyle headingDark = GoogleFonts.inter(
    color: AppColors.darkText, fontSize: 18, fontWeight: FontWeight.w700,
    letterSpacing: -0.3, height: 1.3,
  );
  static TextStyle titleDark = GoogleFonts.inter(
    color: AppColors.darkText, fontSize: 14, fontWeight: FontWeight.w600,
    height: 1.4,
  );
  static TextStyle titleMediumDark = GoogleFonts.inter(
    color: AppColors.darkText2, fontSize: 13, fontWeight: FontWeight.w500,
    height: 1.4,
  );
  static TextStyle bodyDark = GoogleFonts.inter(
    color: AppColors.darkText, fontSize: 14, fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static TextStyle bodyMediumDark = GoogleFonts.inter(
    color: AppColors.darkText2, fontSize: 13, fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static TextStyle captionDark = GoogleFonts.inter(
    color: AppColors.darkText3, fontSize: 12, fontWeight: FontWeight.w400,
    height: 1.4,
  );
  static TextStyle labelDark = GoogleFonts.inter(
    color: AppColors.darkText3, fontSize: 10, fontWeight: FontWeight.w600,
    letterSpacing: 0.8, height: 1.4,
  );

  // ─── Light Mode ─────────────────────────────────────────
  static TextStyle displayLargeLight = GoogleFonts.inter(
    color: AppColors.lightText, fontSize: 32, fontWeight: FontWeight.w800,
    letterSpacing: -1.0, height: 1.1,
  );
  static TextStyle displayMediumLight = GoogleFonts.inter(
    color: AppColors.lightText, fontSize: 24, fontWeight: FontWeight.w700,
    letterSpacing: -0.5, height: 1.2,
  );
  static TextStyle headingLight = GoogleFonts.inter(
    color: AppColors.lightText, fontSize: 18, fontWeight: FontWeight.w700,
    letterSpacing: -0.3, height: 1.3,
  );
  static TextStyle titleLight = GoogleFonts.inter(
    color: AppColors.lightText, fontSize: 14, fontWeight: FontWeight.w600,
    height: 1.4,
  );
  static TextStyle titleMediumLight = GoogleFonts.inter(
    color: AppColors.lightText2, fontSize: 13, fontWeight: FontWeight.w500,
    height: 1.4,
  );
  static TextStyle bodyLight = GoogleFonts.inter(
    color: AppColors.lightText, fontSize: 14, fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static TextStyle bodyMediumLight = GoogleFonts.inter(
    color: AppColors.lightText2, fontSize: 13, fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static TextStyle captionLight = GoogleFonts.inter(
    color: AppColors.lightText3, fontSize: 12, fontWeight: FontWeight.w400,
    height: 1.4,
  );
  static TextStyle labelLight = GoogleFonts.inter(
    color: AppColors.lightText3, fontSize: 10, fontWeight: FontWeight.w600,
    letterSpacing: 0.8, height: 1.4,
  );

  // ─── Context-aware getters ──────────────────────────────
  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static TextStyle displayLarge(BuildContext context) =>
      _isDark(context) ? displayLargeDark : displayLargeLight;
  static TextStyle displayMedium(BuildContext context) =>
      _isDark(context) ? displayMediumDark : displayMediumLight;
  static TextStyle heading(BuildContext context) =>
      _isDark(context) ? headingDark : headingLight;
  static TextStyle title(BuildContext context) =>
      _isDark(context) ? titleDark : titleLight;
  static TextStyle titleMedium(BuildContext context) =>
      _isDark(context) ? titleMediumDark : titleMediumLight;
  static TextStyle body(BuildContext context) =>
      _isDark(context) ? bodyDark : bodyLight;
  static TextStyle bodyMedium(BuildContext context) =>
      _isDark(context) ? bodyMediumDark : bodyMediumLight;
  static TextStyle caption(BuildContext context) =>
      _isDark(context) ? captionDark : captionLight;
  static TextStyle label(BuildContext context) =>
      _isDark(context) ? labelDark : labelLight;
}
