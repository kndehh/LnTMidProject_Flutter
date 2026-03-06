import 'package:flutter/material.dart';

class AppColors {
  static const Color white = Color(0xFFEEEEEE);
  static const Color navy = Color(0xFF213C51);
  static const Color pink = Color(0xFFDDAED3);
  static const Color lightBlue = Color(0xFF6594B1);

  static const Color black = Color(0xFF0A0A0A);
  static const Color grayDark = Color(0xFF2F3438);
  static const Color gray = Color(0xFF9AA2A9);

  static const Color darkNavy = Color(0xFF0F2432);
  static const Color purple = Color(0xFF6C5B7B);
  static const Color lavender = Color(0xFFCDC3E6);

  static const Color orange = Color(0xFFFF6B35);
  static const Color orangeLight = Color(0xFFFFA984);

  static const Color good = Color(0xFF66BB6A); 
  static const Color average = Color(0xFFFFC107);
  static const Color bad = Color(0xFFF44336); 
  static const Color white70 = Color(0xB3EEEEEE);
  static const Color white54 = Color(0x8AEEEEEE);

  static Color categoryColor(String category) {
    switch (category) {
      case 'Good':
        return good;
      case 'Average':
        return average;
      case 'Bad':
        return bad;
      default:
        return white;
    }
  }

  static LinearGradient get backgroundGradient => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [darkNavy, navy],
      );

  static LinearGradient get cardGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [navy, purple.withAlpha(180)],
      );

  static LinearGradient get accentGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [orange, orangeLight],
      );
}
