/// Titik konfigurasi tunggal untuk alamat dan endpoint API Laravel Sanctum.
///
/// Nilai bisa ditimpa tanpa mengubah kode:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.5:8000/api
///   flutter run --dart-define=USE_DUMMY_API=false
class ApiConfig {
  const ApiConfig._();

  /// 10.0.2.2 adalah localhost komputer bila diakses dari emulator Android.
  /// Untuk HP fisik, ganti dengan IP LAN komputer (mis. 192.168.1.5).
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  /// Mode simulasi aktif selama kontrak JSON final belum diterima.
  static const bool useDummyApi = bool.fromEnvironment(
    'USE_DUMMY_API',
    defaultValue: true,
  );

  /// Kata sandi yang diterima pada mode demo (ditampilkan di layar login).
  static const String demoPassword = 'rinjani123';

  static const Duration timeout = Duration(seconds: 15);

  // ---------------------------------------------------------------------------
  // Endpoint
  // TODO: Sambungkan ke endpoint Anggota A bila path berbeda dari asumsi ini.
  // ---------------------------------------------------------------------------
  static const String loginPath = '/login';
  static const String mePath = '/me';
  static const String logoutPath = '/logout';

  /// Dikirim saat login agar Sanctum membuat token per perangkat.
  static const String deviceName = 'mobile-app';
}
