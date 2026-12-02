import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // NYSC Brand
  static const nyscGreen = Color(0xFF006633);
  static const nyscGreenDark = Color(0xFF004D26);
  static const nyscGreenLight = Color(0xFF00A850);
  static const nyscGold = Color(0xFFFFD700);
  static const nyscGoldDark = Color(0xFFFFAB00);

  // Dark Theme
  static const darkBackground = Color(0xFF080D1A);
  static const darkSurface = Color(0xFF0F1629);
  static const darkCard = Color(0xFF162040);
  static const darkCardBorder = Color(0xFF243260);
  static const darkGreen = Color(0xFF0D2B1A);

  // Light Theme
  static const lightBackground = Color(0xFFF0F4FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE2E8F0);

  // Text
  static const textSecondary = Color(0xFF8B9CC0);
  static const textTertiary = Color(0xFF4B5680);

  // Status
  static const success = Color(0xFF00C853);
  static const warning = Color(0xFFFFAB00);
  static const error = Color(0xFFFF5252);
  static const info = Color(0xFF2979FF);

  // Schedule Categories
  static const parade = Color(0xFF5C6BC0);
  static const meal = Color(0xFF43A047);
  static const lecture = Color(0xFF1E88E5);
  static const sports = Color(0xFFEF5350);
  static const freeTime = Color(0xFF8D6E63);
  static const medical = Color(0xFFE91E63);
  static const assembly = Color(0xFFFF6F00);

  static Color categoryColor(String key) {
    return {
      'parade': parade,
      'meal': meal,
      'lecture': lecture,
      'sports': sports,
      'free': freeTime,
      'medical': medical,
      'assembly': assembly,
    }[key] ?? info;
  }
}
