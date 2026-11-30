import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../config/role_router.dart';
import '../../models/app_user.dart';
import '../../models/auth_session.dart';
import '../../services/api_service.dart';
import '../../services/auth_repository.dart';
import '../../widgets/animated_banner.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/fade_slide_entry.dart';
import '../../widgets/info_row.dart';
import '../../widgets/role_badge.dart';

/// Baris ringkasan angka di bagian atas dashboard.
class DashboardMetric {
  const DashboardMetric({required this.label, required this.value});

  final String label;
  final String value;
}

/// Menu cepat khas mobile (bukan sidebar web).
class DashboardAction {
  const DashboardAction({
    required this.label,
    required this.icon,
    required this.detail,
  });

  final String label;
  final IconData icon;
  final String detail;
}

const ShapeBorder _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
);

/// Kerangka dashboard mobile yang dipakai keempat role:
/// header ringkas + role badge, kartu ringkasan vertikal, menu cepat 2 kolom,
/// RefreshIndicator, bottom sheet detail, dan konfirmasi logout.
///
/// Dashboard tetap file mandiri; kerangka ini hanya menyediakan bagian bersama.
class DashboardScaffold extends StatefulWidget {
  const DashboardScaffold({
    super.key,
    required this.authRepository,
    required this.session,
    required this.requiredRole,
    required this.headline,
    required this.subline,
    required this.metrics,
    required this.actions,
    required this.summaryTitle,
    required this.summaryRows,
    required this.note,
  });

  final AuthRepository authRepository;
  final AuthSession session;
  final UserRole requiredRole;
  final String headline;
  final String subline;
  final List<DashboardMetric> metrics;
  final List<DashboardAction> actions;
  final String summaryTitle;
  final List<(String, String)> summaryRows;
  final String note;

  @override
  State<DashboardScaffold> createState() => _DashboardScaffoldState();
}

class _DashboardScaffoldState extends State<DashboardScaffold> {
  bool _isSigningOut = false;
  BannerNotice? _notice;

  UserRole? get _role => widget.session.user.role;

  Future<void> _handleRefresh() async {
    // TODO: Sambungkan ke endpoint Anggota A — muat ulang data dashboard.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(
      () => _notice = const BannerNotice(
        'Data masih simulasi. Penyegaran otomatis aktif setelah modul terhubung ke API.',
        tone: BannerTone.info,
      ),
    );
  }

  void _showActionSheet(DashboardAction action) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      shape: _sheetShape,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SheetHandle(),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _IconTile(icon: action.icon, role: _role),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        action.label,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  action.detail,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.55,
                    color: AppColors.inkBody,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Modul ini menunggu kontrak API final dari Anggota A.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: AppColors.inkFaint,
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedButton(
                  label: 'Mengerti',
                  variant: AnimatedButtonVariant.outline,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      shape: _sheetShape,
      builder: (sheetContext) {
        return _ProfileSheet(
          authRepository: widget.authRepository,
          session: widget.session,
          onSignOut: () {
            Navigator.of(sheetContext).pop();
            _confirmSignOut();
          },
          onForbidden: () {
            Navigator.of(sheetContext).pop();
            if (!mounted) return;
            RoleRouter.openForbidden(
              context,
              authRepository: widget.authRepository,
              session: widget.session,
              attemptedScreen: widget.requiredRole.dashboardTitle,
            );
          },
        );
      },
    );
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      shape: _sheetShape,
      builder: (sheetContext) => _SignOutSheet(
        name: widget.session.user.name,
        onCancel: () => Navigator.of(sheetContext).pop(false),
        onConfirm: () => Navigator.of(sheetContext).pop(true),
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isSigningOut = true;
      _notice = null;
    });

    try {
      await widget.authRepository.signOut();
    } catch (error) {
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
    RoleRouter.goToLogin(context, authRepository: widget.authRepository);
  }

  @override
  Widget build(BuildContext context) {
    final accent = roleAccent(_role);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        // Tarik ke bawah untuk menyegarkan — gestur khas aplikasi mobile.
        child: RefreshIndicator(
          color: accent,
          backgroundColor: AppColors.surface,
          onRefresh: _handleRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
            children: [
              FadeSlideEntry(child: _header()),
              const SizedBox(height: 22),
              FadeSlideEntry(
                delay: const Duration(milliseconds: 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.headline,
                      style: const TextStyle(
                        fontSize: 26,
                        height: 1.18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.7,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.subline,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_isSigningOut)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: AppColors.inkMuted,
                    backgroundColor: AppColors.line,
                  ),
                ),
              AnimatedBanner(notice: _notice),
              FadeSlideEntry(
                delay: const Duration(milliseconds: 130),
                child: _metricsRow(),
              ),
              const SizedBox(height: 26),
              FadeSlideEntry(
                delay: const Duration(milliseconds: 190),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Menu cepat'),
                    const SizedBox(height: 12),
                    _actionGrid(),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              FadeSlideEntry(
                delay: const Duration(milliseconds: 250),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(widget.summaryTitle, badge: 'MENUNGGU API'),
                    const SizedBox(height: 12),
                    _summaryCard(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideEntry(
                delay: const Duration(milliseconds: 300),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: AppColors.inkFaint,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.note,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.55,
                          color: AppColors.inkFaint,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final accent = roleAccent(_role);
    final initial = widget.session.user.name.trim().isEmpty
        ? 'R'
        : widget.session.user.name.trim()[0].toUpperCase();

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: roleTint(_role),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Icon(roleIcon(_role), size: 19, color: accent),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rinjani Rental',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.1,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            RoleBadge(role: _role, compact: true),
          ],
        ),
        const Spacer(),
        // Tombol profil: area jangkauan ibu jari kanan atas, target 44px.
        Semantics(
          button: true,
          label: 'Buka profil dan opsi akun',
          child: GestureDetector(
            onTap: _isSigningOut ? null : _showProfileSheet,
            child: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line),
              ),
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _metricsRow() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < widget.metrics.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: _MetricCard(metric: widget.metrics[i])),
          ],
        ],
      ),
    );
  }

  Widget _actionGrid() {
    final rows = <Widget>[];

    for (var i = 0; i < widget.actions.length; i += 2) {
      final left = widget.actions[i];
      final right = i + 1 < widget.actions.length
          ? widget.actions[i + 1]
          : null;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _actionTile(left)),
              const SizedBox(width: 10),
              Expanded(
                child: right == null
                    ? const SizedBox.shrink()
                    : _actionTile(right),
              ),
            ],
          ),
        ),
      );

      if (i + 2 < widget.actions.length) rows.add(const SizedBox(height: 10));
    }

    return Column(children: rows);
  }

  Widget _actionTile(DashboardAction action) {
    return GestureDetector(
      onTap: () => _showActionSheet(action),
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 62),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            _IconTile(icon: action.icon, role: _role),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                action.label,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? badge}) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: AppColors.ink,
          ),
        ),
        if (badge != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: AppColors.inkMuted,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _summaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < widget.summaryRows.length; i++) ...[
            if (i > 0) const Divider(),
            InfoRow(
              label: widget.summaryRows[i].$1,
              value: widget.summaryRows[i].$2,
            ),
          ],
        ],
      ),
    );
  }
}

/// Ikon kecil berwarna role, dipakai di header, menu cepat, dan bottom sheet.
class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.role});

  final IconData icon;
  final UserRole? role;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: roleTint(role),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: roleAccent(role)),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final DashboardMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metric.value,
            style: const TextStyle(
              fontSize: 20,
              height: 1.1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            metric.label,
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: AppColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.lineStrong,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// Bottom sheet profil: identitas, status sesi, uji koneksi API, dan logout.
class _ProfileSheet extends StatefulWidget {
  const _ProfileSheet({
    required this.authRepository,
    required this.session,
    required this.onSignOut,
    required this.onForbidden,
  });

  final AuthRepository authRepository;
  final AuthSession session;
  final VoidCallback onSignOut;
  final VoidCallback onForbidden;

  @override
  State<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<_ProfileSheet> {
  bool _isChecking = false;
  BannerNotice? _notice;

  Future<void> _checkApi() async {
    if (_isChecking) return;
    setState(() {
      _isChecking = true;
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
      if (error.statusCode == 403) {
        // Server menolak role ini -> tampilkan halaman 403, bukan sekadar pesan.
        Navigator.of(context).pop();
        widget.onForbidden();
        return;
      }
      setState(() => _notice = BannerNotice(error.message));
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _notice = const BannerNotice(
          'Terjadi kesalahan tak terduga saat menguji koneksi.',
        ),
      );
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.session.user;
    final initial = user.name.trim().isEmpty
        ? 'R'
        : user.name.trim()[0].toUpperCase();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: roleTint(user.role),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: roleAccent(user.role),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                RoleBadge(role: user.role, compact: true),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  InfoRow(
                    label: 'Status sesi',
                    value: 'Terautentikasi',
                    valueColor: AppColors.success,
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Token Sanctum',
                    value: widget.session.maskedToken,
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Endpoint',
                    value: ApiService.baseUrl,
                    small: true,
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Sumber data',
                    value: ApiService.useDummyApi ? 'Dummy' : 'Live API',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AnimatedBanner(notice: _notice),
            AnimatedButton(
              label: 'Uji koneksi API',
              icon: Icons.wifi_tethering_rounded,
              variant: AnimatedButtonVariant.outline,
              isLoading: _isChecking,
              onPressed: _checkApi,
            ),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: widget.onSignOut,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.danger,
                minimumSize: const Size.fromHeight(48),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 16),
              label: const Text('Keluar dari akun'),
            ),
            const SizedBox(height: 4),
            const Text(
              'Token disimpan di secure storage perangkat, bukan di penyimpanan biasa.',
              style: TextStyle(
                fontSize: 10.5,
                height: 1.5,
                color: AppColors.inkFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignOutSheet extends StatelessWidget {
  const _SignOutSheet({
    required this.name,
    required this.onCancel,
    required this.onConfirm,
  });

  final String name;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),
            const SizedBox(height: 20),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.dangerTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.logout_rounded,
                size: 19,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Keluar dari akun?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sesi $name akan dihapus dari perangkat ini. Anda perlu masuk '
              'ulang untuk membuka dashboard.',
              style: const TextStyle(
                fontSize: 13,
                height: 1.55,
                color: AppColors.inkBody,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AnimatedButton(
                    label: 'Batal',
                    variant: AnimatedButtonVariant.outline,
                    onPressed: onCancel,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AnimatedButton(
                    label: 'Keluar',
                    variant: AnimatedButtonVariant.danger,
                    onPressed: onConfirm,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
