import 'dart:math' as math;
import 'package:flutter/material.dart';

class SteamParticle {
  double x;
  double y;
  double speed;
  double wobble;
  double size;
  double opacity;
  double life;

  SteamParticle({
    required this.x,
    required this.y,
    required this.speed,
    required this.wobble,
    required this.size,
    required this.opacity,
    required this.life,
  });
}

class SteamPainter extends CustomPainter {
  final double animation;
  final List<SteamParticle> particles;
  final Color color;

  SteamPainter({
    required this.animation,
    required this.particles,
    this.color = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final progress = (animation * p.speed + p.life) % 1.0;
      final currentY = p.y - progress * 80;
      final currentX = p.x + math.sin(progress * math.pi * 3 + p.wobble) * 8;
      final currentOpacity = p.opacity * (1.0 - progress) * 0.3;
      final currentSize = p.size * (1.0 + progress * 0.5);

      if (currentOpacity <= 0) continue;

      final paint = Paint()
        ..color = color.withValues(alpha: currentOpacity.clamp(0.0, 0.15))
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, currentSize * 0.8);

      canvas.drawCircle(Offset(currentX, currentY), currentSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SteamPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

class SteamEffect extends StatefulWidget {
  final Widget child;
  final Color steamColor;
  final double width;
  final double height;

  const SteamEffect({
    super.key,
    required this.child,
    this.steamColor = Colors.white,
    this.width = 60,
    this.height = 80,
  });

  @override
  State<SteamEffect> createState() => _SteamEffectState();
}

class _SteamEffectState extends State<SteamEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<SteamParticle> _particles;
  final _rng = math.Random(42);

  @override
  void initState() {
    super.initState();
    _particles = List.generate(8, (i) {
      return SteamParticle(
        x: 10 + _rng.nextDouble() * (widget.width - 20),
        y: widget.height * 0.8,
        speed: 0.5 + _rng.nextDouble() * 0.5,
        wobble: _rng.nextDouble() * math.pi * 2,
        size: 3 + _rng.nextDouble() * 5,
        opacity: 0.5 + _rng.nextDouble() * 0.5,
        life: _rng.nextDouble(),
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        Positioned(
          top: -widget.height * 0.3,
          left: 0,
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: SteamPainter(
                    animation: _controller.value,
                    particles: _particles,
                    color: widget.steamColor,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
