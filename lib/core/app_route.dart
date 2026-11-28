import 'package:flutter/material.dart';

import 'app_motion.dart';

/// Transisi halaman kustom: fade halus + slide vertikal tipis (3.5% tinggi layar).
/// Dipakai saat Login -> Home dan saat logout kembali ke Login.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({required Widget page})
      : super(
          transitionDuration: AppMotion.page,
          reverseTransitionDuration: AppMotion.pageReverse,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: AppMotion.curve,
              reverseCurve: AppMotion.curveReverse,
            );

            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.035),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}
