import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ========================================
  // BRAND COLORS
  // ========================================

  static const Color primary = Color(0xFFF56413);

  static const Color secondary = Color(0xFFF17D38);

  static const Color dark = Color(0xFF1C2333);

  static const Color danger = Color(0xFFC50909);

  // ========================================
  // NEUTRAL COLORS
  // ========================================

  static const Color white = Color(0xFFFFFFFF);

  static const Color background = Color(0xFFF8F9FA);

  static const Color dashboardBackground = Color(0xFFF5F6F8);

  static const Color lightGray = Color(0xFFECEDEF);

  static const Color border = Color(0xFFD1D5DB);

  static const Color subtleBorder = Color(0xFFE5E7EB);

  static const Color softSurface = Color(0xFFF4F5F7);

  // ========================================
  // TEXT COLORS
  // ========================================

  static const Color textPrimary = dark;

  static const Color textSecondary = Color(0xFF6B7280);

  static const Color textOnDark = Color(0xFFD1D5DB);

  // ========================================
  // STATUS COLORS
  // ========================================

  static const Color success = Color(0xFF16A34A);

  static const Color warning = Color(0xFFF59E0B);

  static const Color error = danger;

  static const Color info = Color(0xFF2563EB);

  // ========================================
  // SOFT STATUS COLORS
  // ========================================

  static const Color primarySoft = Color(0xFFFFF1E8);

  static const Color successSoft = Color(0xFFEFF7F1);

  static const Color warningSoft = Color(0xFFFFFBEB);

  static const Color errorSoft = Color(0xFFFEF2F2);

  static const Color infoSoft = Color(0xFFEFF6FF);

  // ========================================
  // AUTOMOTIVE COLORS
  // ========================================

  static const Color automotiveDark = Color(0xFF151A23);

  static const Color automotiveHighlight = Color(0xFFF7A372);

  static const Color vehicleGradientStart = Color(0xFFFFFFFF);

  static const Color vehicleGradientMiddle = Color(0xFFF1F2F4);

  static const Color vehicleGradientEnd = Color(0xFFDFE2E7);

  // ========================================
  // SPLASH GRADIENT
  // ========================================

  static const Color splashStart = Color(0xFFF56413);

  static const Color splashEnd = Color(0xFFF1A27A);

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [splashStart, splashEnd],
  );

  // ========================================
  // VEHICLE CARD GRADIENT
  // ========================================

  static const LinearGradient vehicleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [vehicleGradientStart, vehicleGradientMiddle, vehicleGradientEnd],
    stops: [0, 0.45, 1],
  );
}
