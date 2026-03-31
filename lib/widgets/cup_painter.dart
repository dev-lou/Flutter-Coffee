import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/color_lerp.dart';
import '../models/drink_model.dart';

class CupPainter extends CustomPainter {
  final FlavorColor colors;
  final double breathe;
  final VesselType vesselType;
  final bool showSteam;

  CupPainter({
    required this.colors,
    this.breathe = 0.0,
    this.vesselType = VesselType.glass,
    this.showSteam = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    switch (vesselType) {
      case VesselType.glass:
        _paintGlass(canvas, size);
        break;
      case VesselType.mug:
        _paintMug(canvas, size);
        break;
      case VesselType.espresso:
        _paintEspresso(canvas, size);
        break;
      case VesselType.tumbler:
        _paintTumbler(canvas, size);
        break;
    }

    canvas.restore();
  }

  // ===== GLASS VESSEL =====
  void _paintGlass(Canvas canvas, Size size) {
    final w = size.width * 0.40;
    final h = size.height * 0.48;
    final breatheOff = math.sin(breathe * math.pi * 2) * 3;

    final topY = -h;
    final botY = h * 0.92;
    final topW = w * 0.52;
    final botW = w * 0.40;
    final ellipseH = h * 0.09;

    _drawGroundShadow(canvas, w, botY);
    _drawGlassBody(canvas, topW, botW, topY, botY);
    _drawLiquid(canvas, topW, botW, topY, botY, breatheOff);
    _drawFoam(canvas, topW, topY, breatheOff);
    _drawGlassHighlight(canvas, topW, botW, topY, botY);
    _drawTopRim(canvas, topW, topY, ellipseH);
    _drawBottomEllipse(canvas, botW, botY, ellipseH * 0.7);
    _drawLabel(canvas, 0, (topY + botY) * 0.2, topW * 0.75);
    if (showSteam) _drawSteam(canvas, topW * 0.8, topY - 10);
  }

  void _paintMug(Canvas canvas, Size size) {
    final w = size.width * 0.44;
    final h = size.height * 0.40;
    final breatheOff = math.sin(breathe * math.pi * 2) * 3;

    final topY = -h;
    final botY = h * 0.88;
    final topW = w * 0.52;
    final botW = w * 0.48;
    final ellipseH = h * 0.09;

    _drawGroundShadow(canvas, w * 0.95, botY);
    _drawMugBody(canvas, topW, botW, topY, botY);
    _drawMugHandle(canvas, topW, topY, botY);
    _drawLiquid(canvas, topW, botW, topY, botY, breatheOff);
    _drawFoam(canvas, topW, topY, breatheOff);
    _drawCeramicHighlight(canvas, topW, botW, topY, botY);
    _drawTopRim(canvas, topW, topY, ellipseH);
    _drawBottomEllipse(canvas, botW, botY, ellipseH);
    _drawLabel(canvas, 0, (topY + botY) * 0.2, topW * 0.85);
    if (showSteam) _drawSteam(canvas, topW * 0.8, topY - 10);
  }

  void _paintEspresso(Canvas canvas, Size size) {
    final w = size.width * 0.55;
    final h = size.height * 0.28;
    final breatheOff = math.sin(breathe * math.pi * 2) * 2;

    final topY = -h * 0.85;
    final botY = h * 0.55;
    final topW = w * 0.32;
    final botW = w * 0.26;
    final ellipseH = h * 0.08;

    _drawSaucer(canvas, w * 0.48, botY + 6);
    _drawGroundShadow(canvas, w * 0.5, botY + 5);
    _drawEspressoBody(canvas, topW, botW, topY, botY);
    _drawLiquid(canvas, topW, botW, topY, botY, breatheOff);
    _drawCrema(canvas, topW, topY, breatheOff);
    _drawCeramicHighlight(canvas, topW, botW, topY, botY);
    _drawTopRim(canvas, topW, topY, ellipseH);
    _drawLabel(canvas, 0, (topY + botY) * 0.25, topW * 0.6);
    if (showSteam) _drawSteam(canvas, topW * 0.6, topY - 8);
  }

  void _paintTumbler(Canvas canvas, Size size) {
    final w = size.width * 0.38;
    final h = size.height * 0.50;
    final breatheOff = math.sin(breathe * math.pi * 2) * 2;

    final topY = -h;
    final botY = h * 0.88;
    final topW = w * 0.42;
    final botW = w * 0.38;
    final ellipseH = h * 0.06;

    _drawGroundShadow(canvas, w * 0.6, botY + 3);
    _drawTumblerBody(canvas, topW, botW, topY, botY);
    _drawLiquid(canvas, topW, botW, topY, botY, breatheOff);
    _drawIceCubes(canvas, topW, botW, topY, botY);
    _drawGlassHighlight(canvas, topW, botW, topY, botY);
    _drawTumblerLid(canvas, topW, topY, ellipseH);
    _drawBottomEllipse(canvas, botW, botY, ellipseH);
    _drawLabel(canvas, 0, (topY + botY) * 0.15, topW * 0.6);
  }

  // ===== SHARED DRAWING METHODS =====
  void _drawGroundShadow(Canvas canvas, double w, double botY) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, botY + 18), width: w * 1.3, height: 18),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, botY + 12),
        width: w * 0.85,
        height: 10,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );
  }

  void _drawGlassBody(
    Canvas canvas,
    double topW,
    double botW,
    double topY,
    double botY,
  ) {
    final path = Path()
      ..moveTo(-topW, topY)
      ..quadraticBezierTo(-botW - 5, (topY + botY) / 2, -botW, botY)
      ..lineTo(botW, botY)
      ..quadraticBezierTo(botW + 5, (topY + botY) / 2, topW, topY)
      ..close();

    // Outer fill
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0.04),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.04),
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ).createShader(Rect.fromLTRB(-topW, topY, topW, botY)),
    );

    // Glass edge
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawMugBody(
    Canvas canvas,
    double topW,
    double botW,
    double topY,
    double botY,
  ) {
    final path = Path()
      ..moveTo(-topW, topY)
      ..quadraticBezierTo(-topW - 4, (topY + botY) / 2, -botW, botY)
      ..lineTo(botW, botY)
      ..quadraticBezierTo(topW + 4, (topY + botY) / 2, topW, topY)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.08),
          ],
          stops: const [0.0, 0.3, 0.6, 1.0],
        ).createShader(Rect.fromLTRB(-topW, topY, topW, botY)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  void _drawEspressoBody(
    Canvas canvas,
    double topW,
    double botW,
    double topY,
    double botY,
  ) {
    final path = Path()
      ..moveTo(-topW, topY)
      ..quadraticBezierTo(-botW - 3, (topY + botY) / 2, -botW, botY)
      ..lineTo(botW, botY)
      ..quadraticBezierTo(botW + 3, (topY + botY) / 2, topW, topY)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.25),
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0.18),
          ],
        ).createShader(Rect.fromLTRB(-topW, topY, topW, botY)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  void _drawTumblerBody(
    Canvas canvas,
    double topW,
    double botW,
    double topY,
    double botY,
  ) {
    final path = Path()
      ..moveTo(-topW, topY)
      ..lineTo(-botW, botY)
      ..lineTo(botW, botY)
      ..lineTo(topW, topY)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.10),
          ],
        ).createShader(Rect.fromLTRB(-topW, topY, topW, botY)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawLiquid(
    Canvas canvas,
    double topW,
    double botW,
    double topY,
    double botY,
    double breathe,
  ) {
    final liqTop = topY + (botY - topY) * 0.16 + breathe;
    final liqBot = botY - 8;
    final liqTopW = topW * 0.90;
    final liqBotW = botW * 0.88;

    // Main liquid
    final liqPath = Path()
      ..moveTo(-liqTopW, liqTop)
      ..quadraticBezierTo(-liqBotW - 3, (liqTop + liqBot) / 2, -liqBotW, liqBot)
      ..lineTo(liqBotW, liqBot)
      ..quadraticBezierTo(liqBotW + 3, (liqTop + liqBot) / 2, liqTopW, liqTop)
      ..close();

    final liqPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          colors.liquidTop,
          colors.liquidMid,
          colors.liquidMid,
          colors.liquidBot,
        ],
        stops: const [0.0, 0.3, 0.6, 1.0],
      ).createShader(Rect.fromLTRB(-topW, liqTop, topW, liqBot));
    canvas.drawPath(liqPath, liqPaint);

    // Surface highlight
    final surfPath = Path()
      ..moveTo(-liqTopW * 0.95, liqTop + 3)
      ..quadraticBezierTo(-liqTopW * 0.4, liqTop - 5, 0, liqTop + 1)
      ..quadraticBezierTo(liqTopW * 0.4, liqTop - 4, liqTopW * 0.95, liqTop + 3)
      ..lineTo(liqTopW * 0.85, liqTop + 12)
      ..lineTo(-liqTopW * 0.85, liqTop + 12)
      ..close();
    canvas.drawPath(
      surfPath,
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    // Left glass highlight
    final hlPath = Path()
      ..moveTo(-liqTopW + 8, liqTop + 15)
      ..quadraticBezierTo(
        -liqBotW + 5,
        (liqTop + liqBot) / 2,
        -liqBotW + 10,
        liqBot - 20,
      )
      ..lineTo(-liqBotW + 24, liqBot - 20)
      ..quadraticBezierTo(
        -topW + 12,
        (liqTop + liqBot) / 2 + 10,
        -topW + 18,
        liqTop + 15,
      )
      ..close();
    canvas.drawPath(
      hlPath,
      Paint()..color = Colors.white.withValues(alpha: 0.08),
    );

    // Right shadow edge
    final shadowEdgePath = Path()
      ..moveTo(liqTopW - 8, liqTop + 20)
      ..quadraticBezierTo(
        liqBotW - 6,
        (liqTop + liqBot) / 2,
        liqBotW - 4,
        liqBot - 25,
      )
      ..lineTo(liqBotW - 16, liqBot - 25)
      ..quadraticBezierTo(
        liqBotW - 18,
        (liqTop + liqBot) / 2,
        liqTopW - 18,
        liqTop + 20,
      )
      ..close();
    canvas.drawPath(
      shadowEdgePath,
      Paint()..color = Colors.black.withValues(alpha: 0.10),
    );
  }

  void _drawFoam(Canvas canvas, double topW, double topY, double breathe) {
    final foamY = topY + breathe;
    final foamW = topW * 0.92;

    // Foam base
    final foamPath = Path()
      ..moveTo(-foamW, foamY + 5)
      ..quadraticBezierTo(-foamW * 0.65, foamY - 15, -foamW * 0.35, foamY + 4)
      ..quadraticBezierTo(-foamW * 0.1, foamY - 9, 0, foamY + 2)
      ..quadraticBezierTo(foamW * 0.1, foamY - 10, foamW * 0.35, foamY + 4)
      ..quadraticBezierTo(foamW * 0.65, foamY - 13, foamW, foamY + 5)
      ..lineTo(foamW, foamY + 22)
      ..lineTo(-foamW, foamY + 22)
      ..close();

    canvas.drawPath(
      foamPath,
      Paint()..color = colors.foam.withValues(alpha: 0.88),
    );

    // Foam bubbles
    final rng = math.Random(42);
    for (int i = 0; i < 16; i++) {
      final bx = (rng.nextDouble() - 0.5) * foamW * 1.7;
      final by = foamY + rng.nextDouble() * 18;
      final br = 1.5 + rng.nextDouble() * 4.5;
      canvas.drawCircle(
        Offset(bx, by),
        br,
        Paint()
          ..color = Colors.white.withValues(
            alpha: 0.35 + rng.nextDouble() * 0.25,
          ),
      );
    }

    // Foam edge highlight
    final edgePath = Path()
      ..moveTo(-foamW * 0.8, foamY)
      ..quadraticBezierTo(0, foamY - 8, foamW * 0.8, foamY);
    canvas.drawPath(
      edgePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawCrema(Canvas canvas, double topW, double topY, double breathe) {
    final cremaY = topY + breathe + 4;
    final cremaW = topW * 0.88;

    // Crema base
    final cremaPath = Path()
      ..moveTo(-cremaW, cremaY + 4)
      ..quadraticBezierTo(-cremaW * 0.5, cremaY - 10, 0, cremaY + 2)
      ..quadraticBezierTo(cremaW * 0.5, cremaY - 8, cremaW, cremaY + 4)
      ..lineTo(cremaW, cremaY + 16)
      ..lineTo(-cremaW, cremaY + 16)
      ..close();

    final cremaPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          colors.foam.withValues(alpha: 0.92),
          colors.foam.withValues(alpha: 0.75),
        ],
      ).createShader(Rect.fromLTRB(-cremaW, cremaY, cremaW, cremaY + 16));
    canvas.drawPath(cremaPath, cremaPaint);

    // Crema swirls
    for (int i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset((i - 1) * cremaW * 0.25, cremaY + 6),
          width: cremaW * 0.35,
          height: 10,
        ),
        0,
        math.pi * 1.3,
        false,
        Paint()
          ..color = colors.liquidTop.withValues(alpha: 0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  void _drawGlassHighlight(
    Canvas canvas,
    double topW,
    double botW,
    double topY,
    double botY,
  ) {
    // Left inner shadow (provides deep 3D volume)
    final shadowPath = Path()
      ..moveTo(-topW, topY)
      ..quadraticBezierTo(-botW - 5, (topY + botY) / 2, -botW, botY)
      ..lineTo(-botW * 0.7, botY)
      ..quadraticBezierTo(-topW * 0.7, (topY + botY) / 2, -topW * 0.7, topY)
      ..close();
    
    canvas.drawPath(
      shadowPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.black.withValues(alpha: 0.6),
            Colors.black.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(-topW, topY, topW * 0.3, botY - topY)),
    );

    // Right inner bounce light (ambient reflection)
    final bouncePath = Path()
      ..moveTo(topW, topY)
      ..quadraticBezierTo(botW + 5, (topY + botY) / 2, botW, botY)
      ..lineTo(botW * 0.8, botY)
      ..quadraticBezierTo(topW * 0.8, (topY + botY) / 2, topW * 0.8, topY)
      ..close();
    
    canvas.drawPath(
      bouncePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            colors.accent.withValues(alpha: 0.4),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(topW * 0.8, topY, topW * 0.2, botY - topY)),
    );

    // Intense left specular highlight (studio softbox reflection)
    final hlPath = Path()
      ..moveTo(-topW * 0.85, topY + 15)
      ..quadraticBezierTo(-botW * 0.83, (topY + botY) / 2, -botW * 0.73, botY - 10)
      ..lineTo(-botW * 0.65, botY - 10)
      ..quadraticBezierTo(-topW * 0.75, (topY + botY) / 2, -topW * 0.75, topY + 15)
      ..close();

    canvas.drawPath(
      hlPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0.95),
            Colors.white.withValues(alpha: 0.4),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.15, 0.4, 0.8, 1.0],
        ).createShader(Rect.fromLTWH(-topW, topY, topW, botY - topY)),
    );

    // Sharp secondary right highlight (rim light)
    final rimLightPath = Path()
      ..moveTo(topW * 0.92, topY + 40)
      ..quadraticBezierTo(botW * 0.90, (topY + botY) / 2, botW * 0.88, botY - 30)
      ..lineTo(botW * 0.86, botY - 30)
      ..quadraticBezierTo(topW * 0.88, (topY + botY) / 2, topW * 0.90, topY + 40)
      ..close();
      
    canvas.drawPath(
      rimLightPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );

    // Bright intense dot highlights for wet glossy look
    canvas.drawCircle(
      Offset(-topW * 0.80, topY + 30),
      4.5,
      Paint()..color = Colors.white.withValues(alpha: 0.95)..maskFilter = const MaskFilter.blur(BlurStyle.solid, 1),
    );
    canvas.drawCircle(
      Offset(-topW * 0.82, topY + 45),
      2.5,
      Paint()..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  void _drawCeramicHighlight(
    Canvas canvas,
    double topW,
    double botW,
    double topY,
    double botY,
  ) {
    // Left inner shadow (deep ceramic volume)
    final shadowPath = Path()
      ..moveTo(-topW, topY)
      ..quadraticBezierTo(-botW - 4, (topY + botY) / 2, -botW, botY)
      ..lineTo(-botW * 0.65, botY)
      ..quadraticBezierTo(-topW * 0.65, (topY + botY) / 2, -topW * 0.65, topY)
      ..close();
    
    canvas.drawPath(
      shadowPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.black.withValues(alpha: 0.7),
            Colors.black.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(-topW, topY, topW * 0.35, botY - topY)),
    );

    // Warm right bounce light (ceramic ambient reflection)
    final bouncePath = Path()
      ..moveTo(topW, topY)
      ..quadraticBezierTo(botW + 4, (topY + botY) / 2, botW, botY)
      ..lineTo(botW * 0.75, botY)
      ..quadraticBezierTo(topW * 0.75, (topY + botY) / 2, topW * 0.75, topY)
      ..close();
    
    canvas.drawPath(
      bouncePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            colors.accent.withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(topW * 0.75, topY, topW * 0.25, botY - topY)),
    );

    // Intense left specular highlight (studio softbox reflection on ceramic)
    final hlPath = Path()
      ..moveTo(-topW * 0.82, topY + 15)
      ..quadraticBezierTo(-botW * 0.80, (topY + botY) / 2, -botW * 0.65, botY - 12)
      ..lineTo(-botW * 0.55, botY - 12)
      ..quadraticBezierTo(-topW * 0.68, (topY + botY) / 2, -topW * 0.68, topY + 15)
      ..close();

    canvas.drawPath(
      hlPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.5),
            Colors.white.withValues(alpha: 0.7),
            Colors.white.withValues(alpha: 0.3),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.15, 0.45, 0.75, 1.0],
        ).createShader(Rect.fromLTWH(-topW, topY, topW * 0.35, botY - topY))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // Bright spot
    canvas.drawCircle(
      Offset(-topW * 0.70, topY + 45),
      3.0,
      Paint()..color = Colors.white.withValues(alpha: 0.45)..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2),
    );
  }

  void _drawTopRim(
    Canvas canvas,
    double topW,
    double topY,
    double ellipseH,
  ) {
    final rimRect = Rect.fromCenter(
      center: Offset(0, topY),
      width: topW * 2 + 12,
      height: ellipseH * 2.8,
    );

    // Inner shadow in the rim for depth
    canvas.drawOval(
      rimRect,
      Paint()..shader = RadialGradient(
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.25),
        ],
        stops: const [0.7, 1.0],
      ).createShader(rimRect),
    );

    // Back arc (rim shadow)
    canvas.drawArc(
      rimRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Front arc (bright rim light)
    canvas.drawArc(
      rimRect,
      0,
      math.pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    // Front-left highlight
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(-topW * 0.45, topY),
        width: topW * 0.7,
        height: ellipseH * 1.8,
      ),
      -math.pi * 0.75,
      math.pi * 0.35,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 1),
    );
  }

  void _drawBottomEllipse(
    Canvas canvas,
    double botW,
    double botY,
    double ellipseH,
  ) {
    final botRect = Rect.fromCenter(
      center: Offset(0, botY),
      width: botW * 2,
      height: ellipseH * 2.2,
    );
    canvas.drawOval(
      botRect,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );
    canvas.drawOval(
      botRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawSaucer(Canvas canvas, double w, double y) {
    // Outer saucer
    final outerRect = Rect.fromCenter(
      center: Offset(0, y),
      width: w * 2,
      height: 18,
    );
    canvas.drawOval(
      outerRect,
      Paint()..color = Colors.white.withValues(alpha: 0.10),
    );
    canvas.drawOval(
      outerRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Inner ring
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, y), width: w * 1.2, height: 12),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Saucer highlight
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(-w * 0.3, y - 2),
        width: w * 0.8,
        height: 10,
      ),
      -math.pi * 0.8,
      math.pi * 0.4,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawMugHandle(Canvas canvas, double topW, double topY, double botY) {
    final hx = topW + 8;
    final hy = (topY + botY) / 2;

    // Handle shadow
    canvas.drawPath(
      Path()
        ..moveTo(hx + 2, hy - 26)
        ..cubicTo(hx + 30, hy - 22, hx + 30, hy + 22, hx + 2, hy + 26),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );

    // Handle body
    final handlePath = Path()
      ..moveTo(hx, hy - 28)
      ..cubicTo(hx + 28, hy - 24, hx + 28, hy + 24, hx, hy + 28);

    canvas.drawPath(
      handlePath,
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.drawPath(
      handlePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // Handle highlight
    canvas.drawArc(
      Rect.fromCenter(center: Offset(hx + 18, hy), width: 16, height: 48),
      -math.pi * 0.55,
      math.pi * 0.35,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawIceCubes(
    Canvas canvas,
    double topW,
    double botW,
    double topY,
    double botY,
  ) {
    final rng = math.Random(99);
    final liqTop = topY + (botY - topY) * 0.18;
    final liqBot = botY - 15;

    for (int i = 0; i < 6; i++) {
      final ix = (rng.nextDouble() - 0.5) * topW * 1.6;
      final iy = liqTop + 30 + rng.nextDouble() * (liqBot - liqTop - 60);
      final iw = 14 + rng.nextDouble() * 12;
      final ih = 12 + rng.nextDouble() * 10;
      final rotation = (rng.nextDouble() - 0.5) * 0.5;

      canvas.save();
      canvas.translate(ix, iy);
      canvas.rotate(rotation);

      final iceRect = Rect.fromCenter(
        center: Offset.zero,
        width: iw,
        height: ih,
      );
      final iceRRect = RRect.fromRectAndRadius(
        iceRect,
        const Radius.circular(4),
      );

      // Ice body
      canvas.drawRRect(
        iceRRect,
        Paint()..color = Colors.white.withValues(alpha: 0.14),
      );
      canvas.drawRRect(
        iceRRect,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

      // Ice highlight (top-left)
      canvas.drawRect(
        Rect.fromLTWH(-iw / 2 + 3, -ih / 2 + 3, iw * 0.35, ih * 0.4),
        Paint()..color = Colors.white.withValues(alpha: 0.25),
      );

      // Ice shadow (bottom-right)
      canvas.drawRect(
        Rect.fromLTWH(iw * 0.1, ih * 0.1, iw * 0.3, ih * 0.25),
        Paint()..color = Colors.black.withValues(alpha: 0.08),
      );

      canvas.restore();
    }
  }

  void _drawTumblerLid(
    Canvas canvas,
    double topW,
    double topY,
    double ellipseH,
  ) {
    final lidY = topY - 4;

    // Lid band
    final bandPath = Path()
      ..moveTo(-topW - 3, lidY + 5)
      ..lineTo(-topW - 5, lidY - 4)
      ..lineTo(topW + 5, lidY - 4)
      ..lineTo(topW + 3, lidY + 5)
      ..close();

    canvas.drawPath(
      bandPath,
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    canvas.drawPath(
      bandPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Dome
    final domePath = Path()
      ..moveTo(-topW + 10, lidY - 4)
      ..quadraticBezierTo(0, lidY - 22, topW - 10, lidY - 4)
      ..lineTo(topW + 5, lidY - 4)
      ..lineTo(-topW - 5, lidY - 4)
      ..close();

    canvas.drawPath(
      domePath,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );
    canvas.drawPath(
      domePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Dome highlight
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(-topW * 0.2, lidY - 10),
        width: topW * 0.8,
        height: 12,
      ),
      -math.pi * 0.7,
      math.pi * 0.3,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Straw hole
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, lidY - 12), width: 14, height: 6),
      Paint()..color = colors.liquidTop.withValues(alpha: 0.5),
    );
  }

  void _drawLabel(Canvas canvas, double cx, double cy, double w) {
    final h = 32.0;
    final rect = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);

    // Label background
    final labelPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0.02),
        ],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      labelPaint,
    );

    // Label border
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()
        ..color = colors.accent.withValues(alpha: 0.50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // LOU. text
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'LOU.',
        style: TextStyle(
          color: colors.accent.withValues(alpha: 0.80),
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - textPainter.height / 2),
    );
  }

  void _drawSteam(Canvas canvas, double topW, double topY) {
    final baseY = topY - 18;
    final rng = math.Random(42);

    for (int i = 0; i < 8; i++) {
      final x = (rng.nextDouble() - 0.5) * topW * 1.5;
      final speed = 0.3 + rng.nextDouble() * 0.5;
      final phase = breathe * math.pi * 2 * speed + i * 1.2;
      final progress = (math.sin(phase) + 1) / 2;
      final y = baseY - progress * 55;
      final wobble = math.sin(phase * 2.5) * 12;
      final opacity = (1.0 - progress) * 0.22;
      final sz = 6 + rng.nextDouble() * 10;

      if (opacity <= 0) continue;

      canvas.drawCircle(
        Offset(x + wobble, y),
        sz,
        Paint()
          ..color = colors.foam.withValues(alpha: opacity.clamp(0.0, 0.25))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CupPainter oldDelegate) {
    return oldDelegate.colors != colors ||
        oldDelegate.breathe != breathe ||
        oldDelegate.vesselType != vesselType ||
        oldDelegate.showSteam != showSteam;
  }
}
