import 'package:flutter/material.dart';

import '../core/app_motion.dart';

/// Micro-interaction: mengecilkan elemen ke 97% saat ditekan.
/// Dipakai tombol utama dan tombol outline agar terasa "bisa disentuh".
class TactilePress extends StatefulWidget {
  const TactilePress({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<TactilePress> createState() => _TactilePressState();
}

class _TactilePressState extends State<TactilePress> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed && enabled ? widget.scale : 1,
        duration: const Duration(milliseconds: 130),
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}
