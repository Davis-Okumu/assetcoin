import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF4CAF50); // Green
  static const Color primaryLight = Color(0xFFC8E6C9);
  static const Color primaryDark = Color(0xFF087F23);

  // Secondary Colors
  static const Color secondary = Color(0xFFFFC107); // Amber
  static const Color secondaryLight = Color(0xFFFFF8E1);
  static const Color secondaryDark = Color(0xFFC79100);

  // Backgrounds
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textOnPrimary = Colors.white;

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFF44336);

  // Others
  static const Color border = Color(0xFFE0E0E0);
  static const Color disabled = Color(0xFFBDBDBD);

  // ✅ Added colors for backward compatibility
  static const Color green = Color(0xFF4CAF50);
  static const Color orange = Color(0xFFFF9800);
  static const Color red = Color(0xFFF44336);
  static const Color grey = Color(0xFF9E9E9E); // For pending/unknown statuses
  static const Color lightGrey = Color(0xFFF0F0F0); // New light grey color
}
