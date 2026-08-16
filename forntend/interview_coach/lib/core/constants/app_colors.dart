import 'package:flutter/material.dart';

class AppColors {
  static const Color bg = Color(0xFF0D0F14);
  static const Color surface = Color(0xFF161A22);
  static const Color surfaceAlt = Color(0xFF1E232D);
  static const Color border = Color(0xFF2A303C);

  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDim = Color(0xFF4A44B8);
  static const Color accent = Color(0xFF00D9A6);

  static const Color textPrimary = Color(0xFFF2F4F8);
  static const Color textSecondary = Color(0xFF9BA3B4);
  static const Color textMuted = Color(0xFF636B7C);

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color recording = Color(0xFFFF4D6D);

  /// Score ke hisaab se color — feedback screen mein use hoga
  static Color forScore(int score) {
    if (score >= 75) return success;
    if (score >= 50) return warning;
    return danger;
  }
}