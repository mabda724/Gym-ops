import 'package:flutter/material.dart';

/// Standard spacing system - 4pt base grid
/// Used to replace all hardcoded padding/margin values
class AppSpace {
  static const double none = 0;
  static const double xxxs = 2;
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double base = 20;
  static const double lg = 24;
  static const double xl = 28;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;
  static const double massive = 64;

  // EdgeInsets shortcuts
  static const EdgeInsets padXs = EdgeInsets.all(8);
  static const EdgeInsets padSm = EdgeInsets.all(12);
  static const EdgeInsets padMd = EdgeInsets.all(16);
  static const EdgeInsets padBase = EdgeInsets.all(20);
  static const EdgeInsets padLg = EdgeInsets.all(24);
  static const EdgeInsets padXl = EdgeInsets.all(28);
  static const EdgeInsets padXxl = EdgeInsets.all(32);

  // Symmetric shortcuts
  static const EdgeInsets padHorizontalMd = EdgeInsets.symmetric(horizontal: 16);
  static const EdgeInsets padHorizontalLg = EdgeInsets.symmetric(horizontal: 20);
  static const EdgeInsets padHorizontalXl = EdgeInsets.symmetric(horizontal: 24);
  static const EdgeInsets padHorizontalXxl = EdgeInsets.symmetric(horizontal: 28);

  static const EdgeInsets padVerticalSm = EdgeInsets.symmetric(vertical: 8);
  static const EdgeInsets padVerticalMd = EdgeInsets.symmetric(vertical: 12);
  static const EdgeInsets padVerticalLg = EdgeInsets.symmetric(vertical: 16);
}

/// Standard border radius values
class AppRadius {
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 12;
  static const double xl = 14;
  static const double xxl = 16;
  static const double xxxl = 20;
  static const double round = 999;

  static BorderRadius get rXs => BorderRadius.circular(xs);
  static BorderRadius get rSm => BorderRadius.circular(sm);
  static BorderRadius get rMd => BorderRadius.circular(md);
  static BorderRadius get rLg => BorderRadius.circular(lg);
  static BorderRadius get rXl => BorderRadius.circular(xl);
  static BorderRadius get rXxl => BorderRadius.circular(xxl);
  static BorderRadius get rXxxl => BorderRadius.circular(xxxl);
}

/// Standard elevation/shadow system
class AppShadow {
  static List<BoxShadow> none = [];

  static List<BoxShadow> sm(bool isDark) => [
    BoxShadow(
      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> md(bool isDark) => [
    BoxShadow(
      color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> lg(bool isDark) => [
    BoxShadow(
      color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> glow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.15),
      blurRadius: 24,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.08),
      blurRadius: 48,
      offset: const Offset(0, 0),
    ),
  ];
}
