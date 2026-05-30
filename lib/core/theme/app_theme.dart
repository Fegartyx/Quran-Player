import 'package:flutter/material.dart';

/// A small, deliberate design system. The palette leans on a deep teal/emerald
/// (a colour traditionally associated with Islamic art) paired with a warm
/// gold accent, on a near-black surface so album-art-style gradients read well.
class AppTheme {
  const AppTheme._();

  // Brand palette ------------------------------------------------------------
  static const Color primary = Color(0xFF1DB584); // emerald
  static const Color primaryDark = Color(0xFF0E5C45);
  static const Color accent = Color(0xFFE7B85C); // muted gold
  static const Color background = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF141A21);
  static const Color surfaceAlt = Color(0xFF1C232C);
  static const Color textPrimary = Color(0xFFF2F5F7);
  static const Color textSecondary = Color(0xFF8A97A6);

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
        onPrimary: Colors.white,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: primary,
        inactiveTrackColor: surfaceAlt,
        thumbColor: accent,
        trackHeight: 4,
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
    );
  }

  // Common shapes/spacing used across widgets.
  static const double radius = 18;
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: 20);
}
