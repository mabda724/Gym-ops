import 'package:flutter/material.dart';

class PremiumDashboardColors {
  // Background Gradient Colors
  static const Color bgGradientStart = Color(0xFF050816);
  static const Color bgGradientMiddle = Color(0xFF0B1023);
  static const Color bgGradientEnd = Color(0xFF111827);

  // Primary Purple
  static const Color purplePrimary = Color(0xFF7B61FF);
  static const Color purpleSecondary = Color(0xFF8B5CF6);
  static const Color purpleDark = Color(0xFF5B4DFF);

  // Secondary Teal
  static const Color tealPrimary = Color(0xFF00C2A8);
  static const Color tealSecondary = Color(0xFF00E5C3);

  // Orange Accent
  static const Color orangeAccent = Color(0xFFFF8A65);

  // Blue Accent
  static const Color blueAccent = Color(0xFF5C6BC0);

  // Glass Overlay
  static const Color glassOverlayLight = Color(
    0x0DFFFFFF,
  ); // rgba(255,255,255,0.05)
  static const Color glassOverlayMedium = Color(
    0x14FFFFFF,
  ); // rgba(255,255,255,0.08)

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF); // 70% opacity white

  // Notification Dot
  static const Color notificationDot = Color(0xFFFF6B9D);

  // Gradients
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgGradientStart, bgGradientMiddle, bgGradientEnd],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient purpleNeonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [purplePrimary, purpleSecondary, purpleDark],
  );

  static const LinearGradient tealDarkGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A3D35), Color(0xFF00C2A8), Color(0xFF006B5F)],
  );
}

class PremiumDashboardTextStyles {
  static const TextStyle titleLarge = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: PremiumDashboardColors.textPrimary,
  );

  static const TextStyle subtitleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: PremiumDashboardColors.textSecondary,
  );

  static const TextStyle heroHeading = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: PremiumDashboardColors.textPrimary,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: PremiumDashboardColors.textPrimary,
  );

  static const TextStyle cardSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: PremiumDashboardColors.textSecondary,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
}

class PremiumDashboardSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}
