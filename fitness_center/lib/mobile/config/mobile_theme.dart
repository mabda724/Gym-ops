// ═══════════════════════════════════════════════════════════════
// Mobile Theme - Tuned for mobile-first UX
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MobileColors {
  // Brand
  static const primary = Color(0xFF10B981); // Emerald
  static const primaryDark = Color(0xFF059669);
  static const primaryLight = Color(0xFF34D399);

  // Accents
  static const accent = Color(0xFFF59E0B); // Amber
  static const info = Color(0xFF3B82F6);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const purple = Color(0xFF8B5CF6);

  // Dark surfaces
  static const darkBg = Color(0xFF0A0E14);
  static const darkSurface = Color(0xFF131820);
  static const darkSurface2 = Color(0xFF1B2230);
  static const darkSurface3 = Color(0xFF252D3D);
  static const darkBorder = Color(0xFF2A3445);
  static const darkText = Color(0xFFF0F2F5);
  static const darkText2 = Color(0xFFB0B7C3);
  static const darkText3 = Color(0xFF7B8493);

  // Light surfaces
  static const lightBg = Color(0xFFF6F7F9);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurface2 = Color(0xFFF8F9FB);
  static const lightSurface3 = Color(0xFFEEF0F4);
  static const lightBorder = Color(0xFFE2E5EA);
  static const lightText = Color(0xFF111827);
  static const lightText2 = Color(0xFF4B5563);
  static const lightText3 = Color(0xFF9CA3AF);

  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const headerGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static const warmGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
}

class MobileTheme {
  static ThemeData dark() {
    final textTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.15),
      displayMedium: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4, height: 1.2),
      displaySmall: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 18, fontWeight: FontWeight.w700, height: 1.3),
      headlineLarge: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 17, fontWeight: FontWeight.w700, height: 1.3),
      headlineMedium: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
      headlineSmall: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
      titleLarge: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
      titleMedium: GoogleFonts.inter(color: MobileColors.darkText2, fontSize: 13, fontWeight: FontWeight.w500, height: 1.5),
      titleSmall: GoogleFonts.inter(color: MobileColors.darkText2, fontSize: 12, fontWeight: FontWeight.w500, height: 1.5),
      bodyLarge: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5),
      bodyMedium: GoogleFonts.inter(color: MobileColors.darkText2, fontSize: 13, fontWeight: FontWeight.w400, height: 1.5),
      bodySmall: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 12, fontWeight: FontWeight.w400, height: 1.5),
      labelLarge: GoogleFonts.inter(color: MobileColors.primary, fontSize: 12, fontWeight: FontWeight.w600, height: 1.4),
      labelMedium: GoogleFonts.inter(color: MobileColors.darkText2, fontSize: 11, fontWeight: FontWeight.w500, height: 1.4),
      labelSmall: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 10, fontWeight: FontWeight.w500, height: 1.4, letterSpacing: 0.5),
    );

    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: MobileColors.darkBg,
      primaryColor: MobileColors.primary,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: MobileColors.primary,
        secondary: MobileColors.purple,
        surface: MobileColors.darkSurface,
        error: MobileColors.danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: MobileColors.darkText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MobileColors.darkSurface,
        foregroundColor: MobileColors.darkText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 16, fontWeight: FontWeight.w700),
        iconTheme: const IconThemeData(color: MobileColors.darkText),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: MobileColors.darkSurface,
        selectedItemColor: MobileColors.primary,
        unselectedItemColor: MobileColors.darkText3,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MobileColors.darkSurface2,
        hintStyle: GoogleFonts.inter(color: MobileColors.darkText3, fontSize: 14),
        labelStyle: GoogleFonts.inter(color: MobileColors.darkText2, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MobileColors.darkBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MobileColors.darkBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MobileColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MobileColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MobileColors.darkText2,
          side: const BorderSide(color: MobileColors.darkBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 14),
        ),
      ),
      cardTheme: CardThemeData(
        color: MobileColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: MobileColors.darkBorder, width: 0.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MobileColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(color: MobileColors.darkBorder, thickness: 0.5, space: 0),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MobileColors.darkSurface2,
        contentTextStyle: GoogleFonts.inter(color: MobileColors.darkText, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MobileColors.darkSurface2,
        selectedColor: MobileColors.primary.withValues(alpha: 0.18),
        labelStyle: GoogleFonts.inter(color: MobileColors.darkText2, fontSize: 12, fontWeight: FontWeight.w500),
        side: const BorderSide(color: MobileColors.darkBorder, width: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static ThemeData light() {
    final textTheme = GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.15),
      displayMedium: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4, height: 1.2),
      displaySmall: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 18, fontWeight: FontWeight.w700, height: 1.3),
      headlineLarge: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 17, fontWeight: FontWeight.w700, height: 1.3),
      headlineMedium: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
      headlineSmall: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
      titleLarge: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
      titleMedium: GoogleFonts.inter(color: MobileColors.lightText2, fontSize: 13, fontWeight: FontWeight.w500, height: 1.5),
      titleSmall: GoogleFonts.inter(color: MobileColors.lightText2, fontSize: 12, fontWeight: FontWeight.w500, height: 1.5),
      bodyLarge: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5),
      bodyMedium: GoogleFonts.inter(color: MobileColors.lightText2, fontSize: 13, fontWeight: FontWeight.w400, height: 1.5),
      bodySmall: GoogleFonts.inter(color: MobileColors.lightText3, fontSize: 12, fontWeight: FontWeight.w400, height: 1.5),
      labelLarge: GoogleFonts.inter(color: MobileColors.primaryDark, fontSize: 12, fontWeight: FontWeight.w600, height: 1.4),
      labelMedium: GoogleFonts.inter(color: MobileColors.lightText2, fontSize: 11, fontWeight: FontWeight.w500, height: 1.4),
      labelSmall: GoogleFonts.inter(color: MobileColors.lightText3, fontSize: 10, fontWeight: FontWeight.w500, height: 1.4, letterSpacing: 0.5),
    );

    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: MobileColors.lightBg,
      primaryColor: MobileColors.primaryDark,
      textTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: MobileColors.primaryDark,
        secondary: MobileColors.purple,
        surface: MobileColors.lightSurface,
        error: Color(0xFFDC2626),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: MobileColors.lightText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MobileColors.lightSurface,
        foregroundColor: MobileColors.lightText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 16, fontWeight: FontWeight.w700),
        iconTheme: const IconThemeData(color: MobileColors.lightText),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: MobileColors.lightSurface,
        selectedItemColor: MobileColors.primaryDark,
        unselectedItemColor: MobileColors.lightText3,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MobileColors.lightSurface2,
        hintStyle: GoogleFonts.inter(color: MobileColors.lightText3, fontSize: 14),
        labelStyle: GoogleFonts.inter(color: MobileColors.lightText2, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MobileColors.lightBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MobileColors.lightBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MobileColors.primaryDark, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MobileColors.primaryDark,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MobileColors.lightText2,
          side: const BorderSide(color: MobileColors.lightBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 14),
        ),
      ),
      cardTheme: CardThemeData(
        color: MobileColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: MobileColors.lightBorder, width: 0.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MobileColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(color: MobileColors.lightBorder, thickness: 0.5, space: 0),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MobileColors.lightSurface2,
        contentTextStyle: GoogleFonts.inter(color: MobileColors.lightText, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MobileColors.lightSurface2,
        selectedColor: MobileColors.primary.withValues(alpha: 0.15),
        labelStyle: GoogleFonts.inter(color: MobileColors.lightText2, fontSize: 12, fontWeight: FontWeight.w500),
        side: const BorderSide(color: MobileColors.lightBorder, width: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
