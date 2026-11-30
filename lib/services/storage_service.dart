import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/app_user.dart';
import '../models/auth_session.dart';

/// Penyimpanan aman untuk sesi: token Sanctum, role, dan profil pengguna.
///
/// Role disimpan terpisah supaya [RoleRouter] bisa mengarahkan dashboard
/// segera setelah aplikasi dibuka, tanpa menunggu panggilan jaringan.
class StorageService {
  const StorageService([
    this._storage = const FlutterSecureStorage(),
  ]);

  final FlutterSecureStorage _storage;

  static const String tokenKey = 'sanctum_token';
  static const String roleKey = 'auth_role';
  static const String userKey = 'auth_user';

  Future<void> saveSession(AuthSession session) async {
    await _storage.write(key: tokenKey, value: session.token);
    await _storage.write(key: roleKey, value: session.user.role?.storageValue);
    await _storage.write(key: userKey, value: jsonEncode(session.user.toJson()));
  }

  /// Mengembalikan null bila sesi belum ada atau datanya tidak lengkap.
  Future<AuthSession?> readSession() async {
    final token = await _storage.read(key: tokenKey);
    final rawUser = await _storage.read(key: userKey);
    if (token == null || token.isEmpty || rawUser == null) return null;

    final decoded = jsonDecode(rawUser);
    if (decoded is! Map<String, dynamic>) return null;

    final user = AppUser.fromJson(decoded);
    final storedRole = UserRole.parse(await _storage.read(key: roleKey));
    final role = user.role ?? storedRole;

    return AuthSession(
      token: token,
      user: role == user.role ? user : user.copyWith(role: role),
    );
  }

  Future<String?> readRole() => _storage.read(key: roleKey);

  Future<void> clear() async {
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: roleKey);
    await _storage.delete(key: userKey);
  }
}
