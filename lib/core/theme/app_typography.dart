import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Lumi editorial typography system:
/// - **Outfit** for expressive geometric display headlines, AppBars & hero metrics
/// - **Plus Jakarta Sans** for warm, crisp UI copy, labels & buttons
/// Replaces default Inter / system Roboto across the entire app.
class AppTypography {
  AppTypography._();

  static TextStyle displayStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    double letterSpacing = -0.4,
    double? height,
    Color? color,
    List<FontFeature>? fontFeatures,
  }) => GoogleFonts.outfit(
    fontSize: fontSize,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    height: height,
    color: color,
    fontFeatures: fontFeatures,
  );

  static TextStyle uiStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    double letterSpacing = 0.0,
    double? height,
    Color? color,
    List<FontFeature>? fontFeatures,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    height: height,
    color: color,
    fontFeatures: fontFeatures,
  );

  static TextTheme get textTheme {
    return TextTheme(
      displayLarge: GoogleFonts.outfit(
        fontSize: 54,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.4,
        height: 1.06,
      ),
      displayMedium: GoogleFonts.outfit(
        fontSize: 42,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        height: 1.1,
      ),
      displaySmall: GoogleFonts.outfit(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.12,
      ),
      headlineLarge: GoogleFonts.outfit(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.65,
        height: 1.16,
      ),
      headlineMedium: GoogleFonts.outfit(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.55,
        height: 1.18,
      ),
      headlineSmall: GoogleFonts.outfit(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.45,
        height: 1.2,
      ),
      titleLarge: GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        height: 1.24,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.32,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.0,
        height: 1.48,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.0,
        height: 1.45,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.0,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      ),
    );
  }

  // Hero metric / tabular numeric styles
  static TextStyle timerLarge(Color color) => GoogleFonts.outfit(
    fontSize: 64,
    fontWeight: FontWeight.w800,
    color: color,
    letterSpacing: -2.0,
    height: 1.05,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle timerMedium(Color color) => GoogleFonts.outfit(
    fontSize: 48,
    fontWeight: FontWeight.w800,
    color: color,
    letterSpacing: -1.5,
    height: 1.08,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle timerSmall(Color color) => GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.4,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
