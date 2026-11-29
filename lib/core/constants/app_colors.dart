import 'package:flutter/material.dart';

class AppColors {
  // Pure dark background & surface colors
  static const Color background = Color(0xFF0E0E10);
  static const Color surface = Color(0xFF1A1A1E);
  static const Color surfaceElevated = Color(0xFF24242A);
  static const Color surfaceBorder = Color(0xFF2C2C34);
  static const Color cardSubtle = Color(0xFF151518);

  // Accent & Brand Colors
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFF8C7CFF);
  static const Color accentCyan = Color(0xFF00E5FF);
  static const Color accentAlert = Color(0xFFFF2D55);

  // Priority Accents
  static const Color priorityHigh = Color(0xFFFF453A);
  static const Color priorityMedium = Color(0xFFFF9F0A);
  static const Color priorityLow = Color(0xFF30D158);

  // Text Colors
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFFA1A1A6);
  static const Color textMuted = Color(0xFF636366);
  static const Color textDark = Color(0xFF121214);

  // Status Colors
  static const Color success = Color(0xFF30D158);
  static const Color warning = Color(0xFFFF9F0A);
  static const Color danger = Color(0xFFFF453A);

  // Gradients
  static const LinearGradient grindGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFF00E5FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient alarmGradient = LinearGradient(
    colors: [Color(0xFFFF2D55), Color(0xFFFF9F0A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient progressGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFF30D158)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
