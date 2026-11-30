import 'package:flutter/material.dart';

import '../core/app_route.dart';
import '../models/app_user.dart';
import '../models/auth_session.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/customer/customer_home_screen.dart';
import '../screens/guide/guide_dashboard_screen.dart';
import '../screens/rental/rental_dashboard_screen.dart';
import '../screens/shared/forbidden_screen.dart';
import '../services/auth_repository.dart';

/// Router terpusat + route guard untuk 4 role.
///
/// [homeFor] dipakai setelah login dan saat splash memulihkan sesi;
/// role null / tidak dikenal sengaja diarahkan ke 403, bukan default ke customer.
class RoleRouter {
  const RoleRouter._();

  static bool canAccess(UserRole? role, UserRole requiredRole) =>
      role == requiredRole;

  static Widget homeFor({
    required AuthRepository authRepository,
    required AuthSession? session,
  }) {
    if (session == null) {
      return LoginScreen(authRepository: authRepository);
    }

    final role = session.user.role;
    if (role == null) {
      return ForbiddenScreen(
        authRepository: authRepository,
        session: session,
        attemptedScreen: 'Dashboard',
        message:
            'Akun ini belum memiliki role yang dikenali server. Minta admin '
            'menyesuaikan role akun Anda (customer, admin, rental, atau guide).',
      );
    }

    return switch (role) {
      UserRole.customer => CustomerHomeScreen(
          authRepository: authRepository,
          session: session,
        ),
      UserRole.admin => AdminDashboardScreen(
          authRepository: authRepository,
          session: session,
        ),
      UserRole.rental => RentalDashboardScreen(
          authRepository: authRepository,
          session: session,
        ),
      UserRole.guide => GuideDashboardScreen(
          authRepository: authRepository,
          session: session,
        ),
    };
  }

  /// Ganti seluruh riwayat navigasi dengan dashboard milik role pengguna.
  static void goToHome(
    BuildContext context, {
    required AuthRepository authRepository,
    required AuthSession session,
  }) {
    Navigator.of(context).pushAndRemoveUntil(
      AppPageRoute(
        page: homeFor(authRepository: authRepository, session: session),
      ),
      (route) => false,
    );
  }

  static void goToLogin(
    BuildContext context, {
    required AuthRepository authRepository,
  }) {
    Navigator.of(context).pushAndRemoveUntil(
      AppPageRoute(page: LoginScreen(authRepository: authRepository)),
      (route) => false,
    );
  }

  /// Dipanggil route guard saat role tidak berhak, atau saat API membalas 403.
  static void openForbidden(
    BuildContext context, {
    required AuthRepository authRepository,
    AuthSession? session,
    required String attemptedScreen,
    String? message,
  }) {
    Navigator.of(context).pushReplacement(
      AppPageRoute(
        page: ForbiddenScreen(
          authRepository: authRepository,
          session: session,
          attemptedScreen: attemptedScreen,
          message: message,
        ),
      ),
    );
  }
}
