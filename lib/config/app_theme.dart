import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet 60-30-10 khas aplikasi mobile:
/// - 60% kanvas off-white (#F8FAFC)
/// - 30% permukaan putih (#FFFFFF) dengan garis tepi tipis 1px (#E2E8F0)
/// - 10% aksen emerald (#059669) + warna semantik
class AppColors {
  const AppColors._();

  static const Color canvas = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFE2E8F0);
  static const Color lineStrong = Color(0xFFCBD5E1);

  static const Color ink = Color(0xFF0F172A);
  static const Color inkBody = Color(0xFF334155);
  static const Color inkMuted = Color(0xFF64748B);
  static const Color inkFaint = Color(0xFF94A3B8);

  /// Aksen utama (porsi 10%): emerald tegas, dipakai hemat.
  static const Color accent = Color(0xFF059669);
  static const Color accentMuted = Color(0xFF8FC7B0);
  static const Color accentTint = Color(0xFFE8F4EE);

  /// Identitas visual role — hanya untuk badge & ikon kecil, bukan latar besar.
  static const Color cobalt = Color(0xFF2563EB);
  static const Color cobaltTint = Color(0xFFE8EFFD);
  static const Color teal = Color(0xFF0F766E);
  static const Color tealTint = Color(0xFFE4F3F0);

  // Semantik
  static const Color success = accent;
  static const Color successTint = accentTint;
  static const Color danger = Color(0xFFB42318);
  static const Color dangerTint = Color(0xFFFDEDEA);
  static const Color dangerLine = Color(0xFFF3C9C2);
  static const Color warning = Color(0xFFB45309);
  static const Color warningTint = Color(0xFFFDF3E3);
}

/// Tema tunggal: editorial, bersih, tanpa gradient neon atau shadow tebal.
class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.canvas,
    );

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: AppColors.inkBody,
      displayColor: AppColors.ink,
    );

    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.accent,
        onPrimary: Colors.white,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        error: AppColors.danger,
      ),
      textTheme: textTheme.copyWith(
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontSize: 30,
          height: 1.16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.9,
          color: AppColors.ink,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          fontSize: 13.5,
          height: 1.55,
          color: AppColors.inkBody,
        ),
        labelSmall: textTheme.labelSmall?.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.3,
          color: AppColors.inkMuted,
        ),
      ),
      // Input mobile: tinggi nyaman disentuh, radius 12, border tipis saat idle
      // dan border aksen tegas saat fokus.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        hintStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.inkFaint,
        ),
        prefixIconColor: AppColors.inkFaint,
        prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        errorStyle: const TextStyle(
          fontSize: 11.5,
          height: 1.4,
          fontWeight: FontWeight.w500,
          color: AppColors.danger,
        ),
        enabledBorder: _border(AppColors.line, 1),
        focusedBorder: _border(AppColors.accent, 1.5),
        errorBorder: _border(AppColors.dangerLine, 1),
        focusedErrorBorder: _border(AppColors.danger, 1.5),
        disabledBorder: _border(AppColors.line, 1),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.accent,
        selectionColor: AppColors.accentTint,
        selectionHandleColor: AppColors.accent,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }

  static OutlineInputBorder _border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
