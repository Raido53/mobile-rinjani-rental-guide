import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/app_user.dart';
import '../models/auth_session.dart';
import 'api_service.dart';

/// Menjembatani ApiService dengan penyimpanan aman (flutter_secure_storage).
/// Token Sanctum tidak pernah disimpan di SharedPreferences biasa.
class AuthRepository {
  AuthRepository({ApiService? api, FlutterSecureStorage? storage})
      : _api = api ?? ApiService(),
        _storage = storage ?? const FlutterSecureStorage();

  final ApiService _api;
  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'sanctum_token';
  static const String _userKey = 'auth_user';

  /// Login -> simpan token + profil -> kembalikan sesi ke UI.
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final session = await _api.login(email: email, password: password);

    await _storage.write(key: _tokenKey, value: session.token);
    await _storage.write(key: _userKey, value: jsonEncode(session.user.toJson()));

    return session;
  }

  /// Dipakai splash screen untuk auto-login bila token masih tersimpan.
  Future<AuthSession?> restoreSession() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final rawUser = await _storage.read(key: _userKey);
      if (token == null || rawUser == null) return null;

      final decoded = jsonDecode(rawUser);
      if (decoded is! Map<String, dynamic>) return null;

      return AuthSession(token: token, user: AppUser.fromJson(decoded));
    } catch (error) {
      // Token korup / storage tidak bisa dibaca -> bersihkan agar tidak loop.
      debugPrint('[AUTH] gagal memulihkan sesi: $error');
      await clearSession();
      return null;
    }
  }

  /// Memastikan header Authorization masih diterima server.
  Future<AppUser> refreshProfile() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) {
      throw const ApiException('Sesi tidak ditemukan. Silakan masuk ulang.', statusCode: 401);
    }

    final user = await _api.me(token: token);
    await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
    return user;
  }

  /// Logout: cabut token di server (bila endpoint siap) lalu hapus token lokal.
  Future<void> signOut() async {
    final token = await _storage.read(key: _tokenKey);

    if (token != null && !ApiService.useDummyApi) {
      try {
        await _api.logout(token: token);
      } on ApiException catch (error) {
        // Server gagal merespons tetap logout lokal; catat untuk Bab 3.5.
        debugPrint('[AUTH] logout server gagal: ${error.message}');
      }
    }

    await clearSession();
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}
