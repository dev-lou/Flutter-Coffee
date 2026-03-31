import 'dart:math' as math;
import 'package:flutter/material.dart';

class CoffeeBeansPainter extends CustomPainter {
  final double animation;
  final int beanCount;
  final Color color;

  CoffeeBeansPainter({
    required this.animation,
    this.beanCount = 12,
    this.color = const Color(0xFFC8860A),
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < beanCount; i++) {
      final seed = i * 137;
      final baseX = _pseudoRandom(seed, size.width);
      final baseY = _pseudoRandom(seed + 1, size.height);
      final speed = 0.3 + _pseudoRandom(seed + 2, 0.7);
      final scale = 0.4 + _pseudoRandom(seed + 3, 0.6);
      final rotationSpeed = _pseudoRandom(seed + 4, 2.0) - 1.0;

      final x = baseX + math.sin(animation * speed + i) * 15;
      final y = (baseY + animation * speed * 30) % (size.height + 40) - 20;
      final rotation = animation * rotationSpeed;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);

      final opacity = (0.06 + _pseudoRandom(seed + 5, 0.12)).clamp(0.0, 1.0);
      final beanPaint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      _drawBean(canvas, scale, beanPaint);

      canvas.restore();
    }
  }

  void _drawBean(Canvas canvas, double scale, Paint paint) {
    final path = Path();
    path.addOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: 10 * scale,
        height: 16 * scale,
      ),
    );
    canvas.drawPath(path, paint);

    final linePaint = Paint()
      ..color = paint.color.withValues(alpha: paint.color.a * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8 * scale;
    canvas.drawLine(Offset(0, -6 * scale), Offset(0, 6 * scale), linePaint);
  }

  double _pseudoRandom(int seed, double max) {
    return (math.Random(seed).nextDouble() * max);
  }

  @override
  bool shouldRepaint(covariant CoffeeBeansPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

class CoffeeBeansOverlay extends StatefulWidget {
  final Widget child;
  final Color beanColor;
  final int beanCount;

  const CoffeeBeansOverlay({
    super.key,
    required this.child,
    this.beanColor = const Color(0xFFC8860A),
    this.beanCount = 10,
  });

  @override
  State<CoffeeBeansOverlay> createState() => _CoffeeBeansOverlayState();
}

class _CoffeeBeansOverlayState extends State<CoffeeBeansOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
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
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: CoffeeBeansPainter(
                  animation: _controller.value,
                  beanCount: widget.beanCount,
                  color: widget.beanColor,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
