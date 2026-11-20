import 'package:flutter/material.dart';

/// RetailOS Color Tokens
/// Precision dark theme built with charcoal backgrounds, emerald green brand accents,
/// and subtle elevation borders.
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color background = Color(0xFF101312);
  static const Color secondaryBackground = Color(0xFF141A17);
  static const Color surface = Color(0xFF1A211E);
  static const Color surfaceVariant = Color(0xFF202824);
  static const Color inputBackground = Color(0xFF171E1A);

  // Brand Accents
  static const Color primary = Color(0xFF00D68F); // Emerald Green
  static const Color secondary = Color(0xFF00A86B); // Deep Emerald
  static const Color primaryContainer = Color(0x2400D68F); // ~14% opacity glow
  static const Color secondaryContainer = Color(0x2400A86B);

  // Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA5AEA9);
  static const Color textMuted = Color(0xFF727D76);

  // Borders & Dividers
  static const Color outline = Color(0xFF29312D);
  static const Color divider = Color(0xFF29312D);

  // Status Colors
  static const Color success = Color(0xFF00D68F);
  static const Color warning = Color(0xFFE5A12B);
  static const Color error = Color(0xFFFF6262);
  static const Color info = Color(0xFF55A8FF);

  // Card Glow / Shadow
  static Color brandShadow = const Color(0xFF00D68F).withOpacity(0.15);
}
