import 'package:flutter/material.dart';

/// Palette extraite du logo OrientCI : boussole + silhouette humaine.
/// Bleu marine = institution, confiance. Orange = orientation, action, alerte.
class OrientColors {
  static const navy = Color(0xFF1B2A6B);
  static const navyDark = Color(0xFF101A47);
  static const orange = Color(0xFFE8541A);
  static const orangeDark = Color(0xFFB8400F);

  static const success = Color(0xFF1D9E75);
  static const warning = Color(0xFFBA7517);
  static const danger = Color(0xFFA32D2D);

  static const surface = Color(0xFFF4F6FB);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFD9DEEA);
  static const textPrimary = Color(0xFF16203A);
  static const textSecondary = Color(0xFF5C6B8A);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: OrientColors.surface,
      colorScheme: base.colorScheme.copyWith(
        primary: OrientColors.navy,
        secondary: OrientColors.orange,
        surface: OrientColors.card,
        error: OrientColors.danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: OrientColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: OrientColors.orange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: OrientColors.navy,
          side: const BorderSide(color: OrientColors.navy),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      cardTheme: CardThemeData(
        color: OrientColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: OrientColors.border, width: 0.6),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: OrientColors.border),
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: OrientColors.textPrimary,
        displayColor: OrientColors.textPrimary,
      ),
    );
  }
}
