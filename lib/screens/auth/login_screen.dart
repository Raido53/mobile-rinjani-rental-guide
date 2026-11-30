import 'package:flutter/material.dart';

import '../../config/api_config.dart';
import '../../config/app_theme.dart';
import '../../config/role_router.dart';
import '../../core/app_motion.dart';
import '../../models/app_user.dart';
import '../../services/api_service.dart';
import '../../services/auth_repository.dart';
import '../../widgets/animated_banner.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/fade_slide_entry.dart';
import '../../widgets/role_badge.dart';
import '../../widgets/tactile_press.dart';

/// Layar Login.
/// Pada mode demo, pengguna memilih salah satu dari 4 role untuk melihat
/// dashboard masing-masing; saat API aktif, role diambil dari server.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();

  UserRole _simulatedRole = UserRole.customer;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email wajib diisi.';
    if (!email.contains('@') || !email.contains('.')) {
      return 'Format email belum tepat. Contoh: nama@rinjani.id';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Kata sandi wajib diisi.';
    if (password.length < 6) return 'Kata sandi minimal 6 karakter.';
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final session = await widget.authRepository.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        // Role hanya dipilih manual pada mode demo.
        simulatedRole: ApiConfig.useDummyApi ? _simulatedRole : null,
      );

      if (!mounted) return;

      // RoleRouter menentukan dashboard: customer/admin/rental/guide (atau 403).
      RoleRouter.goToHome(
        context,
        authRepository: widget.authRepository,
        session: session,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      // Banner error muncul dengan animasi halus, bukan SnackBar penutup form.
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
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            children: [
              FadeSlideEntry(child: _brandRow()),
              const SizedBox(height: 34),
              FadeSlideEntry(
                delay: const Duration(milliseconds: 70),
                child: _headline(),
              ),
              const SizedBox(height: 26),
              FadeSlideEntry(
                delay: const Duration(milliseconds: 140),
                child: _formCard(),
              ),
              const SizedBox(height: 18),
              FadeSlideEntry(
                delay: const Duration(milliseconds: 210),
                child: _footer(),
              ),
            ],
          ),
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
              'Sewa alat · mitra rental · pemandu',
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
        const SizedBox(height: 16),
        const Text(
          'Masuk ke\nRinjani Rental',
          style: TextStyle(
            fontSize: 30,
            height: 1.14,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.9,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Satu akun untuk menyewa alat, mengelola mitra rental, atau '
          'memandu pendakian. Gunakan akun yang sama dengan panel web.',
          style: TextStyle(
            fontSize: 13,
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
        borderRadius: BorderRadius.circular(18),
        // Border tipis 1px, bukan shadow tebal.
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ApiConfig.useDummyApi) ...[
            _roleSelector(),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 18),
          ],
          AppTextField(
            label: 'Email',
            hintText: 'nama@rinjani.id',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            prefixIcon: Icons.alternate_email_rounded,
            autofillHints: const [AutofillHints.email],
            enabled: !_isSubmitting,
            validator: _validateEmail,
            onSubmitted: (_) => _passwordFocus.requestFocus(),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Kata sandi',
            hintText: 'Minimal 6 karakter',
            controller: _passwordController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.lock_outline_rounded,
            autofillHints: const [AutofillHints.password],
            enabled: !_isSubmitting,
            validator: _validatePassword,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          AnimatedBanner(
            notice:
                _errorMessage == null ? null : BannerNotice(_errorMessage!),
          ),
          AnimatedButton(
            label: 'Masuk',
            icon: Icons.arrow_forward_rounded,
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  /// Pemilih role untuk mode demo — memperlihatkan 4 dashboard tanpa API.
  Widget _roleSelector() {
    const roles = UserRole.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'SIMULASI LOGIN',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
                color: AppColors.inkMuted,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accentTint,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'MODE DEMO',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: AppColors.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < roles.length; i += 2) ...[
          Row(
            children: [
              Expanded(child: _roleOption(roles[i])),
              const SizedBox(width: 10),
              Expanded(child: _roleOption(roles[i + 1])),
            ],
          ),
          if (i + 2 < roles.length) const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),
        const Text(
          'Role terpilih menentukan dashboard tujuan. Saat API aktif, role '
          'diambil dari respons server.',
          style: TextStyle(
            fontSize: 10.5,
            height: 1.5,
            color: AppColors.inkFaint,
          ),
        ),
      ],
    );
  }

  Widget _roleOption(UserRole role) {
    final selected = _simulatedRole == role;
    final accent = roleAccent(role);

    return TactilePress(
      onTap: _isSubmitting ? null : () => setState(() => _simulatedRole = role),
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? roleTint(role) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : AppColors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              roleIcon(role),
              size: 17,
              color: selected ? accent : AppColors.inkMuted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                role.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? accent : AppColors.inkBody,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, size: 15, color: accent),
          ],
        ),
      ),
    );
  }

  Widget _footer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ApiConfig.useDummyApi)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accentTint,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'MODE DEMO · SANDI: ${ApiConfig.demoPassword}',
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
            Icon(
              Icons.support_agent_rounded,
              size: 15,
              color: AppColors.inkFaint,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Belum punya akses? Minta akun dibuatkan admin melalui web. '
                'Setiap role hanya bisa membuka dashboard miliknya.',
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
