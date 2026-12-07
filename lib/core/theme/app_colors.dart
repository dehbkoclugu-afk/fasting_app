import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary — Calm Clinical Emerald-Teal (trustworthy GLP-1 wellness)
  static const primary = Color(0xFF0E9484);
  static const primaryLight = Color(0xFF2BB5A4);
  static const primaryDark = Color(0xFF0A7064);

  // Secondary — Warm Coral/Amber (protein & energy highlight)
  static const secondary = Color(0xFFE57A57);
  static const secondaryLight = Color(0xFFF39C7E);
  static const secondaryDark = Color(0xFFC45C3B);

  // Tertiary — Sky Blue (hydration)
  static const tertiary = Color(0xFF3B82F6);

  // Pharmacokinetic Level Curve — Soft Iris Violet
  static const levelViolet = Color(0xFF6E5CE6);
  static const levelVioletLight = Color(0xFF9B8DF2);

  // Fiber — Fresh Sage Green
  static const fiberGreen = Color(0xFF2E9E6B);

  // Success / Warning / Error
  static const success = Color(0xFF2E9E6B);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFE5484D);

  // Retained legacy phase gradient aliases for shared components
  static const anabolicStart = primary;
  static const anabolicEnd = primaryLight;
  static const catabolicStart = levelViolet;
  static const catabolicEnd = levelVioletLight;
  static const fatBurningStart = tertiary;
  static const fatBurningEnd = Color(0xFF60A5FA);
  static const ketosisStart = fiberGreen;
  static const ketosisEnd = Color(0xFF4ADE80);
  static const autophagyStart = secondary;
  static const autophagyEnd = secondaryLight;

  static const phaseGradients = <String, List<Color>>{
    'anabolic': [anabolicStart, anabolicEnd],
    'catabolic': [catabolicStart, catabolicEnd],
    'fatBurning': [fatBurningStart, fatBurningEnd],
    'ketosis': [ketosisStart, ketosisEnd],
    'autophagy': [autophagyStart, autophagyEnd],
  };

  // Dark Theme — Deep Lumi midnight-obsidian (matches dark card artworks)
  static const darkBg = Color(0xFF090F17);
  static const darkSurface = Color(0xFF0F1824);
  static const darkCard = Color(0xFF142030);
  static const darkSurfaceVariant = Color(0xFF1B2A3D);
  static const darkTextPrimary = Color(0xFFF0F4F8);
  static const darkTextSecondary = Color(0xFF8FA3B8);
  static const darkDivider = Color(0xFF213146);

  // Light Theme — Warm editorial linen & cream (matches light card artworks)
  static const lightBg = Color(0xFFF2EDE4);
  static const lightSurface = Color(0xFFFBF9F5);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightSurfaceVariant = Color(0xFFE9E2D7);
  static const lightTextPrimary = Color(0xFF141E26);
  static const lightTextSecondary = Color(0xFF5D6A77);
  static const lightDivider = Color(0xFFE0D9CD);
}
