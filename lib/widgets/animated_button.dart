import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../core/app_motion.dart';
import 'tactile_press.dart';

enum AnimatedButtonVariant { primary, outline, danger }

/// Tombol mobile: tinggi 52px (nyaman untuk ibu jari), sudut 14,
/// micro-interaction mengecil ke 97% saat ditekan, dan AnimatedSwitcher
/// untuk transisi label <-> spinner.
class AnimatedButton extends StatelessWidget {
  const AnimatedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.variant = AnimatedButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final AnimatedButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    final (Color background, Color foreground, Color border) = switch (variant) {
      AnimatedButtonVariant.primary => (
          enabled ? AppColors.accent : AppColors.accentMuted,
          Colors.white,
          Colors.transparent,
        ),
      AnimatedButtonVariant.outline => (
          AppColors.surface,
          enabled ? AppColors.ink : AppColors.inkFaint,
          enabled ? AppColors.ink : AppColors.lineStrong,
        ),
      AnimatedButtonVariant.danger => (
          enabled ? AppColors.danger : AppColors.dangerLine,
          Colors.white,
          Colors.transparent,
        ),
    };

    return TactilePress(
      onTap: enabled ? onPressed : null,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 1.2),
        ),
        child: AnimatedSwitcher(
          duration: AppMotion.fast,
          switchInCurve: AppMotion.curve,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.92, end: 1).animate(animation),
                child: child,
              ),
            );
          },
          child: isLoading
              ? SizedBox(
                  key: const ValueKey('loading'),
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(foreground),
                  ),
                )
              : Row(
                  key: const ValueKey('label'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                    if (icon != null) ...[
                      const SizedBox(width: 8),
                      Icon(icon, size: 17, color: foreground),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
