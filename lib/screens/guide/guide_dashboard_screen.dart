import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../config/role_router.dart';
import '../../models/app_user.dart';
import '../../models/auth_session.dart';
import '../../services/auth_repository.dart';
import '../shared/dashboard_scaffold.dart';

/// Dashboard mandiri untuk role `guide` (pemandu pendakian).
/// Guard di [initState] menolak role lain dan mengarahkan ke halaman 403.
class GuideDashboardScreen extends StatefulWidget {
  const GuideDashboardScreen({
    super.key,
    required this.authRepository,
    required this.session,
  });

  final AuthRepository authRepository;
  final AuthSession session;

  @override
  State<GuideDashboardScreen> createState() => _GuideDashboardScreenState();
}

class _GuideDashboardScreenState extends State<GuideDashboardScreen> {
  late final bool _allowed = RoleRouter.canAccess(
    widget.session.user.role,
    UserRole.guide,
  );

  @override
  void initState() {
    super.initState();
    if (!_allowed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        RoleRouter.openForbidden(
          context,
          authRepository: widget.authRepository,
          session: widget.session,
          attemptedScreen: UserRole.guide.dashboardTitle,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_allowed) return const Scaffold(backgroundColor: AppColors.canvas);

    return DashboardScaffold(
      authRepository: widget.authRepository,
      session: widget.session,
      requiredRole: UserRole.guide,
      headline: 'Jadwal\npendampingan',
      subline: 'Pantau trip dan peserta yang Anda dampingi.',
      // TODO: Sambungkan ke endpoint Anggota A (jadwal & peserta trip guide).
      metrics: const [
        DashboardMetric(label: 'Trip mendatang', value: '—'),
        DashboardMetric(label: 'Pendaki terdaftar', value: '—'),
        DashboardMetric(label: 'Ulasan baru', value: '—'),
      ],
      actions: const [
        DashboardAction(
          label: 'Jadwal trip',
          icon: Icons.calendar_month_outlined,
          detail:
              'Lihat jadwal pendampingan yang sudah dikonfirmasi beserta jalur pendakiannya.',
        ),
        DashboardAction(
          label: 'Daftar peserta',
          icon: Icons.groups_outlined,
          detail:
              'Periksa peserta terdaftar, kontak darurat, dan kelengkapan berkas.',
        ),
        DashboardAction(
          label: 'Laporan perjalanan',
          icon: Icons.flag_outlined,
          detail:
              'Isi laporan singkat setelah trip selesai sebagai catatan operasional.',
        ),
        DashboardAction(
          label: 'Profil pemandu',
          icon: Icons.badge_outlined,
          detail:
              'Perbarui pengalaman, sertifikasi, dan ketersediaan Anda sebagai pemandu.',
        ),
      ],
      summaryTitle: 'Ringkasan trip',
      summaryRows: const [
        ('Trip minggu ini', '—'),
        ('Peserta terkonfirmasi', '—'),
        ('Rating rata-rata', '—'),
      ],
      note:
          'Dashboard guide hanya terbuka untuk role guide. Jadwal trip masih '
          'placeholder sampai endpoint dari Anggota A tersedia.',
    );
  }
}
