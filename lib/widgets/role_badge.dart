import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/app_user.dart';

/// Warna aksen per role. Dipakai hanya pada badge dan ikon kecil,
/// sehingga porsi 10% aksen pada palet tetap terjaga.
Color roleAccent(UserRole? role) => switch (role) {
      UserRole.customer => AppColors.accent,
      UserRole.admin => AppColors.cobalt,
      UserRole.rental => AppColors.warning,
      UserRole.guide => AppColors.teal,
      null => AppColors.inkMuted,
    };

Color roleTint(UserRole? role) => switch (role) {
      UserRole.customer => AppColors.accentTint,
      UserRole.admin => AppColors.cobaltTint,
      UserRole.rental => AppColors.warningTint,
      UserRole.guide => AppColors.tealTint,
      null => AppColors.canvas,
    };

IconData roleIcon(UserRole? role) => switch (role) {
      UserRole.customer => Icons.person_outline_rounded,
      UserRole.admin => Icons.admin_panel_settings_outlined,
      UserRole.rental => Icons.storefront_outlined,
      UserRole.guide => Icons.terrain_rounded,
      null => Icons.help_outline_rounded,
    };

/// Penanda role yang jelas di header setiap dashboard.
class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.role, this.compact = false});

  final UserRole? role;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = roleAccent(role);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: roleTint(role),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(roleIcon(role), size: compact ? 11 : 13, color: accent),
          const SizedBox(width: 5),
          Text(
            role?.dashboardTitle ?? 'Tanpa role',
            style: TextStyle(
              fontSize: compact ? 9.5 : 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
