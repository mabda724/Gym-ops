import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Cinematic Design System
/// 
/// Features:
/// - Dynamic lighting effects with animated gradients
/// - Deep cinematic backgrounds with vibrant accents
/// - Glassmorphism with blur and transparency
/// - Particle effects and ambient lighting
/// - Smooth cinematic animations
/// - Neon glow effects
/// - Modern futuristic aesthetic

class CinematicColors {
  // ═══════════════════════════════════════════════════════════════
  // CINEMATIC DARK THEME - Deep space with dynamic lighting
  // ═══════════════════════════════════════════════════════════════
  static const cinematicBg = Color(0xFF0A0E1A);           // Deep space blue-black
  static const cinematicSurface = Color(0xFF121826);       // Glass surface
  static const cinematicSurface2 = Color(0xFF1A2235);      // Elevated glass
  static const cinematicSurface3 = Color(0xFF242E45);      // Highest elevation
  static const cinematicBorder = Color(0xFF2D3852);       // Subtle borders
  static const cinematicBorderLight = Color(0xFF3E4B6B);  // Emphasis borders

  // ═══════════════════════════════════════════════════════════════
  // CINEMATIC LIGHT THEME - Clean with subtle lighting
  // ═══════════════════════════════════════════════════════════════
  static const cinematicLightBg = Color(0xFFF0F2F8);       // Soft cinematic light
  static const cinematicLightSurface = Color(0xFFFFFFFF);   // Pure glass
  static const cinematicLightSurface2 = Color(0xFFF5F7FC);  // Subtle elevation
  static const cinematicLightSurface3 = Color(0xFFE8ECF5);  // Higher elevation
  static const cinematicLightBorder = Color(0xFFD0D6E0);    // Subtle borders
  static const cinematicLightBorderLight = Color(0xFFB8C0D0); // Emphasis borders

  // ═══════════════════════════════════════════════════════════════
  // NEON ACCENTS - Vibrant cinematic colors with glow
  // ═══════════════════════════════════════════════════════════════
  static const neonCyan = Color(0xFF00D4FF);              // Electric cyan
  static const neonCyanGlow = Color(0x4000D4FF);           // Cyan glow (25%)
  
  static const neonPurple = Color(0xFF8B5CF6);             // Electric purple
  static const neonPurpleGlow = Color(0x408B5CF6);          // Purple glow (25%)
  
  static const neonPink = Color(0xFFEC4899);               // Hot pink
  static const neonPinkGlow = Color(0x40EC4899);            // Pink glow (25%)
  
  static const neonBlue = Color(0xFF3B82F6);                // Electric blue
  static const neonBlueGlow = Color(0x403B82F6);             // Blue glow (25%)
  
  static const neonGreen = Color(0xFF10B981);               // Neon green
  static const neonGreenGlow = Color(0x4010B981);           // Green glow (25%)
  
  static const neonOrange = Color(0xFFF97316);              // Neon orange
  static const neonOrangeGlow = Color(0x40F97316);          // Orange glow (25%)

  // ═══════════════════════════════════════════════════════════════
  // DYNAMIC GRADIENTS - Animated cinematic gradients
  // ═══════════════════════════════════════════════════════════════
  static const auroraGradient = LinearGradient(
    colors: [Color(0xFF00D4FF), Color(0xFF8B5CF6), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );
  
  static const sunsetGradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFEC4899), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );
  
  static const oceanGradient = LinearGradient(
    colors: [Color(0xFF00D4FF), Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );
  
  static const forestGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF00D4FF), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );

  // ═══════════════════════════════════════════════════════════════
  // TEXT HIERARCHY - Cinematic typography
  // ═══════════════════════════════════════════════════════════════
  // Dark mode text
  static const cinematicDarkText = Color(0xFFFFFFFF);       // Pure white
  static const cinematicDarkText2 = Color(0xFFE0E5EC);      // Soft white
  static const cinematicDarkText3 = Color(0xFFA0AAB8);      // Muted gray

  // Light mode text
  static const cinematicLightText = Color(0xFF0A0E1A);      // Deep dark
  static const cinematicLightText2 = Color(0xFF2D3852);      // Soft dark
  static const cinematicLightText3 = Color(0xFF6B7280);      // Muted gray

  // ═══════════════════════════════════════════════════════════════
  // CINEMATIC EFFECTS - Glows, blurs, shadows
  // ═══════════════════════════════════════════════════════════════
  static List<BoxShadow> get cinematicShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.5),
      blurRadius: 40,
      offset: const Offset(0, 20),
      spreadRadius: -10,
    ),
    BoxShadow(
      color: const Color(0xFF00D4FF).withValues(alpha: 0.1),
      blurRadius: 60,
      offset: const Offset(0, 0),
      spreadRadius: -20,
    ),
  ];
  
  static List<BoxShadow> get cinematicShadowSm => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.3),
      blurRadius: 20,
      offset: const Offset(0, 10),
      spreadRadius: -5,
    ),
  ];
  
  static List<BoxShadow> neonGlow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.4),
      blurRadius: 30,
      offset: const Offset(0, 0),
      spreadRadius: 5,
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.2),
      blurRadius: 60,
      offset: const Offset(0, 0),
      spreadRadius: 10,
    ),
  ];
  
  static List<BoxShadow> neonGlowSm(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.3),
      blurRadius: 15,
      offset: const Offset(0, 0),
      spreadRadius: 3,
    ),
  ];
}

/// Cinematic Motion - Smooth, dramatic animations
class CinematicMotion {
  static const Duration instant = Duration(milliseconds: 150);
  static const Duration fast = Duration(milliseconds: 250);
  static const Duration normal = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration cinematic = Duration(milliseconds: 800);
  static const Duration epic = Duration(milliseconds: 1200);

  static const Curve cinematicEase = Cubic(0.4, 0.0, 0.2, 1.0);
  static const Curve dramaticEase = Cubic(0.25, 0.1, 0.25, 1.0);
  static const Curve smoothEase = Cubic(0.65, 0.0, 0.35, 1.0);
  static const Curve bounceEase = Cubic(0.68, -0.55, 0.265, 1.55);
}

/// Cinematic Spacing - Generous, dramatic spacing
class CinematicSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double base = 24;
  static const double lg = 32;
  static const double xl = 48;
  static const double xxl = 64;
  static const double xxxl = 96;
  static const double huge = 128;
  static const double massive = 192;
}

class CinematicTheme {
  static ThemeData dark() {
    final textTheme = GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText,
        fontSize: 48,
        fontWeight: FontWeight.w800,
        letterSpacing: -2.0,
        height: 1.1,
      ),
      displayMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        height: 1.2,
      ),
      displaySmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
        height: 1.3,
      ),
      headlineLarge: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.3,
      ),
      headlineMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      headlineSmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      titleLarge: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      titleMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText2,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
      titleSmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText2,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
      bodyLarge: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText2,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodySmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText3,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      labelLarge: GoogleFonts.outfit(
        color: CinematicColors.neonCyan,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.5,
      ),
      labelMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText2,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
      labelSmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicDarkText3,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.5,
      ),
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: CinematicColors.cinematicBg,
      primaryColor: CinematicColors.neonCyan,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: CinematicColors.neonCyan,
        secondary: CinematicColors.neonPurple,
        surface: CinematicColors.cinematicSurface,
        error: CinematicColors.neonPink,
        onPrimary: CinematicColors.cinematicBg,
        onSecondary: CinematicColors.cinematicBg,
        onSurface: CinematicColors.cinematicDarkText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: CinematicColors.cinematicSurface.withValues(alpha: 0.8),
        foregroundColor: CinematicColors.cinematicDarkText,
        elevation: 0,
        shadowColor: Colors.transparent,
        titleTextStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicDarkText,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CinematicColors.cinematicSurface2.withValues(alpha: 0.6),
        hintStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicDarkText3,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicDarkText3,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CinematicColors.neonCyan, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CinematicColors.neonCyan,
          foregroundColor: CinematicColors.cinematicBg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.5,
          ),
          shadowColor: CinematicColors.neonCyanGlow,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CinematicColors.cinematicDarkText2,
          side: const BorderSide(color: CinematicColors.cinematicBorder, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: CinematicColors.cinematicSurface.withValues(alpha: 0.6),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CinematicColors.cinematicBorder, width: 0.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CinematicColors.cinematicSurface.withValues(alpha: 0.9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: CinematicColors.cinematicBorder,
        thickness: 0.5,
        space: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CinematicColors.cinematicSurface2.withValues(alpha: 0.9),
        contentTextStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicDarkText,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: CinematicColors.cinematicSurface3.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CinematicColors.cinematicBorder),
        ),
        textStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicDarkText,
          fontSize: 13,
        ),
      ),
    );
  }

  static ThemeData light() {
    final textTheme = GoogleFonts.outfitTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText,
        fontSize: 48,
        fontWeight: FontWeight.w800,
        letterSpacing: -2.0,
        height: 1.1,
      ),
      displayMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        height: 1.2,
      ),
      displaySmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
        height: 1.3,
      ),
      headlineLarge: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.3,
      ),
      headlineMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      headlineSmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      titleLarge: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
      titleMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText2,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
      titleSmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText2,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
      bodyLarge: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText2,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodySmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText3,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      labelLarge: GoogleFonts.outfit(
        color: const Color(0xFF0091B2),
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.5,
      ),
      labelMedium: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText2,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ),
      labelSmall: GoogleFonts.outfit(
        color: CinematicColors.cinematicLightText3,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.5,
      ),
    );

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: CinematicColors.cinematicLightBg,
      primaryColor: const Color(0xFF0091B2),
      textTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF0091B2),
        secondary: Color(0xFF8B5CF6),
        surface: CinematicColors.cinematicLightSurface,
        error: Color(0xFFDC2626),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: CinematicColors.cinematicLightText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: CinematicColors.cinematicLightSurface.withValues(alpha: 0.9),
        foregroundColor: CinematicColors.cinematicLightText,
        elevation: 0,
        shadowColor: Colors.transparent,
        titleTextStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicLightText,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CinematicColors.cinematicLightSurface2,
        hintStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicLightText3,
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicLightText3,
          fontSize: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF0091B2), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0091B2),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CinematicColors.cinematicLightText2,
          side: const BorderSide(color: CinematicColors.cinematicLightBorder, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: CinematicColors.cinematicLightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CinematicColors.cinematicLightBorder, width: 0.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CinematicColors.cinematicLightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: CinematicColors.cinematicLightBorder,
        thickness: 0.5,
        space: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CinematicColors.cinematicLightSurface2,
        contentTextStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicLightText,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: CinematicColors.cinematicLightSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CinematicColors.cinematicLightBorder),
        ),
        textStyle: GoogleFonts.outfit(
          color: CinematicColors.cinematicLightText,
          fontSize: 13,
        ),
      ),
    );
  }
}
