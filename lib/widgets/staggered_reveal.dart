import 'package:flutter/material.dart';

import '../core/app_motion.dart';

/// Pembungkus animasi bertahap: fade + geser naik 16px.
/// Satu AnimationController di layar induk membagi waktu lewat [Interval],
/// jadi elemen muncul berurutan (staggered), bukan serentak.
class StaggeredReveal extends StatelessWidget {
  const StaggeredReveal({
    super.key,
    required this.animation,
    required this.child,
    this.offsetY = 16,
  });

  final Animation<double> animation;
  final Widget child;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final progress = animation.value;
        return Opacity(
          opacity: progress.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, offsetY * (1 - progress)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Helper untuk membuat panggung animasi dari satu controller induk.
/// Contoh: _stage(0.15, 0.65) -> mulai di 15% durasi, selesai di 65%.
Animation<double> introStage(
  AnimationController controller,
  double begin,
  double end,
) {
  return CurvedAnimation(
    parent: controller,
    curve: Interval(begin, end, curve: AppMotion.curve),
  );
}
