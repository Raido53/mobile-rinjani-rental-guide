import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/auth_session.dart';
import 'api_service.dart';
import 'storage_service.dart';

/// Menjembatani [ApiService] dengan [StorageService].
/// Token Sanctum tidak pernah disimpan di SharedPreferences biasa.
class AuthRepository {
  AuthRepository({ApiService? api, StorageService? storage})
      : _api = api ?? ApiService(),
        _storage = storage ?? const StorageService();

  final ApiService _api;
  final StorageService _storage;

  /// Login -> simpan token + role + profil -> kembalikan sesi ke UI.
  /// [simulatedRole] hanya dipakai mode demo untuk memilih dashboard.
  Future<AuthSession> signIn({
    required String email,
    required String password,
    UserRole? simulatedRole,
  }) async {
    final session = await _api.login(
      email: email,
      password: password,
      simulatedRole: simulatedRole,
    );

    await _storage.saveSession(session);
    return session;
  }

  /// Dipakai splash untuk auto-login dan routing role tanpa jaringan.
  Future<AuthSession?> restoreSession() async {
    try {
      return await _storage.readSession();
    } catch (error) {
      // Token korup / storage tidak bisa dibaca -> bersihkan agar tidak loop.
      debugPrint('[AUTH] gagal memulihkan sesi: $error');
      await clearSession();
      return null;
    }
  }

  /// Memastikan header Authorization masih diterima server.
  Future<AppUser> refreshProfile() async {
    final session = await _storage.readSession();
    if (session == null) {
      throw const ApiException(
        'Sesi tidak ditemukan. Silakan masuk ulang.',
        statusCode: 401,
      );
    }

    final user = await _api.me(token: session.token, cachedUser: session.user);
    await _storage.saveSession(AuthSession(token: session.token, user: user));
    return user;
  }

  /// Logout: cabut token di server (bila endpoint siap) lalu hapus sesi lokal.
  Future<void> signOut() async {
    final session = await _storage.readSession();

    if (session != null && !ApiService.useDummyApi) {
      try {
        await _api.logout(token: session.token);
      } on ApiException catch (error) {
        // Server gagal merespons tetap logout lokal; catat untuk Bab 3.5.
        debugPrint('[AUTH] logout server gagal: ${error.message}');
      }
    }

    await clearSession();
  }

  Future<void> clearSession() => _storage.clear();
}
