import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/app_user.dart';
import '../models/auth_session.dart';

/// Error yang aman ditampilkan ke pengguna.
/// Pesan mentah dari server tetap dicatat di terminal lewat [debugPrint].
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException(status: $statusCode, message: $message)';
}

/// Pembungkus tunggal untuk semua panggilan HTTP ke Laravel Sanctum.
///
/// Kontrak yang diasumsikan (menunggu konfirmasi Anggota A):
/// - POST /login   { email, password }            -> { token, user }
/// - GET  /me      (Bearer token)                 -> { user } (atau objek user langsung)
/// - POST /logout  (Bearer token)                 -> 204 / { message }
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _log = '[API]';

  static String get baseUrl => ApiConfig.baseUrl;
  static bool get useDummyApi => ApiConfig.useDummyApi;
  static String get demoPassword => ApiConfig.demoPassword;

  Map<String, String> _headers({String? token}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ---------------------------------------------------------------------------
  // Endpoint
  // ---------------------------------------------------------------------------

  Future<AuthSession> login({
    required String email,
    required String password,
    UserRole? simulatedRole,
  }) async {
    if (useDummyApi) {
      return _dummyLogin(
        email: email,
        password: password,
        simulatedRole: simulatedRole,
      );
    }

    final payload = await _request(
      'POST',
      ApiConfig.loginPath,
      body: {
        'email': email,
        'password': password,
        'device_name': ApiConfig.deviceName,
      },
    );

    final token = payload['token'];
    final userJson = payload['user'];

    if (token is! String || token.isEmpty) {
      throw const ApiException(
        'Respons login tidak memuat token. Periksa kontrak API dengan Anggota A.',
      );
    }
    if (userJson is! Map<String, dynamic>) {
      throw const ApiException(
        'Respons login tidak memuat data pengguna. Periksa kontrak API.',
      );
    }

    return AuthSession(token: token, user: AppUser.fromJson(userJson));
  }

  /// Dipakai tombol "Uji koneksi API" untuk membuktikan header Bearer diterima.
  /// [cachedUser] hanya dipakai mode dummy agar identitas & role tetap konsisten.
  Future<AppUser> me({required String token, AppUser? cachedUser}) async {
    if (useDummyApi) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (kDebugMode) debugPrint('$_log [dummy] ← HTTP 200 ${ApiConfig.mePath}');
      return cachedUser ??
          const AppUser(
            id: 1,
            name: 'Bima Saputra',
            email: 'bima@rinjani.id',
            role: UserRole.customer,
          );
    }

    final payload = await _request('GET', ApiConfig.mePath, token: token);
    final userJson = payload['user'] ?? payload['data'] ?? payload;
    if (userJson is! Map<String, dynamic>) {
      throw const ApiException('Format profil dari server belum sesuai kontrak.');
    }

    final user = AppUser.fromJson(userJson);
    // Bila server tidak mengirim role pada /me, pertahankan role dari sesi awal.
    if (user.role == null && cachedUser?.role != null) {
      return user.copyWith(role: cachedUser!.role);
    }
    return user;
  }

  Future<void> logout({required String token}) async {
    if (useDummyApi) {
      if (kDebugMode) {
        debugPrint('$_log [dummy] ← HTTP 204 ${ApiConfig.logoutPath}');
      }
      return;
    }
    // TODO: Sambungkan ke endpoint Anggota A.
    await _request('POST', ApiConfig.logoutPath, token: token);
  }

  // ---------------------------------------------------------------------------
  // Inti request + logging status HTTP (bukti untuk Bab 3.5)
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = _headers(token: token);

    if (kDebugMode) debugPrint('$_log → $method $path');

    http.Response response;
    try {
      final future = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(
            uri,
            headers: headers,
            body: jsonEncode(body ?? const <String, dynamic>{}),
          ),
        _ => throw ApiException('Metode HTTP $method belum didukung.'),
      };
      response = await future.timeout(ApiConfig.timeout);
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('$_log ✕ timeout ${ApiConfig.timeout.inSeconds}s pada $path');
      }
      throw const ApiException(
        'Server tidak merespons. Periksa koneksi atau alamat API.',
      );
    } on ApiException {
      rethrow;
    } catch (error) {
      // SocketException / ClientException: server mati atau baseUrl salah.
      if (kDebugMode) debugPrint('$_log ✕ koneksi gagal: $error');
      throw ApiException(
        'Tidak dapat terhubung ke $baseUrl. Pastikan server berjalan.',
      );
    }

    // Log status HTTP terlihat di terminal saat debugPrint aktif.
    if (kDebugMode) {
      debugPrint('$_log ← HTTP ${response.statusCode} $method $path');
      if (response.statusCode >= 400 && response.body.isNotEmpty) {
        debugPrint('$_log body: ${_shorten(response.body)}');
      }
    }

    final payload = _decode(response.body);

    if (response.statusCode >= 400) {
      throw ApiException(
        _messageForStatus(response.statusCode, payload),
        statusCode: response.statusCode,
      );
    }

    return payload;
  }

  Map<String, dynamic> _decode(String body) {
    if (body.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      if (kDebugMode) debugPrint('$_log respons bukan JSON yang valid');
    }
    return <String, dynamic>{};
  }

  /// Pemetaan status HTTP -> pesan berbahasa Indonesia.
  String _messageForStatus(int statusCode, Map<String, dynamic> payload) {
    final serverMessage = payload['message'];

    return switch (statusCode) {
      401 => 'Email atau kata sandi tidak sesuai.',
      403 => 'Akun ini tidak memiliki akses ke halaman atau data tersebut.',
      404 => 'Endpoint belum tersedia di server ($baseUrl).',
      422 => serverMessage is String
          ? serverMessage
          : 'Data yang dikirim belum lolos validasi server.',
      429 => 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
      500 || 502 || 503 || 504 => 'Server sedang bermasalah (HTTP $statusCode).',
      _ => serverMessage is String
          ? serverMessage
          : 'Permintaan gagal (HTTP $statusCode).',
    };
  }

  String _shorten(String value) =>
      value.length <= 300 ? value : '${value.substring(0, 300)}…';

  // ---------------------------------------------------------------------------
  // Mode dummy (dihapus setelah kontrak API final tersedia)
  // ---------------------------------------------------------------------------

  Future<AuthSession> _dummyLogin({
    required String email,
    required String password,
    UserRole? simulatedRole,
  }) async {
    // Simulasi latensi jaringan supaya animasi loading tombol benar-benar terlihat.
    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (password != demoPassword) {
      if (kDebugMode) debugPrint('$_log [dummy] ← HTTP 401 POST /login');
      throw const ApiException(
        'Email atau kata sandi tidak sesuai.',
        statusCode: 401,
      );
    }

    final role = simulatedRole ?? UserRole.customer;
    if (kDebugMode) {
      debugPrint('$_log [dummy] ← HTTP 200 POST /login (role: ${role.storageValue})');
    }

    final handle = email.split('@').first;
    final name = handle
        .split(RegExp(r'[._\-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');

    return AuthSession(
      token: '9|demo-${role.storageValue}-${DateTime.now().millisecondsSinceEpoch}',
      user: AppUser(
        id: 1,
        name: name.isEmpty ? 'Pendaki Rinjani' : name,
        email: email,
        role: role,
      ),
    );
  }
}
