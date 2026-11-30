import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../config/role_router.dart';
import '../../models/app_user.dart';
import '../../models/auth_session.dart';
import '../../services/auth_repository.dart';
import '../shared/dashboard_scaffold.dart';

/// Dashboard mandiri untuk role `admin`.
/// Guard di [initState] menolak role lain dan mengarahkan ke halaman 403.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.authRepository,
    required this.session,
  });

  final AuthRepository authRepository;
  final AuthSession session;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final bool _allowed = RoleRouter.canAccess(
    widget.session.user.role,
    UserRole.admin,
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
          attemptedScreen: UserRole.admin.dashboardTitle,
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
      requiredRole: UserRole.admin,
      headline: 'Ringkasan\noperasional',
      subline: 'Pantau verifikasi akun dan aktivitas penyewaan.',
      // TODO: Sambungkan ke endpoint Anggota A (statistik admin).
      metrics: const [
        DashboardMetric(label: 'Menunggu verifikasi', value: '—'),
        DashboardMetric(label: 'Pengguna aktif', value: '—'),
        DashboardMetric(label: 'Penyewaan hari ini', value: '—'),
      ],
      actions: const [
        DashboardAction(
          label: 'Verifikasi akun',
          icon: Icons.verified_user_outlined,
          detail:
              'Tinjau pendaftaran akun customer, mitra rental, dan guide sebelum memberi akses.',
        ),
        DashboardAction(
          label: 'Kelola pengguna',
          icon: Icons.people_outline_rounded,
          detail:
              'Ubah role, nonaktifkan akun, dan atur ulang kata sandi pengguna.',
        ),
        DashboardAction(
          label: 'Laporan penyewaan',
          icon: Icons.assessment_outlined,
          detail:
              'Rekap transaksi penyewaan, pendapatan, dan keterlambatan pengembalian alat.',
        ),
        DashboardAction(
          label: 'Pengaturan sistem',
          icon: Icons.tune_rounded,
          detail:
              'Atur kategori alat, durasi sewa, dan kebijakan denda aplikasi.',
        ),
      ],
      summaryTitle: 'Kondisi akun & transaksi',
      summaryRows: const [
        ('Akun mitra rental', '—'),
        ('Akun guide', '—'),
        ('Penyewaan terlambat', '—'),
      ],
      note:
          'Dashboard admin hanya terbuka untuk role admin. Angka di atas masih '
          'placeholder sampai endpoint statistik dari Anggota A tersedia.',
    );
  }
}
