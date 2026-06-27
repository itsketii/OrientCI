import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette extraite du logo OrientCI : boussole + silhouette humaine.
/// Bleu marine = institution, confiance. Orange = orientation, action.
class OrientColors {
  static const navy = Color(0xFF1B2A6B);
  static const navyDark = Color(0xFF101A47);
  static const navyLight = Color(0xFF2F3F8C);
  static const orange = Color(0xFFE8541A);
  static const orangeDark = Color(0xFFB8400F);
  static const orangeLight = Color(0xFFFF7A42);

  static const success = Color(0xFF1D9E75);
  static const warning = Color(0xFFBA7517);
  static const danger = Color(0xFFA32D2D);

  static const surface = Color(0xFFF4F6FB);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE3E7F2);
  static const textPrimary = Color(0xFF16203A);
  static const textSecondary = Color(0xFF5C6B8A);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);

    // Sora pour les titres (géométrique, moderne — évoque la boussole du
    // logo), Inter pour le corps de texte (très lisible en petite taille,
    // important sur les écrans bas de gamme courants en CI).
    final headingFont = GoogleFonts.sora();
    final bodyFont = GoogleFonts.inter();

    final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
      titleLarge: headingFont.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: OrientColors.textPrimary),
      titleMedium: headingFont.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: OrientColors.textPrimary),
      labelLarge: bodyFont.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.2),
    );

    return base.copyWith(
      scaffoldBackgroundColor: OrientColors.surface,
      textTheme: textTheme,
      colorScheme: base.colorScheme.copyWith(
        primary: OrientColors.navy,
        secondary: OrientColors.orange,
        surface: OrientColors.card,
        error: OrientColors.danger,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: OrientColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: headingFont.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: OrientColors.orange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: OrientColors.orange.withValues(alpha: 0.45),
          padding: const EdgeInsets.symmetric(vertical: 15),
          elevation: 0,
          shadowColor: OrientColors.orange.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: bodyFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.2),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: OrientColors.navy,
          side: const BorderSide(color: OrientColors.navy, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: bodyFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: OrientColors.navy),
      ),
      cardTheme: CardThemeData(
        color: OrientColors.card,
        elevation: 2,
        shadowColor: OrientColors.navy.withValues(alpha: 0.08),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: OrientColors.border, width: 0.6),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: bodyFont.copyWith(color: OrientColors.textSecondary, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: OrientColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: OrientColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: OrientColors.navy, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: OrientColors.danger),
        ),
      ),
      dividerTheme: const DividerThemeData(color: OrientColors.border, thickness: 0.6),
    );
  }
}
