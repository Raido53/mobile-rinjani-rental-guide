import 'app_user.dart';

/// Sesi hasil login: token Laravel Sanctum + profil pengguna.
class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;

  /// Untuk ditampilkan di layar — token asli tidak pernah dicetak penuh.
  String get maskedToken {
    if (token.length <= 8) return '••••••';
    return '${token.substring(0, 4)}••••${token.substring(token.length - 4)}';
  }
}
