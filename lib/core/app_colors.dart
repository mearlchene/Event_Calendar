import 'package:flutter/material.dart';

/// Palette built from the logo green (#1E7A3C).
class AppColors {
  static bool darkMode = false;

  static void useDarkMode(bool enabled) => darkMode = enabled;

  static Color get green50 =>
      darkMode ? const Color(0xFF1A2A20) : const Color(0xFFE8F5EC);
  static Color get green100 =>
      darkMode ? const Color(0xFF24382B) : const Color(0xFFC8E6D0);
  static Color get green200 =>
      darkMode ? const Color(0xFF385342) : const Color(0xFFA3D5B1);
  static const green300 = Color(0xFF78C28F);
  static const green400 = Color(0xFF4FAE6E);
  static const green500 = Color(0xFF2E9A52); // tone
  static const green600 = Color(0xFF1E7A3C); // PRIMARY (logo)
  static Color get green700 =>
      darkMode ? const Color(0xFFA9C6B0) : const Color(0xFF186232);
  static Color get green800 =>
      darkMode ? const Color(0xFFD1E6D7) : const Color(0xFF124B26);
  static Color get green900 =>
      darkMode ? const Color(0xFFF0F5F1) : const Color(0xFF0B3319);
  static const white = Colors.white;
}
