import 'package:flutter/material.dart';

/// 🎨 App Color Palette - Modern & Bright Version
/// Menggunakan Bright Sky Blue sebagai warna utama
class AppColors {
  // ============= PRIMARY COLORS =============
  
  /// Bright Sky Blue - Main Color
  static const Color primaryBlue = Color(0xFF0EA5E9);
  static const Color primaryBlueLight = Color(0xFF38BDF8);
  static const Color primaryBlueDark = Color(0xFF0284C7);

  // ============= DASHBOARD GRADIENTS =============
  static const LinearGradient dashboardBackgroundGradient = LinearGradient(
    colors: [Color(0xFFF7FBFF), Color(0xFFEAF7FF), Color(0xFFFFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dashboardHeroGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFEAF7FF), Color(0xFFD8F1FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============= BACKGROUNDS =============
  static const Color scaffoldBackground = Color(0xFFF8FAFC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  // ============= STATUS COLORS =============
  static const Color success = Color(0xFF10B981); // Emerald/Green
  static const Color warning = Color(0xFFF59E0B); // Amber/Orange
  static const Color error = Color(0xFFEF4444);   // Rose/Red
  static const Color info = Color(0xFF6366F1);    // Indigo/Blue

  // ============= NEUTRAL COLORS =============
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);

  // ============= SHADOWS =============
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0xFF000000).withValues(alpha: 0.05),
      blurRadius: 15,
      offset: const Offset(0, 5),
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: const Color(0xFF000000).withValues(alpha: 0.03),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: const Color(0xFF000000).withValues(alpha: 0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}
