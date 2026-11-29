import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand Colors
  static const Color primary = Color(0xFFF56413);
  static const Color secondary = Color(0xFFF17D38);
  static const Color dark = Color(0xFF1C2333);
  static const Color danger = Color(0xFFC50909);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8F9FA);
  static const Color lightGray = Color(0xFFECEDEF);
  static const Color border = Color(0xFFD1D5DB);

  // Text Colors
  static const Color textPrimary = Color(0xFF1C2333);
  static const Color textSecondary = Color(0xFF6B7280);

  // Status Colors
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = danger;
  static const Color info = Color(0xFF2563EB);

  // Splash Gradient
  static const Color splashStart = Color(0xFFF56413);
  static const Color splashEnd = Color(0xFFF1A27A);

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [splashStart, splashEnd],
  );
}
