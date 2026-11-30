import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../config/role_router.dart';
import '../../models/app_user.dart';
import '../../models/auth_session.dart';
import '../../services/auth_repository.dart';
import '../shared/dashboard_scaffold.dart';

/// Halaman utama khusus role `customer`.
///
/// ISOLASI: route guard di [initState] menolak admin/rental/guide (dan role
/// tanpa role yang dikenali) dan mengarahkan mereka ke halaman 403, sehingga
/// halaman ini tidak pernah bisa diakses role lain.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({
    super.key,
    required this.authRepository,
    required this.session,
  });

  final AuthRepository authRepository;
  final AuthSession session;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  late final bool _allowed = RoleRouter.canAccess(
    widget.session.user.role,
    UserRole.customer,
  );

  @override
  void initState() {
    super.initState();
    // Route guard: hanya customer yang boleh berada di halaman ini.
    if (!_allowed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        RoleRouter.openForbidden(
          context,
          authRepository: widget.authRepository,
          session: widget.session,
          attemptedScreen: UserRole.customer.dashboardTitle,
          message:
              'Halaman utama Customer terisolasi dan hanya bisa dibuka oleh '
              'akun dengan role customer.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Jangan bangun konten customer barang sekejap pun untuk role lain.
    if (!_allowed) return const Scaffold(backgroundColor: AppColors.canvas);

    final firstName = widget.session.user.name.split(' ').first;

    return DashboardScaffold(
      authRepository: widget.authRepository,
      session: widget.session,
      requiredRole: UserRole.customer,
      headline: 'Halo, $firstName.',
      subline: 'Siap merencanakan pendakian berikutnya?',
      // TODO: Sambungkan ke endpoint Anggota A (ringkasan penyewaan customer).
      metrics: const [
        DashboardMetric(label: 'Penyewaan aktif', value: '—'),
        DashboardMetric(label: 'Jatuh tempo', value: '—'),
        DashboardMetric(label: 'Alat siap sewa', value: '—'),
      ],
      actions: const [
        DashboardAction(
          label: 'Sewa alat',
          icon: Icons.backpack_outlined,
          detail:
              'Daftar alat pendakian beserta stok dan harga sewa akan muncul di sini.',
        ),
        DashboardAction(
          label: 'Riwayat sewa',
          icon: Icons.receipt_long_outlined,
          detail:
              'Semua transaksi penyewaan Anda akan ditampilkan di sini, lengkap dengan status pembayaran.',
        ),
        DashboardAction(
          label: 'Jadwal kembali',
          icon: Icons.event_available_outlined,
          detail:
              'Pengingat tanggal pengembalian alat dan denda keterlambatan akan tampil di sini.',
        ),
        DashboardAction(
          label: 'Bantuan',
          icon: Icons.support_agent_rounded,
          detail:
              'Kanal bantuan untuk kendala penyewaan, pengembalian, maupun pembayaran.',
        ),
      ],
      summaryTitle: 'Ringkasan penyewaan',
      summaryRows: const [
        ('Penyewaan berjalan', '—'),
        ('Pengembalian terdekat', '—'),
        ('Tagihan belum dibayar', '—'),
      ],
      note:
          'Halaman ini khusus akun Customer — role admin, rental, dan guide '
          'tidak bisa membukanya. Data di atas masih placeholder sampai kontrak '
          'API final dari Anggota A tersedia.',
    );
  }
}
