import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../config/role_router.dart';
import '../../models/auth_session.dart';
import '../../services/auth_repository.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/fade_slide_entry.dart';
import '../../widgets/role_badge.dart';

/// Halaman 403: dipakai route guard (role salah) dan saat API membalas 403.
/// Pengguna diberi jalan keluar yang jelas: kembali ke dashboard rolenya,
/// atau logout dari akun.
class ForbiddenScreen extends StatefulWidget {
  const ForbiddenScreen({
    super.key,
    required this.authRepository,
    required this.attemptedScreen,
    this.session,
    this.message,
  });

  final AuthRepository authRepository;
  final AuthSession? session;
  final String attemptedScreen;
  final String? message;

  @override
  State<ForbiddenScreen> createState() => _ForbiddenScreenState();
}

class _ForbiddenScreenState extends State<ForbiddenScreen> {
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);

    try {
      await widget.authRepository.signOut();
    } catch (error) {
      debugPrint('[AUTH] gagal logout dari halaman 403: $error');
    }

    if (!mounted) return;
    RoleRouter.goToLogin(
      context,
      authRepository: widget.authRepository,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final role = session?.user.role;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          children: [
            FadeSlideEntry(
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'R',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Rinjani Rental',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 56),
            FadeSlideEntry(
              delay: const Duration(milliseconds: 80),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.dangerTint,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.dangerLine),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  size: 28,
                  color: AppColors.danger,
                ),
              ),
            ),
            const SizedBox(height: 22),
            FadeSlideEntry(
              delay: const Duration(milliseconds: 140),
              child: const Text(
                'AKSES DITOLAK · 403',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: AppColors.danger,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FadeSlideEntry(
              delay: const Duration(milliseconds: 180),
              child: const Text(
                'Halaman ini bukan\nuntuk akun Anda.',
                style: TextStyle(
                  fontSize: 28,
                  height: 1.16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 14),
            FadeSlideEntry(
              delay: const Duration(milliseconds: 220),
              child: Text(
                widget.message ??
                    'Setiap role hanya bisa membuka dashboard miliknya sendiri. '
                        'Halaman ${widget.attemptedScreen} tidak tersedia untuk akun ini.',
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.6,
                  color: AppColors.inkBody,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FadeSlideEntry(
              delay: const Duration(milliseconds: 260),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.tab_unselected_rounded,
                      size: 16,
                      color: AppColors.inkFaint,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Diminta: ${widget.attemptedScreen}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkBody,
                        ),
                      ),
                    ),
                    RoleBadge(role: role, compact: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeSlideEntry(
              delay: const Duration(milliseconds: 300),
              child: Column(
                children: [
                  if (session != null && role != null) ...[
                    AnimatedButton(
                      label: 'Kembali ke ${role.dashboardTitle}',
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => RoleRouter.goToHome(
                        context,
                        authRepository: widget.authRepository,
                        session: session,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ] else ...[
                    AnimatedButton(
                      label: 'Masuk dengan akun lain',
                      icon: Icons.login_rounded,
                      onPressed: () => RoleRouter.goToLogin(
                        context,
                        authRepository: widget.authRepository,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (session != null)
                    AnimatedButton(
                      label: 'Keluar dari akun',
                      variant: AnimatedButtonVariant.outline,
                      isLoading: _isSigningOut,
                      onPressed: _signOut,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
