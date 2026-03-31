import 'package:flutter/material.dart';

/// 🎨 App Color Palette - Perpaduan Biru, Merah, Emas
/// 
/// Warna-warna ini digunakan di seluruh aplikasi untuk konsistensi design.
/// Last Updated: March 31, 2026

class AppColors {
  // ============= PRIMARY COLORS =============
  
  /// Warna biru primary - gunakan untuk background, appbar, primary elements
  static const Color primaryBlue = Color(0xFF1A4B7F);
  
  /// Warna biru yang lebih gelap - gunakan untuk hover/pressed states
  static const Color primaryBlueDark = Color(0xFF0F2E52);
  
  /// Warna biru yang lebih terang - gunakan untuk gradient, secondary elements
  static const Color primaryBlueLight = Color(0xFF2E5FA3);

  // ============= SECONDARY COLORS =============
  
  /// Warna merah secondary - gunakan untuk CTA buttons, alerts
  static const Color secondaryRed = Color(0xFFC41E3A);
  
  /// Warna merah yang lebih terang - gunakan untuk hover states, gradients
  static const Color secondaryRedLight = Color(0xFFE63946);
  
  /// Warna merah yang lebih gelap - gunakan untuk pressed states
  static const Color secondaryRedDark = Color(0xFF9D1628);

  // ============= ACCENT COLORS =============
  
  /// Warna emas/gold - gunakan untuk highlights, accents, special elements
  static const Color accentGold = Color(0xFFD4A574);
  
  /// Warna emas yang lebih gelap - gunakan untuk hover/border
  static const Color accentGoldDark = Color(0xFFB8924A);
  
  /// Warna emas yang lebih terang - gunakan untuk backgrounds, light accents
  static const Color accentGoldLight = Color(0xFFE8D4B8);

  // ============= NEUTRAL COLORS =============
  
  /// Putih murni - gunakan untuk backgrounds, text di atas gelap
  static const Color white = Color(0xFFFFFFFF);
  
  /// Hitam murni - gunakan untuk text, icons di atas terang
  static const Color black = Color(0xFF000000);
  
  /// Gray utama - gunakan untuk secondary text, borders, dividers
  static const Color gray = Color(0xFF757575);
  
  /// Gray terang - gunakan untuk disabled states, light borders
  static const Color grayLight = Color(0xFFEEEEEE);
  
  /// Gray gelap - gunakan untuk primary text yang kontras
  static const Color grayDark = Color(0xFF424242);

  // ============= STATUS COLORS =============
  
  /// Warna sukses/hijau - gunakan untuk success states, hadir/on-time
  static const Color success = Color(0xFF4CAF50);
  
  /// Warna warning/oranye - gunakan untuk warning states, terlambat
  static const Color warning = Color(0xFFFFC107);
  
  /// Warna error/merah terang - gunakan untuk error states, tidak hadir
  static const Color error = Color(0xFFF44336);
  
  /// Warna info/cyan - gunakan untuk info messages
  static const Color info = Color(0xFF2196F3);

  // ============= UTILITY =============
  
  /// Transparent - untuk overlay, backgrounds
  static const Color transparent = Color(0x00000000);
  
  /// Semi-transparent white - untuk glass-morphism effects
  static Color whiteSemiTransparent = white.withAlpha(38); // 15% opacity
  
  /// Semi-transparent black - untuk overlay, shadows
  static Color blackSemiTransparent = black.withAlpha(128); // 50% opacity

  // ============= GRADIENTS =============
  
  /// Gradient biru untuk backgrounds, buttons
  static const Gradient primaryGradient = LinearGradient(
    colors: [primaryBlue, primaryBlueLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// Gradient merah untuk CTA buttons
  static const Gradient actionGradient = LinearGradient(
    colors: [secondaryRed, secondaryRedLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// Gradient emas untuk accents
  static const Gradient accentGradient = LinearGradient(
    colors: [accentGoldDark, accentGold, accentGoldLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// Gradient multi-color untuk landing page
  static const Gradient landingGradient = LinearGradient(
    colors: [primaryBlue, primaryBlueLight, primaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============= SHADOWS =============
  
  /// Shadow untuk elevated containers
  static List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: black.withAlpha(25),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
  
  /// Shadow untuk buttons (red primary)
  static List<BoxShadow> actionButtonShadow = [
    BoxShadow(
      color: secondaryRed.withAlpha(100),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
  
  /// Shadow untuk cards
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: black.withAlpha(12),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
}

/// 🎨 App Text Styles - untuk konsistensi typography
class AppTextStyles {
  /// Judul besar - untuk page titles
  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.black,
  );
  
  /// Judul sedang - untuk section titles
  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.black,
  );
  
  /// Judul kecil - untuk card titles
  static const TextStyle heading3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.black,
  );
  
  /// Body text reguler
  static const TextStyle bodyRegular = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.grayDark,
  );
  
  /// Body text medium
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.grayDark,
  );
  
  /// Caption text
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.gray,
  );
  
  /// Label text untuk buttons
  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}

