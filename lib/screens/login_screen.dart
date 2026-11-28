import 'package:flutter/material.dart';

import '../core/app_motion.dart';
import '../core/app_route.dart';
import '../data/api_service.dart';
import '../data/auth_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/animated_banner.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import '../widgets/staggered_reveal.dart';
import 'home_screen.dart';

/// Layar Login.
/// Ritme masuk: brand -> judul -> kartu form -> catatan kaki, satu per satu.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  // Satu controller untuk seluruh kemunculan bertahap layar ini.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: AppMotion.intro,
  )..forward();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _intro.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validate(String email, String password) {
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      return 'Format email belum tepat. Contoh: nama@rinjani.id';
    }
    if (password.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final localError = _validate(email, password);
    if (localError != null) {
      setState(() => _errorMessage = localError);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final session = await widget.authRepository.signIn(
        email: email,
        password: password,
      );

      if (!mounted) return;

      // Transisi halaman kustom (fade + slide tipis) dari Login ke Home.
      Navigator.of(context).pushAndRemoveUntil(
        AppPageRoute(
          page: HomeScreen(
            authRepository: widget.authRepository,
            session: session,
          ),
        ),
        (route) => false,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      // Banner error muncul dengan animasi halus, bukan SnackBar yang menutupi form.
      setState(() => _errorMessage = error.message);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _errorMessage = 'Terjadi kesalahan tak terduga. Coba lagi.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 50,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StaggeredReveal(
                      animation: introStage(_intro, 0, 0.55),
                      child: _brandRow(),
                    ),
                    const SizedBox(height: 44),
                    StaggeredReveal(
                      animation: introStage(_intro, 0.12, 0.65),
                      child: _headline(),
                    ),
                    const SizedBox(height: 30),
                    StaggeredReveal(
                      animation: introStage(_intro, 0.28, 0.82),
                      child: _formCard(),
                    ),
                    const SizedBox(height: 18),
                    StaggeredReveal(
                      animation: introStage(_intro, 0.5, 1),
                      child: _footer(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _brandRow() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'R',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rinjani Rental',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
                color: AppColors.ink,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Penyewaan alat pendakian',
              style: TextStyle(fontSize: 11.5, color: AppColors.inkMuted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _headline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 34, height: 3, color: AppColors.accent),
        const SizedBox(height: 18),
        const Text(
          'Masuk ke\nRinjani Rental',
          style: TextStyle(
            fontSize: 32,
            height: 1.12,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.9,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Gunakan akun yang sama dengan panel admin web untuk mengelola '
          'penyewaan alat dan jadwal pengembalian.',
          style: TextStyle(
            fontSize: 13.5,
            height: 1.55,
            color: AppColors.inkBody,
          ),
        ),
      ],
    );
  }

  Widget _formCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        // Border tipis 1px, bukan shadow tebal.
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'Email',
            hintText: 'nama@rinjani.id',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            prefixIcon: Icons.alternate_email_rounded,
            autofillHints: const [AutofillHints.email],
            enabled: !_isSubmitting,
            onSubmitted: (_) => _passwordFocus.requestFocus(),
          ),
          const SizedBox(height: 18),
          AppTextField(
            label: 'Kata sandi',
            hintText: 'Minimal 6 karakter',
            controller: _passwordController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.lock_outline_rounded,
            autofillHints: const [AutofillHints.password],
            enabled: !_isSubmitting,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 18),
          AnimatedBanner(
            notice: _errorMessage == null
                ? null
                : BannerNotice(_errorMessage!),
          ),
          PrimaryButton(
            label: 'Masuk',
            icon: Icons.arrow_forward_rounded,
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  Widget _footer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ApiService.useDummyApi)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accentTint,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'MODE DEMO · SANDI: rinjani123',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
                color: AppColors.accent,
              ),
            ),
          ),
        const SizedBox(height: 16),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.support_agent_rounded, size: 15, color: AppColors.inkFaint),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Belum punya akses? Minta akun dibuatkan admin melalui web.',
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: AppColors.inkMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
