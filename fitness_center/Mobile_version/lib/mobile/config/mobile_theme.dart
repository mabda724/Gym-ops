// ═══════════════════════════════════════════════════════════════
// Mobile Theme — Enhanced with Impeccable Design Standards
// Lime/Yellow accent with improved accessibility, contrast, and rhythm
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MobileColors {
  // Brand — Lime accent (impeccable: tinted neutrals toward brand hue)
  static const primary = Color(0xFFD4FF00);
  static const primaryDark = Color(0xFFA3C700);
  static const primaryLight = Color(0xFFE8FF66);
  static const primaryMuted = Color(0xFFB8D632);

  // Accents (impeccable: committed color strategy)
  static const accent = Color(0xFFD4FF00);
  static const info = Color(0xFF7BD0FF);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFFF5A5F);
  static const purple = Color(0xFF8B5CF6);

  // Dark surfaces (pure black/gray, no blue tint)
  static const darkBg = Color(0xFF0A0A0A);
  static const darkSurface = Color(0xFF141414);
  static const darkSurface2 = Color(0xFF1E1E1E);
  static const darkSurface3 = Color(0xFF282828);
  static const darkBorder = Color(0xFF333333);
  static const darkText = Color(0xFFE8F0FC); // Higher contrast
  static const darkText2 = Color(0xFFB8C4D4);
  static const darkText3 = Color(0xFF788AA0);
  static const darkTextOnPrimary = Color(0xFF0A0A0A);

  // Light surfaces (impeccable: tinted neutrals, no pure white)
  // Neutrals subtly tinted toward lime for brand cohesion
  static const lightBg = Color(0xFFF8F9FA);
  static const lightSurface = Color(0xFFFCFDFD); // Not pure white
  static const lightSurface2 = Color(0xFFF5F6F8);
  static const lightSurface3 = Color(0xFFEEF0F4);
  static const lightBorder = Color(0xFFE0E5EA);
  static const lightText = Color(0xFF1A1F2E); // Not pure black
  static const lightText2 = Color(0xFF4A5568);
  static const lightText3 = Color(0xFF8A95A8);

  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFFD4FF00), Color(0xFFA3C700)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const headerGradient = LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF0A0A0A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const warmGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Frontend-Design: Gradient mesh for depth and atmosphere
  static const meshGradient = LinearGradient(
    colors: [Color(0xFFD4FF00), Color(0xFFB8D632), Color(0xFF9CB964)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment(-0.8, -0.6),
    end: Alignment(0.8, 0.6),
  );

  // Frontend-Design: Subtle noise texture overlay effect
  static const noiseOverlay = Color(0x0A000000); // Very subtle black overlay

  // Frontend-Design: Atmospheric glow for depth
  static const glowGradient = RadialGradient(
    colors: [Color(0x1AD4FF00), Color(0x0A1A1A1A), Color(0x000A0A0A)],
    stops: [0.0, 0.6, 1.0],
    center: Alignment(-0.3, -0.5),
    radius: 1.0,
  );
}

class MobileTheme {
  static ThemeData dark() {
    // Frontend-Design: Distinctive typography with characterful font pairing
    // Display: Space Grotesk (bold, geometric, memorable)
    // Body: Outfit (clean, modern, readable)
    // This creates a distinctive aesthetic rather than generic Inter/Roboto
    final textTheme =
        GoogleFonts.spaceGroteskTextTheme(ThemeData.dark().textTheme).copyWith(
          displayLarge: GoogleFonts.spaceGrotesk(
            color: MobileColors.darkText,
            fontSize: 32,
            fontWeight: FontWeight.w700, // Space Grotesk is naturally bold
            letterSpacing: -1.2,
            height: 1.1,
          ),
          displayMedium: GoogleFonts.spaceGrotesk(
            color: MobileColors.darkText,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
            height: 1.15,
          ),
          displaySmall: GoogleFonts.spaceGrotesk(
            color: MobileColors.darkText,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            height: 1.2,
          ),
          headlineLarge: GoogleFonts.spaceGrotesk(
            color: MobileColors.darkText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
          headlineMedium: GoogleFonts.spaceGrotesk(
            color: MobileColors.darkText,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
          headlineSmall: GoogleFonts.spaceGrotesk(
            color: MobileColors.darkText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          titleLarge: GoogleFonts.outfit(
            color: MobileColors.darkText,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          titleMedium: GoogleFonts.outfit(
            color: MobileColors.darkText2,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
          titleSmall: GoogleFonts.outfit(
            color: MobileColors.darkText2,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            height: 1.45,
          ),
          bodyLarge: GoogleFonts.outfit(
            color: MobileColors.darkText,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.55,
          ),
          bodyMedium: GoogleFonts.outfit(
            color: MobileColors.darkText2,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.6,
          ),
          bodySmall: GoogleFonts.outfit(
            color: MobileColors.darkText3,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 1.55,
          ),
          labelLarge: GoogleFonts.spaceGrotesk(
            color: MobileColors.primary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
          labelMedium: GoogleFonts.outfit(
            color: MobileColors.darkText2,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          labelSmall: GoogleFonts.outfit(
            color: MobileColors.darkText3,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.4,
            letterSpacing: 0.2,
          ),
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
        onPrimary: Color(0xFF0A0A0A),
        onSecondary: Colors.white,
        onSurface: MobileColors.darkText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MobileColors.darkBg,
        foregroundColor: MobileColors.darkText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          color: MobileColors.darkText,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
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
        fillColor: MobileColors.darkSurface,
        hintStyle: GoogleFonts.outfit(
          color: MobileColors.darkText3,
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.outfit(
          color: MobileColors.darkText2,
          fontSize: 13,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: MobileColors.darkBorder,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: MobileColors.darkBorder,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MobileColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MobileColors.primary,
          foregroundColor: const Color(0xFF0A0A0A),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MobileColors.darkText2,
          side: const BorderSide(color: MobileColors.darkBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: MobileColors.darkSurface2,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: MobileColors.darkBorder, width: 0.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MobileColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(
        color: MobileColors.darkBorder,
        thickness: 0.5,
        space: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MobileColors.darkSurface2,
        contentTextStyle: GoogleFonts.outfit(
          color: MobileColors.darkText,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MobileColors.darkSurface2,
        selectedColor: MobileColors.primary.withValues(alpha: 0.15),
        labelStyle: GoogleFonts.outfit(
          color: MobileColors.darkText2,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        side: const BorderSide(color: MobileColors.darkBorder, width: 0.5),
      ),
    );
  }

  static ThemeData light() {
    final textTheme =
        GoogleFonts.spaceGroteskTextTheme(ThemeData.light().textTheme).copyWith(
          displayLarge: GoogleFonts.spaceGrotesk(
            color: MobileColors.lightText,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1.15,
          ),
          displayMedium: GoogleFonts.spaceGrotesk(
            color: MobileColors.lightText,
            fontSize: 25,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            height: 1.2,
          ),
          displaySmall: GoogleFonts.spaceGrotesk(
            color: MobileColors.lightText,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
          headlineLarge: GoogleFonts.spaceGrotesk(
            color: MobileColors.lightText,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
          headlineMedium: GoogleFonts.spaceGrotesk(
            color: MobileColors.lightText,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          headlineSmall: GoogleFonts.spaceGrotesk(
            color: MobileColors.lightText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          titleLarge: GoogleFonts.outfit(
            color: MobileColors.lightText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          titleMedium: GoogleFonts.outfit(
            color: MobileColors.lightText2,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
          titleSmall: GoogleFonts.outfit(
            color: MobileColors.lightText2,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
          bodyLarge: GoogleFonts.outfit(
            color: MobileColors.lightText,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
          bodyMedium: GoogleFonts.outfit(
            color: MobileColors.lightText2,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
          bodySmall: GoogleFonts.outfit(
            color: MobileColors.lightText3,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
          labelLarge: GoogleFonts.spaceGrotesk(
            color: MobileColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          labelMedium: GoogleFonts.outfit(
            color: MobileColors.lightText2,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
          labelSmall: GoogleFonts.outfit(
            color: MobileColors.lightText3,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            height: 1.4,
            letterSpacing: 0.5,
          ),
        );

    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: MobileColors.lightBg,
      primaryColor: MobileColors.primary,
      textTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: MobileColors.primary,
        secondary: MobileColors.purple,
        surface: MobileColors.lightSurface,
        error: MobileColors.danger,
        onPrimary: Color(0xFF051424),
        onSecondary: Colors.white,
        onSurface: MobileColors.lightText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: MobileColors.lightBg,
        foregroundColor: MobileColors.lightText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          color: MobileColors.lightText,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: MobileColors.lightText),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: MobileColors.lightSurface,
        selectedItemColor: MobileColors.primary,
        unselectedItemColor: MobileColors.lightText3,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MobileColors.lightSurface,
        hintStyle: GoogleFonts.outfit(
          color: MobileColors.lightText3,
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.outfit(
          color: MobileColors.lightText2,
          fontSize: 13,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: MobileColors.lightBorder,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: MobileColors.lightBorder,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MobileColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MobileColors.primary,
          foregroundColor: const Color(0xFF0A0A0A),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MobileColors.lightText2,
          side: const BorderSide(color: MobileColors.lightBorder, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: MobileColors.lightSurface2,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: MobileColors.lightBorder, width: 0.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MobileColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(
        color: MobileColors.lightBorder,
        thickness: 0.5,
        space: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MobileColors.lightSurface2,
        contentTextStyle: GoogleFonts.outfit(
          color: MobileColors.lightText,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MobileColors.lightSurface2,
        selectedColor: MobileColors.primary.withValues(alpha: 0.15),
        labelStyle: GoogleFonts.outfit(
          color: MobileColors.lightText2,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        side: const BorderSide(color: MobileColors.lightBorder, width: 0.5),
      ),
    );
  }
}
