import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../core/app_motion.dart';

enum BannerTone { error, success, info }

/// Satu pesan singkat untuk banner. Dioper sebagai `null` saat tidak ada pesan.
class BannerNotice {
  const BannerNotice(this.message, {this.tone = BannerTone.error});

  final String message;
  final BannerTone tone;
}

/// Banner notifikasi yang muncul/menghilang dengan fade + geser turun tipis.
/// AnimatedSize membuat layout di bawahnya ikut bergerak halus (tidak "lompat").
class AnimatedBanner extends StatelessWidget {
  const AnimatedBanner({super.key, required this.notice});

  final BannerNotice? notice;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.base,
        switchInCurve: AppMotion.curve,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.12),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: notice == null
            ? const SizedBox.shrink(key: ValueKey('empty'))
            : _BannerBody(key: ValueKey(notice!.message), notice: notice!),
      ),
    );
  }
}

class _BannerBody extends StatelessWidget {
  const _BannerBody({super.key, required this.notice});

  final BannerNotice notice;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color border, Color foreground, IconData icon) =
        switch (notice.tone) {
      BannerTone.error => (
          AppColors.dangerTint,
          AppColors.dangerLine,
          AppColors.danger,
          Icons.error_outline_rounded,
        ),
      BannerTone.success => (
          AppColors.successTint,
          AppColors.accentMuted,
          AppColors.success,
          Icons.check_circle_outline_rounded,
        ),
      BannerTone.info => (
          AppColors.surface,
          AppColors.line,
          AppColors.inkBody,
          Icons.info_outline_rounded,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 17, color: foreground),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                notice.message,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
