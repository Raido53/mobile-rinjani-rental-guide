import 'package:flutter/material.dart';

import '../core/app_motion.dart';
import '../core/app_route.dart';
import '../data/auth_repository.dart';
import '../models/auth_session.dart';
import '../theme/app_colors.dart';
import '../widgets/staggered_reveal.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// Layar pembuka: memeriksa token tersimpan sambil menampilkan brand.
/// Hasilnya auto-login ke Home atau lanjut ke Login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: AppMotion.intro,
  )..forward();

  @override
  void initState() {
    super.initState();
    _decideNextRoute();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Future<void> _decideNextRoute() async {
    // Baca token dan beri jeda minimum agar brand tidak berkedip.
    final results = await Future.wait<Object?>([
      widget.authRepository.restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 850)),
    ]);

    if (!mounted) return;

    final session = results.first as AuthSession?;
    final Widget next = session == null
        ? LoginScreen(authRepository: widget.authRepository)
        : HomeScreen(authRepository: widget.authRepository, session: session);

    // pushReplacement + transisi kustom: splash tidak bisa di-back.
    Navigator.of(context).pushReplacement(AppPageRoute(page: next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: StaggeredReveal(
          animation: introStage(_intro, 0, 0.7),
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
                'Menyiapkan sesi…',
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
