import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

/// Premium iOS-inspired Glassmorphism Theme System
/// Following "HealthOS Modernism" design philosophy
class GlassTheme {
  // ============================================
  // 🎨 GLASSMORPHISM COLOR PALETTE
  // ============================================

  // Primary Colors (with transparency)
  static const Color medicalAzure = Color(0xFF5AC8FA);
  static const Color safetyCrimson = Color(0xFFFF2D55);
  static const Color wellnessEmerald = Color(0xFF32D74B);

  // Neutral Frost Colors
  static const Color frostWhite = Color(0xFFFFFFFF);
  static const Color frostGray = Color(0xFFF2F2F7);
  static const Color deepFrost = Color(0xFF1C1C1E);

  // Gradient Colors
  static const Color gradientStart = Color(0xFF5AC8FA);
  static const Color gradientEnd = Color(0xFF007AFF);

  // Emergency Colors
  static const Color emergencyRed = Color(0xFFFF3B30);
  static const Color warningOrange = Color(0xFFFF9500);
  static const Color successGreen = Color(0xFF34C759);

  // Background Colors
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color darkBackground = Color(0xFF000000);

  // ============================================
  // 🔷 GLASSMORPHISM PARAMETERS
  // ============================================

  static const double glassBlur = 25.0;
  static const double glassOpacity = 0.20;
  static const double glassBorderOpacity = 0.18;
  static const double criticalGlassOpacity = 0.15;

  // ============================================
  // 📐 TYPOGRAPHY (SF Pro inspired)
  // ============================================

  static TextTheme getTextTheme(Brightness brightness) {
    final baseColor =
        brightness == Brightness.light ? Colors.black87 : Colors.white;

    return TextTheme(
      // Display styles
      displayLarge: GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        color: baseColor,
        letterSpacing: 0.25,
      ),
      displayMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: baseColor,
        letterSpacing: 0.15,
      ),
      displaySmall: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: baseColor,
      ),

      // Headline styles
      headlineLarge: GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      headlineSmall: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),

      // Title styles
      titleLarge: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: baseColor,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: baseColor,
        letterSpacing: 0.15,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: baseColor,
        letterSpacing: 0.1,
      ),

      // Body styles (minimum 16pt for accessibility)
      bodyLarge: GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        color: baseColor,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: baseColor,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: baseColor.withOpacity(0.7),
        height: 1.5,
      ),

      // Label styles
      labelLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: baseColor,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: baseColor.withOpacity(0.6),
      ),
    );
  }

  // ============================================
  // 🎨 THEME DATA
  // ============================================

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: medicalAzure,
    scaffoldBackgroundColor: lightBackground,
    colorScheme: const ColorScheme.light(
      primary: medicalAzure,
      secondary: wellnessEmerald,
      error: safetyCrimson,
      surface: frostWhite,
      background: lightBackground,
    ),
    textTheme: getTextTheme(Brightness.light),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.black87,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
        letterSpacing: 0.25,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      color: Colors.transparent,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: medicalAzure,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(44, 44), // iOS minimum touch target
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: medicalAzure,
    scaffoldBackgroundColor: darkBackground,
    colorScheme: const ColorScheme.dark(
      primary: medicalAzure,
      secondary: wellnessEmerald,
      error: safetyCrimson,
      surface: deepFrost,
      background: darkBackground,
    ),
    textTheme: getTextTheme(Brightness.dark),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        letterSpacing: 0.25,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      color: Colors.transparent,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: medicalAzure,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
      ),
    ),
  );

  // ============================================
  // 🔷 GLASSMORPHISM DECORATIONS
  // ============================================

  /// Standard glass card decoration
  static BoxDecoration glassDecoration({
    Color? color,
    double opacity = glassOpacity,
    double borderRadius = 20,
    bool showBorder = true,
  }) {
    return BoxDecoration(
      color: (color ?? frostWhite).withOpacity(opacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: showBorder
          ? Border.all(
              color: Colors.white.withOpacity(glassBorderOpacity),
              width: 1,
            )
          : null,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 32,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  /// Critical glass decoration (for emergency/important elements)
  static BoxDecoration criticalGlassDecoration({
    required Color color,
    double borderRadius = 20,
  }) {
    return BoxDecoration(
      color: color.withOpacity(criticalGlassOpacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white.withOpacity(glassBorderOpacity),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: color.withOpacity(0.3),
          blurRadius: 32,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  /// Gradient glass decoration
  static BoxDecoration gradientGlassDecoration({
    required List<Color> colors,
    double opacity = 0.25,
    double borderRadius = 20,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors.map((c) => c.withOpacity(opacity)).toList(),
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white.withOpacity(glassBorderOpacity),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 32,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  // ============================================
  // ✨ ANIMATION CURVES
  // ============================================

  static const Curve standardCurve = Curves.easeInOutCubic;
  static const Curve emergencyCurve = Curves.easeOutQuart;
  static const Duration standardDuration = Duration(milliseconds: 300);
  static const Duration emergencyDuration = Duration(milliseconds: 200);
}
