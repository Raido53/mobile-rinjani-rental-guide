import 'package:flutter/material.dart';

import '../core/app_motion.dart';
import '../core/app_route.dart';
import '../data/api_service.dart';
import '../data/auth_repository.dart';
import '../models/auth_session.dart';
import '../theme/app_colors.dart';
import '../widgets/animated_banner.dart';
import '../widgets/staggered_reveal.dart';
import '../widgets/tactile_press.dart';
import 'login_screen.dart';

/// Home dasar (kerangka MVP): identitas sesi, status koneksi API, dan logout.
/// Modul bisnis sengaja belum dibuat — lihat penanda TODO di bawah.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.authRepository,
    required this.session,
  });

  final AuthRepository authRepository;
  final AuthSession session;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  )..forward();

  bool _isSigningOut = false;
  bool _isCheckingApi = false;
  BannerNotice? _notice;

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  /// Bukti untuk pengujian: panggil /me dengan header Bearer.
  Future<void> _checkApi() async {
    if (_isCheckingApi) return;
    setState(() {
      _isCheckingApi = true;
      _notice = null;
    });

    try {
      final user = await widget.authRepository.refreshProfile();
      if (!mounted) return;
      setState(
        () => _notice = BannerNotice(
          'Server menerima token. Sesi aktif sebagai ${user.email}.',
          tone: BannerTone.success,
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _notice = BannerNotice(error.message));
    } finally {
      if (mounted) setState(() => _isCheckingApi = false);
    }
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() {
      _isSigningOut = true;
      _notice = null;
    });

    try {
      await widget.authRepository.signOut();
    } catch (error) {
      // Gagal menghapus token lokal tetap dikembalikan ke Login? Tidak:
      // lebih aman berhenti di sini dan beri tahu pengguna.
      debugPrint('[AUTH] gagal logout: $error');
      if (!mounted) return;
      setState(() {
        _isSigningOut = false;
        _notice = const BannerNotice(
          'Gagal menghapus sesi di perangkat. Coba lagi.',
        );
      });
      return;
    }

    if (!mounted) return;

    // Kembali ke Login dengan transisi yang sama, tanpa menyisakan riwayat Home.
    Navigator.of(context).pushAndRemoveUntil(
      AppPageRoute(page: LoginScreen(authRepository: widget.authRepository)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.session.user;
    final firstName = user.name.split(' ').first;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StaggeredReveal(
                animation: introStage(_intro, 0, 0.5),
                child: _header(),
              ),
              const SizedBox(height: 26),
              AnimatedBanner(notice: _notice),
              const SizedBox(height: 6),
              StaggeredReveal(
                animation: introStage(_intro, 0.1, 0.6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $firstName.',
                      style: const TextStyle(
                        fontSize: 28,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.7,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user.email,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              StaggeredReveal(
                animation: introStage(_intro, 0.22, 0.72),
                child: _sessionCard(),
              ),
              const SizedBox(height: 14),
              StaggeredReveal(
                animation: introStage(_intro, 0.34, 0.84),
                child: _outlineButton(
                  label: 'Uji koneksi API',
                  icon: Icons.wifi_tethering_rounded,
                  isLoading: _isCheckingApi,
                  onTap: _checkApi,
                ),
              ),
              const SizedBox(height: 34),
              StaggeredReveal(
                animation: introStage(_intro, 0.46, 1),
                child: _summarySection(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'R',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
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
            letterSpacing: 0.1,
            color: AppColors.ink,
          ),
        ),
        const Spacer(),
        // Micro-interaction juga dipakai pada aksi sekunder (logout).
        TactilePress(
          onTap: _isSigningOut ? null : _signOut,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(9),
              color: AppColors.surface,
            ),
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _isSigningOut
                  ? const SizedBox(
                      key: ValueKey('out-loading'),
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.inkMuted),
                      ),
                    )
                  : const Row(
                      key: ValueKey('out-label'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.logout_rounded,
                            size: 14, color: AppColors.inkMuted),
                        SizedBox(width: 6),
                        Text(
                          'Keluar',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkBody,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sessionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          _InfoRow(
            label: 'Status sesi',
            value: 'Terautentikasi',
            valueColor: AppColors.accent,
            leading: Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(right: 6, top: 1),
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Divider(),
          _InfoRow(
            label: 'Token Sanctum',
            value: widget.session.maskedToken,
          ),
          const Divider(),
          _InfoRow(
            label: 'Endpoint',
            value: ApiService.baseUrl,
            small: true,
          ),
          const Divider(),
          _InfoRow(
            label: 'Sumber data',
            value: ApiService.useDummyApi ? 'Dummy' : 'Live API',
          ),
        ],
      ),
    );
  }

  Widget _outlineButton({
    required String label,
    required IconData icon,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return TactilePress(
      onTap: isLoading ? null : onTap,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.ink, width: 1.2),
        ),
        child: AnimatedSwitcher(
          duration: AppMotion.fast,
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: isLoading
              ? const SizedBox(
                  key: ValueKey('checking'),
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.ink),
                  ),
                )
              : Row(
                  key: const ValueKey('idle'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 17, color: AppColors.ink),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _summarySection() {
    // TODO: Sambungkan ke endpoint Anggota A (penyewaan aktif, alat, jadwal).
    // Angka di bawah masih placeholder — jangan dianggap data nyata.
    const items = <(String, String)>[
      ('Penyewaan berjalan', '—'),
      ('Jatuh tempo pengembalian', '—'),
      ('Alat siap disewa', '—'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Ringkasan',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text(
                'SEGERA',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: AppColors.inkMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(),
                _InfoRow(label: items[i].$1, value: items[i].$2),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Modul operasional disembunyikan sampai kontrak API final dari '
          'Anggota A tersedia.',
          style: TextStyle(
            fontSize: 11,
            height: 1.5,
            color: AppColors.inkFaint,
          ),
        ),
      ],
    );
  }
}

/// Baris label-nilai untuk kartu informasi.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.small = false,
    this.leading,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool small;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ?leading,
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: small ? 10.5 : 12,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                      color: valueColor ?? AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
