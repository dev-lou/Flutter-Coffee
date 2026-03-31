import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/drinks_data.dart';

class FlavorDecorationsPainter extends CustomPainter {
  final double animation;
  final List<FlavorDecoration> decorations;
  final double morphT;
  final bool isForeground;

  FlavorDecorationsPainter({
    required this.animation,
    required this.decorations,
    this.morphT = 1.0,
    this.isForeground = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Morph-in effect: decorations scale and fade in based on morphT
    final morphOpacity = morphT.clamp(0.0, 1.0);
    final morphScale = Curves.easeOutBack.transform(morphT).clamp(0.0, 1.5);

    for (int i = 0; i < decorations.length; i++) {
      final d = decorations[i];

      // Depth multipliers based on parallax layer
      final depthRadiusMult = isForeground ? 1.4 : 1.1;
      final depthSizeMult = isForeground ? 1.3 : 0.75;
      final depthAngleSpeed = isForeground ? 1.2 : 0.6;
      final depthOpacity = isForeground ? 0.95 : 0.65;

      // Position decorations in an orbit around the cup
      final angle = (i / decorations.length) * math.pi * 2 + animation * 0.4 * depthAngleSpeed;
      final radius = size.width * (0.35 + d.xOffset * 0.15) * depthRadiusMult;
      
      // Elliptical orbit (wider than tall)
      final centerX = size.width * 0.5 + math.cos(angle) * radius;
      final centerY = size.height * 0.5 + math.sin(angle) * (radius * 0.6);

      // Gentle float animation overlaid on orbit
      final drift = math.sin(animation * math.pi * 2 * d.speed + i * 2.1) * (isForeground ? 12 : 6);
      final driftX =
          math.cos(animation * math.pi * 2 * d.speed * 0.7 + i * 1.3) * (isForeground ? 8 : 4);
      final x = centerX + driftX;
      final y = centerY + drift;

      // Pulse scale
      final pulse =
          1.0 + math.sin(animation * math.pi * 2 * d.speed + i) * 0.08;
      final currentSize = d.size * pulse * morphScale * depthSizeMult;

      // Fade in based on morphT with staggered delay per decoration
      final staggerDelay = i * 0.15;
      final staggeredMorphT = ((morphT - staggerDelay) / (1.0 - staggerDelay))
          .clamp(0.0, 1.0);
      
      final decorationOpacity = staggeredMorphT * morphOpacity * depthOpacity;
      final rotation = animation * d.speed * math.pi * 0.5 * depthAngleSpeed;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);

      // Foreground gets drop shadow, Background gets camera depth-of-field blur
      final paint = Paint()
        ..color = d.color.withValues(alpha: decorationOpacity)
        ..style = PaintingStyle.fill;
        
      if (!isForeground) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
      } else {
        // Drop shadow for foreground
        canvas.drawShadow(
          Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: currentSize * 0.4)),
          Colors.black.withValues(alpha: 0.4 * decorationOpacity),
          12,
          true,
        );
      }

      switch (d.type) {
        case FlavorDecorationType.bean:
          _drawBean(canvas, currentSize, paint, decorationOpacity);
          break;
        case FlavorDecorationType.leaf:
          _drawLeaf(canvas, currentSize, paint, decorationOpacity);
          break;
        case FlavorDecorationType.strawberry:
          _drawStrawberry(canvas, currentSize, paint, decorationOpacity);
          break;
        case FlavorDecorationType.cocoa:
          _drawCocoaNib(canvas, currentSize, paint, decorationOpacity);
          break;
        case FlavorDecorationType.lavenderBud:
          _drawLavenderBud(canvas, currentSize, paint, decorationOpacity);
          break;
        case FlavorDecorationType.mango:
          _drawMangoSlice(canvas, currentSize, paint, decorationOpacity);
          break;
        case FlavorDecorationType.caramelDrip:
          _drawCaramelDrip(canvas, currentSize, paint, decorationOpacity);
          break;
        case FlavorDecorationType.sugarCrystal:
          _drawSugarCrystal(canvas, currentSize, paint, decorationOpacity);
          break;
      }

      canvas.restore();
    }
  }

  void _drawBean(Canvas canvas, double size, Paint paint, double opacity) {
    // Bean body
    final path = Path();
    path.addOval(
      Rect.fromCenter(center: Offset.zero, width: size * 0.65, height: size),
    );
    canvas.drawPath(path, paint);

    // Center crease line
    final linePaint = Paint()
      ..color = paint.color.withValues(alpha: opacity * 0.5)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    final creasePath = Path();
    creasePath.moveTo(0, -size * 0.4);
    creasePath.quadraticBezierTo(size * 0.12, 0, 0, size * 0.4);
    canvas.drawPath(creasePath, linePaint);

    // Subtle highlight
    final hlPaint = Paint()
      ..color = Colors.white.withValues(alpha: opacity * 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.12, -size * 0.15),
        width: size * 0.25,
        height: size * 0.35,
      ),
      hlPaint,
    );
  }

  void _drawLeaf(Canvas canvas, double size, Paint paint, double opacity) {
    final path = Path();
    path.moveTo(0, -size * 0.6);
    path.quadraticBezierTo(size * 0.7, -size * 0.2, size * 0.15, size * 0.5);
    path.quadraticBezierTo(0, size * 0.6, -size * 0.15, size * 0.5);
    path.quadraticBezierTo(-size * 0.7, -size * 0.2, 0, -size * 0.6);
    canvas.drawPath(path, paint);

    // Center vein
    final veinPaint = Paint()
      ..color = paint.color.withValues(alpha: opacity * 0.5)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, -size * 0.45), Offset(0, size * 0.4), veinPaint);

    // Side veins
    for (int v = -1; v <= 1; v += 2) {
      final vy = -size * 0.15 + v * size * 0.15;
      final veinPath = Path();
      veinPath.moveTo(0, vy);
      veinPath.quadraticBezierTo(
        size * 0.35 * v,
        vy - size * 0.08,
        size * 0.5 * v,
        vy,
      );
      canvas.drawPath(veinPath, veinPaint);
    }
  }

  void _drawStrawberry(
    Canvas canvas,
    double size,
    Paint paint,
    double opacity,
  ) {
    // Berry body
    final path = Path();
    path.moveTo(0, -size * 0.55);
    path.quadraticBezierTo(size * 0.65, -size * 0.15, size * 0.4, size * 0.45);
    path.quadraticBezierTo(0, size * 0.65, -size * 0.4, size * 0.45);
    path.quadraticBezierTo(-size * 0.65, -size * 0.15, 0, -size * 0.55);
    canvas.drawPath(path, paint);

    // Seeds (small dots)
    final seedPaint = Paint()
      ..color = Colors.yellow.withValues(alpha: opacity * 0.3)
      ..style = PaintingStyle.fill;
    final rng = math.Random(42);
    for (int s = 0; s < 6; s++) {
      final sx = (rng.nextDouble() - 0.5) * size * 0.4;
      final sy = -size * 0.1 + rng.nextDouble() * size * 0.4;
      canvas.drawCircle(Offset(sx, sy), size * 0.04, seedPaint);
    }

    // Stem
    final stemPaint = Paint()
      ..color = const Color(0xFF2E7D32).withValues(alpha: opacity * 0.6)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, -size * 0.55), Offset(0, -size * 0.8), stemPaint);

    // Leaf on top
    final topLeaf = Paint()
      ..color = const Color(0xFF2E7D32).withValues(alpha: opacity * 0.5)
      ..style = PaintingStyle.fill;
    final tlPath = Path();
    tlPath.moveTo(-size * 0.25, -size * 0.55);
    tlPath.quadraticBezierTo(-size * 0.4, -size * 0.75, 0, -size * 0.65);
    tlPath.quadraticBezierTo(
      size * 0.4,
      -size * 0.75,
      size * 0.25,
      -size * 0.55,
    );
    canvas.drawPath(tlPath, topLeaf);
  }

  void _drawCocoaNib(Canvas canvas, double size, Paint paint, double opacity) {
    final path = Path();
    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: size * 0.45,
          height: size * 0.7,
        ),
        Radius.circular(size * 0.1),
      ),
    );
    canvas.drawPath(path, paint);

    // Crack line
    final crackPaint = Paint()
      ..color = paint.color.withValues(alpha: opacity * 0.4)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    final crackPath = Path();
    crackPath.moveTo(-size * 0.1, -size * 0.3);
    crackPath.lineTo(size * 0.05, -size * 0.1);
    crackPath.lineTo(-size * 0.05, size * 0.1);
    crackPath.lineTo(size * 0.1, size * 0.3);
    canvas.drawPath(crackPath, crackPaint);

    // Highlight
    final hlPaint = Paint()
      ..color = Colors.white.withValues(alpha: opacity * 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.08, -size * 0.1),
        width: size * 0.15,
        height: size * 0.25,
      ),
      hlPaint,
    );
  }

  void _drawLavenderBud(
    Canvas canvas,
    double size,
    Paint paint,
    double opacity,
  ) {
    // Stem
    final stemPaint = Paint()
      ..color = const Color(0xFF5D6B3A).withValues(alpha: opacity * 0.5)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, size * 0.2), Offset(0, size * 0.6), stemPaint);

    // Small leaves on stem
    final leafPaint = Paint()
      ..color = const Color(0xFF5D6B3A).withValues(alpha: opacity * 0.4)
      ..style = PaintingStyle.fill;
    final leafPath = Path();
    leafPath.moveTo(0, size * 0.35);
    leafPath.quadraticBezierTo(
      size * 0.25,
      size * 0.25,
      size * 0.3,
      size * 0.4,
    );
    leafPath.quadraticBezierTo(size * 0.15, size * 0.42, 0, size * 0.35);
    canvas.drawPath(leafPath, leafPaint);

    // Bud cluster (3-5 small ovals in a row)
    for (int j = 0; j < 5; j++) {
      final by = -size * 0.35 + j * size * 0.14;
      final bx = (j % 2 == 0 ? -1 : 1) * size * 0.08;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bx, by),
          width: size * 0.22,
          height: size * 0.14,
        ),
        paint,
      );
    }

    // Top bud
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -size * 0.45),
        width: size * 0.16,
        height: size * 0.12,
      ),
      paint,
    );
  }

  void _drawMangoSlice(
    Canvas canvas,
    double size,
    Paint paint,
    double opacity,
  ) {
    // Mango wedge
    final path = Path();
    path.moveTo(-size * 0.45, size * 0.2);
    path.quadraticBezierTo(0, -size * 0.65, size * 0.45, size * 0.2);
    path.quadraticBezierTo(0, size * 0.4, -size * 0.45, size * 0.2);
    canvas.drawPath(path, paint);

    // Inner flesh highlight
    final fleshPaint = Paint()
      ..color = Colors.orangeAccent.withValues(alpha: opacity * 0.2)
      ..style = PaintingStyle.fill;
    final fleshPath = Path();
    fleshPath.moveTo(-size * 0.25, size * 0.1);
    fleshPath.quadraticBezierTo(0, -size * 0.35, size * 0.25, size * 0.1);
    fleshPath.quadraticBezierTo(0, size * 0.2, -size * 0.25, size * 0.1);
    canvas.drawPath(fleshPath, fleshPaint);

    // Seed/pit
    final seedPaint = Paint()
      ..color = paint.color.withValues(alpha: opacity * 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, size * 0.05),
        width: size * 0.12,
        height: size * 0.08,
      ),
      seedPaint,
    );

    // Stem
    final stemPaint = Paint()
      ..color = const Color(0xFF2E7D32).withValues(alpha: opacity * 0.5)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, -size * 0.55),
      Offset(size * 0.05, -size * 0.7),
      stemPaint,
    );
  }

  void _drawCaramelDrip(
    Canvas canvas,
    double size,
    Paint paint,
    double opacity,
  ) {
    // Drip shape
    final path = Path();
    path.moveTo(-size * 0.12, -size * 0.45);
    path.lineTo(size * 0.12, -size * 0.45);
    path.quadraticBezierTo(size * 0.18, -size * 0.15, size * 0.08, size * 0.25);
    path.quadraticBezierTo(0, size * 0.55, -size * 0.08, size * 0.25);
    path.quadraticBezierTo(
      -size * 0.18,
      -size * 0.15,
      -size * 0.12,
      -size * 0.45,
    );
    canvas.drawPath(path, paint);

    // Highlight
    final hlPaint = Paint()
      ..color = Colors.white.withValues(alpha: opacity * 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-size * 0.04, -size * 0.2),
        width: size * 0.06,
        height: size * 0.18,
      ),
      hlPaint,
    );
  }

  void _drawSugarCrystal(
    Canvas canvas,
    double size,
    Paint paint,
    double opacity,
  ) {
    // Diamond shape (rotated square)
    final path = Path();
    path.moveTo(0, -size * 0.5);
    path.lineTo(size * 0.35, 0);
    path.lineTo(0, size * 0.5);
    path.lineTo(-size * 0.35, 0);
    path.close();
    canvas.drawPath(path, paint);

    // Sparkle
    final sparklePaint = Paint()
      ..color = Colors.white.withValues(alpha: opacity * 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(-size * 0.1, -size * 0.15),
      size * 0.08,
      sparklePaint,
    );
  }

  @override
  bool shouldRepaint(covariant FlavorDecorationsPainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.decorations != decorations ||
        oldDelegate.morphT != morphT;
  }
}

class FlavorDecorationsOverlay extends StatefulWidget {
  final String drinkId;
  final Widget child;
  final double morphT;

  const FlavorDecorationsOverlay({
    super.key,
    required this.drinkId,
    required this.child,
    this.morphT = 1.0,
  });

  @override
  State<FlavorDecorationsOverlay> createState() =>
      _FlavorDecorationsOverlayState();
}

class _FlavorDecorationsOverlayState extends State<FlavorDecorationsOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final decorations = DrinkData.getDecorations(widget.drinkId);

    // Split decorations for parallax depth effect
    final bgDecorations = <FlavorDecoration>[];
    final fgDecorations = <FlavorDecoration>[];

    for (int i = 0; i < decorations.length; i++) {
      if (i.isEven) {
        bgDecorations.add(decorations[i]);
      } else {
        fgDecorations.add(decorations[i]);
      }
    }

    return Stack(
      children: [
        // Background layer: orbits behind the cup, blurred, smaller
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return IgnorePointer(
                child: CustomPaint(
                  painter: FlavorDecorationsPainter(
                    animation: _controller.value,
                    decorations: bgDecorations,
                    morphT: widget.morphT,
                    isForeground: false, // This triggers the depth blur
                  ),
                ),
              );
            },
          ),
        ),

        // The Cup
        widget.child,

        // Foreground layer: orbits in front of the cup, larger, casts shadows
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return IgnorePointer(
                child: CustomPaint(
                  painter: FlavorDecorationsPainter(
                    animation: _controller.value,
                    decorations: fgDecorations,
                    morphT: widget.morphT,
                    isForeground: true, // This triggers drop shadows and larger size
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
