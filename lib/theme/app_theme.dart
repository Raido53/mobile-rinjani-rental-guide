import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tema tunggal aplikasi.
/// Gaya: editorial & clean (bukan gradient ungu-biru, bukan shadow tebal).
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
          fontSize: 32,
          height: 1.14,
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
          letterSpacing: 1.4,
          color: AppColors.inkMuted,
        ),
      ),
      // Input field modern: filled, sudut 12, border tipis netral,
      // border aksen tegas 1.5px saat fokus.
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
