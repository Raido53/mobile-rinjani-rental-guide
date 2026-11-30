import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../config/role_router.dart';
import '../../core/app_route.dart';
import '../../models/auth_session.dart';
import '../../services/auth_repository.dart';
import '../../widgets/fade_slide_entry.dart';

/// Layar pembuka: memeriksa token + role tersimpan, lalu mengarahkan ke
/// dashboard role yang sesuai lewat [RoleRouter].
class SplashCheckScreen extends StatefulWidget {
  const SplashCheckScreen({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<SplashCheckScreen> createState() => _SplashCheckScreenState();
}

class _SplashCheckScreenState extends State<SplashCheckScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Baca sesi + jeda minimum agar brand tidak berkedip.
    final results = await Future.wait<Object?>([
      widget.authRepository.restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 800)),
    ]);

    if (!mounted) return;

    final session = results.first as AuthSession?;

    // pushReplacement + transisi kustom: splash tidak bisa di-back.
    Navigator.of(context).pushReplacement(
      AppPageRoute(
        page: RoleRouter.homeFor(
          authRepository: widget.authRepository,
          session: session,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: FadeSlideEntry(
          offsetY: 12,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'R',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Rinjani Rental',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Memeriksa sesi & role akun…',
                style: TextStyle(fontSize: 12.5, color: AppColors.inkMuted),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.lineStrong),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
