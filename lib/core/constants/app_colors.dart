import 'package:flutter/material.dart';

/// BabyNest — warm coral, lavender & mint palette for a cozy baby-care feel.
class AppColors {
  static const Color primary = Color(0xFFFF6B9D);
  static const Color primaryLight = Color(0xFFFF8FB3);
  static const Color primaryDark = Color(0xFFE8437A);

  static const Color accent = Color(0xFF818CF8);
  static const Color accentAlt = Color(0xFF5EEAD4);

  static const Color background = Color(0xFFFFF8FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFFFF0F5);

  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF2D1B2E);
  static const Color onSurfaceVariant = Color(0xFF7A6478);

  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color coin = Color(0xFFFBBF24);

  static const Color darkBackground = Color(0xFF1A0F18);
  static const Color darkSurface = Color(0xFF2A1A28);

  static const Color feed = Color(0xFFFB7185);
  static const Color sleep = Color(0xFF818CF8);
  static const Color diaper = Color(0xFF34D399);
  static const Color weight = Color(0xFFFBBF24);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8437A), Color(0xFFFF6B9D), Color(0xFFFF8FB3)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B9D), Color(0xFF818CF8)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B9D), Color(0xFFFBBF24)],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9D174D), Color(0xFFE8437A), Color(0xFFFF6B9D)],
  );

  static const List<Color> categoryPalette = [
    Color(0xFFFB7185),
    Color(0xFF818CF8),
    Color(0xFF34D399),
    Color(0xFFFBBF24),
    Color(0xFFA78BFA),
    Color(0xFF5EEAD4),
    Color(0xFFFF8FB3),
    Color(0xFF64748B),
  ];
}
