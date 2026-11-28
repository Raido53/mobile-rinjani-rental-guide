import 'package:flutter/animation.dart';

/// Satu sumber kebenaran untuk ritme animasi.
/// Semua kurva memakai ease-out/fastOutSlowIn agar gerak terasa organik,
/// bukan mekanis seperti [Curves.linear].
class AppMotion {
  const AppMotion._();

  /// Perubahan state kecil: warna tombol, ikon mata sandi.
  static const Duration fast = Duration(milliseconds: 180);

  /// Transisi antar-state sedang: banner error, label tombol -> loading.
  static const Duration base = Duration(milliseconds: 320);

  /// Total durasi kemunculan bertahap (staggered) satu layar.
  static const Duration intro = Duration(milliseconds: 760);

  /// Perpindahan halaman kustom.
  static const Duration page = Duration(milliseconds: 420);
  static const Duration pageReverse = Duration(milliseconds: 320);

  /// Kurva utama untuk masuk/keluar elemen.
  static const Curve curve = Curves.easeOutCubic;
  static const Curve curveReverse = Curves.fastOutSlowIn;
}
