import 'package:flutter/material.dart';

class AppColors {
  // Primary brand palette — deep medical teal/blue
  static const Color primary = Color(0xFF1A73C5);
  static const Color primaryDark = Color(0xFF0D5DA6);
  static const Color primaryLight = Color(0xFF5AADFF);

  // Accent — a warm cyan for highlights
  static const Color accent = Color(0xFF00C6AE);

  // Background — deep navy dark mode
  static const Color background = Color(0xFF0A0F1E);
  static const Color surface = Color(0xFF131929);
  static const Color card = Color(0xFF1C2539);

  // Text
  static const Color textPrimary = Color(0xFFF0F4FF);
  static const Color textSecondary = Color(0xFF8B9CC8);
  static const Color textHint = Color(0xFF4A5880);

  // Status
  static const Color success = Color(0xFF2DD4BF);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Gradient stops
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A73C5), Color(0xFF00C6AE)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A0F1E), Color(0xFF131929)],
  );
}
