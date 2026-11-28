import 'package:flutter/material.dart';

/// Palet 60-30-10
/// 60% kanvas off-white hangat, 30% permukaan putih + garis netral,
/// 10% aksen emerald yang dipakai hemat (tombol utama, status aktif).
class AppColors {
  const AppColors._();

  static const Color canvas = Color(0xFFF7F6F2);
  static const Color surface = Color(0xFFFEFEFC);
  static const Color line = Color(0xFFE4E1D8);
  static const Color lineStrong = Color(0xFFCFCABD);

  static const Color ink = Color(0xFF0F172A);
  static const Color inkBody = Color(0xFF334155);
  static const Color inkMuted = Color(0xFF64748B);
  static const Color inkFaint = Color(0xFF94A3B8);

  static const Color accent = Color(0xFF059669);
  static const Color accentMuted = Color(0xFF8FC7B0);
  static const Color accentTint = Color(0xFFE8F4EE);

  static const Color danger = Color(0xFFB42318);
  static const Color dangerTint = Color(0xFFFDEDEA);
  static const Color dangerLine = Color(0xFFF3C9C2);
}
