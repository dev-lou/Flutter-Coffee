import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Editorial Sky page canvas.
///
/// Layers (back to front):
/// 1. Soft sky radial glows on ice paper
/// 2. Dot grid that fades toward the edges
/// 3. Fine paper grain
/// 4. One giant faded backdrop word
/// 5. Page content
///
/// Used behind every route so all pages share the same surface language.
class EditorialBackdrop extends StatelessWidget {
  final Widget child;
  const EditorialBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppTheme.background),
        // Sky glows (tokens.css dark/light recipe, light mode).
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.82, -1.0),
              radius: 1.25,
              colors: [Color(0x4793C5FD), Color(0x0093C5FD)],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-1.05, 0.15),
              radius: 0.95,
              colors: [Color(0x52BFDBFE), Color(0x00BFDBFE)],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.75, 1.05),
              radius: 1.0,
              colors: [Color(0x1A60A5FA), Color(0x0060A5FA)],
            ),
          ),
        ),
        const Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: DotGridPainter())),
        ),
        const Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: GrainPainter())),
        ),
        const Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: RingDecorPainter())),
        ),
        // Giant faded word, drawn on canvas (no text underline or baseline).
        Positioned(
          top: MediaQuery.of(context).size.height * 0.06,
          left: 0,
          right: 0,
          height: (MediaQuery.of(context).size.width * 0.34).clamp(96.0, 260.0),
          child: const IgnorePointer(
            child: CustomPaint(painter: BackdropWordPainter()),
          ),
        ),
        child,
      ],
    );
  }
}

/// Giant faded "LOU." word for the page backdrop. Drawn with a
/// [TextPainter] so it has no decoration, underline, or baseline artifact.
class BackdropWordPainter extends CustomPainter {
  const BackdropWordPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final style = AppFonts.heading(
      fontSize: (size.width * 0.34).clamp(96.0, 260.0),
      fontWeight: FontWeight.w800,
      color: AppTheme.accent.withValues(alpha: 0.075),
      letterSpacing: -0.05 * 200,
      height: 0.9,
    );
    final tp = TextPainter(
      text: TextSpan(text: 'LOU.', style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    tp.paint(canvas, Offset((size.width - tp.width) / 2, 0));
  }

  @override
  bool shouldRepaint(covariant BackdropWordPainter oldDelegate) => false;
}

/// Dot grid: 26px cells of small cobalt dots, faded with a radial mask.
class DotGridPainter extends CustomPainter {
  final double opacity;
  final double spacing;

  const DotGridPainter({this.opacity = 1.0, this.spacing = 26});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Full-screen texture: never fades to zero. The alpha only changes
    // gently (stronger near the top, lighter at the bottom edge) so the
    // grid covers the whole page and still stays quiet behind text.
    int a(int base) => (base * opacity).round().clamp(0, 255);

    final paint = Paint()
      ..color = Color.fromARGB(a(0x66), 29, 79, 143)
      ..shader = RadialGradient(
        center: const Alignment(0, -0.45),
        radius: 1.15,
        colors: [
          Color.fromARGB(a(0x70), 29, 79, 143),
          Color.fromARGB(a(0x4D), 29, 79, 143),
          Color.fromARGB(a(0x33), 29, 79, 143),
        ],
        stops: const [0.15, 0.6, 1.0],
      ).createShader(rect);

    final crossPaint = Paint()
      ..color = const Color(0x471D4F8F)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final crossShader = RadialGradient(
      center: const Alignment(0, -0.45),
      radius: 1.15,
      colors: [
        Color.fromARGB(a(0x55), 29, 79, 143),
        Color.fromARGB(a(0x2E), 29, 79, 143),
      ],
      stops: const [0.3, 1.0],
    ).createShader(rect);
    crossPaint.shader = crossShader;

    final offsetX = (size.width % spacing) / 2;
    int row = 0;
    for (double y = spacing / 2; y < size.height; y += spacing) {
      int col = 0;
      for (double x = offsetX; x < size.width; x += spacing) {
        // Sparse plus marks between the dots give a printed-grid feel.
        if (row.isEven && col.isEven) {
          canvas.drawLine(
            Offset(x - 3, y),
            Offset(x + 3, y),
            crossPaint,
          );
          canvas.drawLine(
            Offset(x, y - 3),
            Offset(x, y + 3),
            crossPaint,
          );
        } else {
          canvas.drawCircle(Offset(x, y), 1.35, paint);
        }
        col++;
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant DotGridPainter oldDelegate) =>
      oldDelegate.opacity != opacity || oldDelegate.spacing != spacing;
}

/// Soft concentric rings in the corners: quiet geometric detail.
class RingDecorPainter extends CustomPainter {
  const RingDecorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0x141D4F8F);

    // Top-right rings
    final tr = Offset(size.width + size.width * 0.08, -size.height * 0.02);
    for (final r in [110.0, 170.0, 230.0, 290.0]) {
      canvas.drawCircle(tr, r, paint);
    }
    // Bottom-left rings
    final bl = Offset(-size.width * 0.10, size.height * 1.02);
    for (final r in [120.0, 185.0, 250.0]) {
      canvas.drawCircle(bl, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant RingDecorPainter oldDelegate) => false;
}

/// Fine paper grain: tiny low-opacity specks with a fixed seed.
class GrainPainter extends CustomPainter {
  const GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(11);
    final paint = Paint()..color = const Color(0x0F0E1A2B);
    final count = (size.width * size.height / 900).clamp(120, 900).toInt();
    for (int i = 0; i < count; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        rng.nextDouble() < 0.15 ? 1.1 : 0.7,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant GrainPainter oldDelegate) => false;
}

/// Small editorial section kicker: short rule + uppercase label.
class SectionKicker extends StatelessWidget {
  final String text;
  final Color color;
  const SectionKicker(this.text, {super.key, this.color = AppTheme.accent});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 22, height: 1.5, color: color),
        const SizedBox(width: 10),
        Text(
          text.toUpperCase(),
          style: AppFonts.label(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}
