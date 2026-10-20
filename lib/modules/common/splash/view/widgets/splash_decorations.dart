import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/utils/functions/responsive.dart';

/// Breathing ring behind the logo. Owns its controller and repaints alone.
class PulseRing extends StatefulWidget {
  const PulseRing({super.key, required this.size});

  final double size;

  @override
  State<PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grow = widget.size * 0.18;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) {
          final v = _controller.value;
          return Container(
            width: widget.size + v * grow,
            height: widget.size + v * grow,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15 - v * 0.1),
                width: 2,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Three blinking dots.
class LoadingDots extends StatelessWidget {
  const LoadingDots({super.key});

  @override
  Widget build(BuildContext context) {
    final dot = 8.radius;
    return RepaintBoundary(
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                    margin: EdgeInsets.symmetric(horizontal: 5.width),
                    width: dot,
                    height: dot,
                    decoration: const BoxDecoration(
                      color: Colors.white54,
                      shape: BoxShape.circle,
                    ),
                  )
                  .animate(delay: (800 + i * 140).ms, onPlay: (c) => c.repeat())
                  .fade(begin: 0.2, end: 1.0, duration: 600.ms)
                  .then()
                  .fade(begin: 1.0, end: 0.2, duration: 600.ms),
          ],
        ),
      ),
    );
  }
}

/// Thin decorative circle outline.
class DecorativeCircle extends StatelessWidget {
  final double size;
  final double opacity;
  const DecorativeCircle({
    super.key,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 1.5,
        ),
      ),
    );
  }
}
