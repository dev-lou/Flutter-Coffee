import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Subtle animated geometric diamond grid pattern overlay.
/// Adds depth and luxury to dark backgrounds — very low opacity.
class GeometricPatternBackground extends StatefulWidget {
  final Color color;
  final double opacity;

  const GeometricPatternBackground({
    super.key,
    this.color = const Color(0xFFC8860A),
    this.opacity = 0.04,
  });

  @override
  State<GeometricPatternBackground> createState() =>
      _GeometricPatternBackgroundState();
}

class _GeometricPatternBackgroundState extends State<GeometricPatternBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return IgnorePointer(
          child: CustomPaint(
            painter: _GeometricPatternPainter(
              color: widget.color,
              opacity: widget.opacity,
              drift: _controller.value,
            ),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}

class _GeometricPatternPainter extends CustomPainter {
  final Color color;
  final double opacity;
  final double drift;

  _GeometricPatternPainter({
    required this.color,
    required this.opacity,
    required this.drift,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: opacity * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    // Diamond grid spacing
    const spacing = 65.0;
    final driftOffset = drift * spacing * 0.3;

    // Draw diamond grid lines (diagonal hatching)
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      final adjustedI = i + driftOffset;

      // Top-left to bottom-right diagonals
      canvas.drawLine(
        Offset(adjustedI, 0),
        Offset(adjustedI + size.height, size.height),
        paint,
      );

      // Top-right to bottom-left diagonals
      canvas.drawLine(
        Offset(adjustedI + size.height, 0),
        Offset(adjustedI, size.height),
        paint,
      );
    }

    // Draw corner accent diamonds at intersections
    final rng = math.Random(42);
    for (double x = 0; x < size.width + spacing; x += spacing) {
      for (double y = 0; y < size.height + spacing; y += spacing) {
        if (rng.nextDouble() > 0.12) continue; // Only some intersections

        final cx = x + driftOffset * 0.5;
        final cy = y;
        final diamondSize = 8.0 + rng.nextDouble() * 6;

        final path = Path()
          ..moveTo(cx, cy - diamondSize)
          ..lineTo(cx + diamondSize, cy)
          ..lineTo(cx, cy + diamondSize)
          ..lineTo(cx - diamondSize, cy)
          ..close();

        canvas.drawPath(path, glowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricPatternPainter old) =>
      old.drift != drift || old.opacity != opacity || old.color != color;
}
