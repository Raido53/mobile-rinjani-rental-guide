import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_motion.dart';

/// Elemen masuk dengan fade + geser naik tipis (16px), memakai easeOutCubic.
/// [delay] dipakai untuk membuat ritme bertahap (staggered) antar elemen.
class FadeSlideEntry extends StatefulWidget {
  const FadeSlideEntry({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 16,
    this.duration = const Duration(milliseconds: 380),
  });

  final Widget child;
  final Duration delay;
  final double offsetY;
  final Duration duration;

  @override
  State<FadeSlideEntry> createState() => _FadeSlideEntryState();
}

class _FadeSlideEntryState extends State<FadeSlideEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final progress = _animation.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1 - progress)),
            child: child,
          ),
        );
      },
    );
  }
}
