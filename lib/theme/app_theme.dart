// Define la paleta de colores (AppColors) y el ThemeData global (AppTheme.light).
// Los colores replican el diseño original: Indigo primario, Slate neutros,
// Emerald/Blue/Amber/Red para estados semánticos.
import 'package:flutter/material.dart';

class AppColors {
  // Primary – Indigo
  static const primary = Color(0xFF4F46E5);
  static const primaryLight = Color(0xFFE0E7FF);
  static const primaryDark = Color(0xFF3730A3);

  // Background / Surface
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF1F5F9);

  // Neutral – Slate
  static const textPrimary = Color(0xFF1E293B);
  static const textSecondary = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const divider = Color(0xFFF1F5F9);

  // Semantic
  static const success = Color(0xFF10B981);       // emerald-500
  static const successLight = Color(0xFFD1FAE5);  // emerald-100
  static const successDark = Color(0xFF065F46);   // emerald-800

  static const info = Color(0xFF3B82F6);          // blue-500
  static const infoLight = Color(0xFFDBEAFE);     // blue-100
  static const infoDark = Color(0xFF1E40AF);      // blue-800

  static const warning = Color(0xFFF59E0B);       // amber-500
  static const warningLight = Color(0xFFFEF3C7);  // amber-100
  static const warningDark = Color(0xFF92400E);   // amber-800

  static const danger = Color(0xFFEF4444);        // red-500
  static const dangerLight = Color(0xFFFEE2E2);   // red-100
  static const dangerDark = Color(0xFF991B1B);    // red-800

  static const neutral = Color(0xFF94A3B8);       // slate-400
  static const neutralLight = Color(0xFFF1F5F9);  // slate-100
  static const neutralDark = Color(0xFF475569);   // slate-600
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }
}
