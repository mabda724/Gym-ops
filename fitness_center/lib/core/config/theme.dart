import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App Design System
///
/// Based on ui-ux-pro-max + impeccable rules:
/// - OKLCH-inspired perceptual color palette
/// - Tinted neutrals (emerald-tinted for cohesion)
/// - 60-30-10 visual weight rule
/// - 4pt spacing base
/// - Dark mode: lighter surfaces for depth (no shadows)
/// - Modular typography scale with weight hierarchy
/// - Motion: 150-300ms ease-out-quart curves

class AppColors {
  // ═══════════════════════════════════════════════════════════════
  // DARK THEME - Deep cinematic (no pure black, tinted neutrals)
  // Background: #06080D (very deep, near-black with blue tint)
  // Surfaces: progressively lighter for depth
  // ═══════════════════════════════════════════════════════════════
  static const darkBg = Color(0xFF06080D);           // deep cinematic bg
  static const darkSurface = Color(0xFF0F1219);      // card/panel surface
  static const darkSurface2 = Color(0xFF161A22);     // elevated surface
  static const darkSurface3 = Color(0xFF1E232C);     // highest elevation
  static const darkBorder = Color(0xFF252B36);       // subtle borders
  static const darkBorderLight = Color(0xFF303845);  // emphasis borders

  // ═══════════════════════════════════════════════════════════════
  // LIGHT THEME - Clean, desaturated
  // ═══════════════════════════════════════════════════════════════
  static const lightBg = Color(0xFFF5F6F8);          // ~96% - warm off-white
  static const lightSurface = Color(0xFFFFFFFF);      // pure white
  static const lightSurface2 = Color(0xFFF8F9FB);     // ~98% - subtle elevation
  static const lightSurface3 = Color(0xFFEEF0F4);     // ~94% - higher elevation
  static const lightBorder = Color(0xFFE2E5EA);       // ~90% - borders
  static const lightBorderLight = Color(0xFFD4D8DF);  // ~85% - emphasis borders

  // ═══════════════════════════════════════════════════════════════
  // ACCENT - Emerald (brand color)
  // Used sparingly: CTAs, active states, key indicators
  // ═══════════════════════════════════════════════════════════════
  static const accent = Color(0xFF10B981);            // primary accent
  static const accentDark = Color(0xFF059669);        // hover/pressed
  static const accentLight = Color(0xFF34D399);       // lighter variant
  static const accentGlow = Color(0x1A10B981);        // 10% opacity for glow

  // Secondary - Slate blue
  static const accent2 = Color(0xFF6366F1);
  static const accent2Dark = Color(0xFF4F46E5);
  static const accent2Glow = Color(0x1A6366F1);

  // Semantic colors
  static const warm = Color(0xFFF59E0B);             // amber - warnings
  static const warmGlow = Color(0x1AF59E0B);
  static const blue = Color(0xFF3B82F6);             // info
  static const blueGlow = Color(0x1A3B82F6);
  static const purple = Color(0xFF8B5CF6);           // insights
  static const purpleGlow = Color(0x1A8B5CF6);
  static const red = Color(0xFFEF4444);              // errors/danger
  static const redGlow = Color(0x1AEF4444);

  // ═══════════════════════════════════════════════════════════════
  // GRADIENTS - Subtle, not decorative
  // ═══════════════════════════════════════════════════════════════
  static const accentGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const blueGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const purpleGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const warmGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  // ═══════════════════════════════════════════════════════════════
  // TEXT HIERARCHY - 3 levels max per theme
  // ═══════════════════════════════════════════════════════════════
  // Dark mode text (light on dark, high contrast for deep bg)
  static const darkText = Color(0xFFF0F2F5);         // primary - bright white
  static const darkText2 = Color(0xFF9CA3AF);        // secondary - 63% lightness
  static const darkText3 = Color(0xFF6B7280);        // tertiary - 45% lightness

  // Light mode text (dark on light)
  static const lightText = Color(0xFF111827);        // primary - 9% lightness
  static const lightText2 = Color(0xFF4B5563);       // secondary - 35%
  static const lightText3 = Color(0xFF9CA3AF);       // tertiary - 63%

  // ═══════════════════════════════════════════════════════════════
  // ELEVATION - Dark mode uses lighter surfaces + colored glows
  // ═══════════════════════════════════════════════════════════════
  static List<BoxShadow> get darkShadow => [
    BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, 8)),
  ];
  static List<BoxShadow> get darkShadowSm => [
    BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4)),
  ];
  static List<BoxShadow> get lightShadow => [
    BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.06), blurRadius: 24, offset: const Offset(0, 8)),
  ];
  static List<BoxShadow> get lightShadowSm => [
    BoxShadow(color: const Color(0xFF000000).withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4)),
  ];
  static List<BoxShadow> glowShadow(Color color) => [
    BoxShadow(color: color.withValues(alpha: 0.15), blurRadius: 24, offset: const Offset(0, 4)),
    BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 48, offset: const Offset(0, 0)),
  ];
  static List<BoxShadow> glowShadowSm(Color color) => [
    BoxShadow(color: color.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 2)),
  ];
}

/// Motion constants - impeccable rules
/// Duration: 100-150ms instant, 200-300ms state, 300-500ms layout
/// Easing: ease-out-quart for entering, ease-in for exiting
class AppMotion {
  static const Duration instant = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration entrance = Duration(milliseconds: 450);

  // Easing curves - impeccable reference
  static const Curve easeOutQuart = Curves.easeOutQuart;     // entering elements
  static const Curve easeInQuart = Curves.easeInQuart;       // exiting elements
  static const Curve easeInOut = Curves.easeInOut;           // state toggles
  static const Curve spring = Curves.elasticOut;             // subtle bounce (use sparingly)
}

/// Spacing constants - 4pt base system
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;
  static const double massive = 64;
}

class AppTheme {
  static ThemeData dark() {
    final textTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
      // Modular scale: 0.75, 0.875, 1, 1.25, 1.5, 2, 3 (major third)
      displayLarge: GoogleFonts.inter(color: AppColors.darkText, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1.0, height: 1.1),
      displayMedium: GoogleFonts.inter(color: AppColors.darkText, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.2),
      displaySmall: GoogleFonts.inter(color: AppColors.darkText, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3, height: 1.3),
      headlineLarge: GoogleFonts.inter(color: AppColors.darkText, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2, height: 1.3),
      headlineMedium: GoogleFonts.inter(color: AppColors.darkText, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
      headlineSmall: GoogleFonts.inter(color: AppColors.darkText, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
      titleLarge: GoogleFonts.inter(color: AppColors.darkText, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
      titleMedium: GoogleFonts.inter(color: AppColors.darkText2, fontSize: 13, fontWeight: FontWeight.w500, height: 1.5),
      titleSmall: GoogleFonts.inter(color: AppColors.darkText2, fontSize: 12, fontWeight: FontWeight.w500, height: 1.5),
      bodyLarge: GoogleFonts.inter(color: AppColors.darkText, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5),
      bodyMedium: GoogleFonts.inter(color: AppColors.darkText2, fontSize: 13, fontWeight: FontWeight.w400, height: 1.5),
      bodySmall: GoogleFonts.inter(color: AppColors.darkText3, fontSize: 12, fontWeight: FontWeight.w400, height: 1.5),
      labelLarge: GoogleFonts.inter(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600, height: 1.4),
      labelMedium: GoogleFonts.inter(color: AppColors.darkText2, fontSize: 11, fontWeight: FontWeight.w500, height: 1.4),
      labelSmall: GoogleFonts.inter(color: AppColors.darkText3, fontSize: 10, fontWeight: FontWeight.w500, height: 1.4, letterSpacing: 0.5),
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      primaryColor: AppColors.accent,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.accent2,
        surface: AppColors.darkSurface,
        error: AppColors.red,
        onPrimary: AppColors.darkBg,
        onSecondary: AppColors.darkBg,
        onSurface: AppColors.darkText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        titleTextStyle: GoogleFonts.inter(color: AppColors.darkText, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface2,
        hintStyle: GoogleFonts.inter(color: AppColors.darkText3, fontSize: 13, fontWeight: FontWeight.w400),
        labelStyle: GoogleFonts.inter(color: AppColors.darkText3, fontSize: 12, fontWeight: FontWeight.w500),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.darkBg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkText2,
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.darkBorder, width: 0.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(AppColors.darkSurface2),
        dataRowColor: WidgetStateProperty.all(Colors.transparent),
        headingTextStyle: GoogleFonts.inter(color: AppColors.darkText3, fontWeight: FontWeight.w600, fontSize: 10, letterSpacing: 0.8),
        dataTextStyle: GoogleFonts.inter(color: AppColors.darkText2, fontSize: 12),
        dividerThickness: 0.5,
        horizontalMargin: 16,
        columnSpacing: 20,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.darkBorder, thickness: 0.5, space: 0),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkSurface2,
        contentTextStyle: GoogleFonts.inter(color: AppColors.darkText, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.darkSurface3,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.darkBorder),
        ),
        textStyle: GoogleFonts.inter(color: AppColors.darkText, fontSize: 12),
      ),
    );
  }

  static ThemeData light() {
    final textTheme = GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge: GoogleFonts.inter(color: AppColors.lightText, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1.0, height: 1.1),
      displayMedium: GoogleFonts.inter(color: AppColors.lightText, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.2),
      displaySmall: GoogleFonts.inter(color: AppColors.lightText, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3, height: 1.3),
      headlineLarge: GoogleFonts.inter(color: AppColors.lightText, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2, height: 1.3),
      headlineMedium: GoogleFonts.inter(color: AppColors.lightText, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
      headlineSmall: GoogleFonts.inter(color: AppColors.lightText, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
      titleLarge: GoogleFonts.inter(color: AppColors.lightText, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
      titleMedium: GoogleFonts.inter(color: AppColors.lightText2, fontSize: 13, fontWeight: FontWeight.w500, height: 1.4),
      titleSmall: GoogleFonts.inter(color: AppColors.lightText2, fontSize: 12, fontWeight: FontWeight.w500, height: 1.4),
      bodyLarge: GoogleFonts.inter(color: AppColors.lightText, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5),
      bodyMedium: GoogleFonts.inter(color: AppColors.lightText2, fontSize: 13, fontWeight: FontWeight.w400, height: 1.5),
      bodySmall: GoogleFonts.inter(color: AppColors.lightText3, fontSize: 12, fontWeight: FontWeight.w400, height: 1.5),
      labelLarge: GoogleFonts.inter(color: const Color(0xFF059669), fontSize: 12, fontWeight: FontWeight.w600, height: 1.4),
      labelMedium: GoogleFonts.inter(color: AppColors.lightText2, fontSize: 11, fontWeight: FontWeight.w500, height: 1.4),
      labelSmall: GoogleFonts.inter(color: AppColors.lightText3, fontSize: 10, fontWeight: FontWeight.w500, height: 1.4, letterSpacing: 0.5),
    );

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      primaryColor: const Color(0xFF059669),
      textTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF059669),
        secondary: Color(0xFF6366F1),
        surface: AppColors.lightSurface,
        error: Color(0xFFDC2626),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.lightText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightSurface,
        foregroundColor: AppColors.lightText,
        elevation: 0,
        titleTextStyle: GoogleFonts.inter(color: AppColors.lightText, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface2,
        hintStyle: GoogleFonts.inter(color: AppColors.lightText3, fontSize: 13),
        labelStyle: GoogleFonts.inter(color: AppColors.lightText3, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF059669), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF059669),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lightText2,
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.lightBorder, width: 0.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(AppColors.lightSurface2),
        dataRowColor: WidgetStateProperty.all(Colors.transparent),
        headingTextStyle: GoogleFonts.inter(color: AppColors.lightText3, fontWeight: FontWeight.w600, fontSize: 10, letterSpacing: 0.8),
        dataTextStyle: GoogleFonts.inter(color: AppColors.lightText2, fontSize: 12),
        dividerThickness: 0.5,
        horizontalMargin: 16,
        columnSpacing: 20,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.lightBorder, thickness: 0.5, space: 0),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.lightSurface2,
        contentTextStyle: GoogleFonts.inter(color: AppColors.lightText, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        behavior: SnackBarBehavior.floating,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.lightBorder),
        ),
        textStyle: GoogleFonts.inter(color: AppColors.lightText, fontSize: 12),
      ),
    );
  }
}
