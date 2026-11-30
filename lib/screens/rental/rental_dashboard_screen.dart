import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../config/role_router.dart';
import '../../models/app_user.dart';
import '../../models/auth_session.dart';
import '../../services/auth_repository.dart';
import '../shared/dashboard_scaffold.dart';

/// Dashboard mandiri untuk role `rental` (mitra penyewaan alat).
/// Guard di [initState] menolak role lain dan mengarahkan ke halaman 403.
class RentalDashboardScreen extends StatefulWidget {
  const RentalDashboardScreen({
    super.key,
    required this.authRepository,
    required this.session,
  });

  final AuthRepository authRepository;
  final AuthSession session;

  @override
  State<RentalDashboardScreen> createState() => _RentalDashboardScreenState();
}

class _RentalDashboardScreenState extends State<RentalDashboardScreen> {
  late final bool _allowed = RoleRouter.canAccess(
    widget.session.user.role,
    UserRole.rental,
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
          attemptedScreen: UserRole.rental.dashboardTitle,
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
      requiredRole: UserRole.rental,
      headline: 'Kesiapan\narmada',
      subline: 'Kelola stok alat dan pengembalian hari ini.',
      // TODO: Sambungkan ke endpoint Anggota A (stok & transaksi mitra rental).
      metrics: const [
        DashboardMetric(label: 'Alat disewa', value: '—'),
        DashboardMetric(label: 'Stok tersedia', value: '—'),
        DashboardMetric(label: 'Kembali hari ini', value: '—'),
      ],
      actions: const [
        DashboardAction(
          label: 'Tambah alat',
          icon: Icons.add_box_outlined,
          detail:
              'Daftarkan alat baru beserta jumlah stok, harga sewa, dan foto kondisi alat.',
        ),
        DashboardAction(
          label: 'Perbarui stok',
          icon: Icons.inventory_2_outlined,
          detail:
              'Sesuaikan jumlah alat yang tersedia setelah penyewaan atau perbaikan.',
        ),
        DashboardAction(
          label: 'Konfirmasi kembali',
          icon: Icons.assignment_turned_in_outlined,
          detail:
              'Periksa kondisi alat yang dikembalikan dan tandai transaksi selesai.',
        ),
        DashboardAction(
          label: 'Riwayat transaksi',
          icon: Icons.history_rounded,
          detail:
              'Riwayat penyewaan alat milik mitra, termasuk status pembayaran.',
        ),
      ],
      summaryTitle: 'Status armada',
      summaryRows: const [
        ('Menunggu persetujuan', '—'),
        ('Alat perlu servis', '—'),
        ('Pendapatan bulan ini', '—'),
      ],
      note:
          'Dashboard mitra rental hanya terbuka untuk role rental. Data stok '
          'masih placeholder sampai endpoint dari Anggota A tersedia.',
    );
  }
}
