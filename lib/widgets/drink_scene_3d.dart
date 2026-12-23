import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/drink_model.dart';

// ═══════════════════════════════════════════════════════════
//  DrinkScene3D — True 3D parallax engine
//
//  Layer order (back → front):
//    1. Hero Background — large, deep parallax
//    2. Splash          — background, slow drift
//    3. Cup             — mid, breathing float
//    4. Hero Foreground — large, near parallax
// ═══════════════════════════════════════════════════════════
class DrinkScene3D extends StatefulWidget {
  final DrinkModel drink;

  /// 0→∞ ever-increasing breathe counter from parent
  final double breathe;

  /// 0.0 = entering/leaving, 1.0 = fully on screen
  final double morphT;

  final double width;
  final double height;

  const DrinkScene3D({
    super.key,
    required this.drink,
    required this.breathe,
    this.morphT = 1.0,
    required this.width,
    required this.height,
  });

  @override
  State<DrinkScene3D> createState() => _DrinkScene3DState();
}

class _DrinkScene3DState extends State<DrinkScene3D> {
  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final h = widget.height;
    final breathe = widget.breathe;
    final morph = widget.morphT.clamp(0.0, 1.0);
    final floatY = math.sin(breathe * math.pi * 2) * 6.0;

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // ── Layer 1: Hero Ingredients (Background, Deep Parallax) ──
          _HeroIngredientsLayer(
            drink: widget.drink,
            w: w, h: h,
            breathe: breathe,
            isBackground: true,
            morph: morph,
          ),

          // ── Layer 2: Splash (background, slow parallax) ──
          _SplashLayer(
            drink: widget.drink,
            w: w, h: h,
            breathe: breathe,
            floatY: floatY,
            morph: morph,
          ),

          // ── Layer 3: Cup (mid, breathing float) ──
          _CupLayer(
            drink: widget.drink,
            w: w, h: h,
            floatY: floatY,
            breathe: breathe,
            morph: morph,
          ),

          // ── Layer 4: Hero Ingredients (Foreground, Near Parallax) ──
          _HeroIngredientsLayer(
            drink: widget.drink,
            w: w, h: h,
            breathe: breathe,
            isBackground: false,
            morph: morph,
          ),

          // ── Bottom mist: hides any hard image edge under the scene ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: h * 0.14,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00F8FAFD),
                      Color(0xBFF8FAFD),
                      Color(0xFFF8FAFD),
                    ],
                    stops: [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────
//  Layer 1 — Splash
// ───────────────────────────────────────────────────────────
class _SplashLayer extends StatelessWidget {
  final DrinkModel drink;
  final double w, h, breathe, floatY, morph;

  const _SplashLayer({
    required this.drink,
    required this.w, required this.h,
    required this.breathe,
    required this.floatY,
    required this.morph,
  });

  @override
  Widget build(BuildContext context) {
    final parallax = floatY * 0.35; // splash drifts slower than cup
    final scale = 1.04 + math.sin(breathe * math.pi * 2) * 0.012;

    return Opacity(
      opacity: (morph * morph).clamp(0.0, 1.0),
      child: OverflowBox(
        maxWidth: w * 1.4,
        maxHeight: h * 1.0,
        child: Transform.translate(
          offset: Offset(-w * 0.06, -h * 0.07 + parallax),
          child: Transform.scale(
            scale: scale,
            child: _FadeEdgeImage(
              path: drink.splashPath,
              width: w * 1.18,
              height: h * 0.82,
              // No blur filter here: blurred layers on web can leak a 1px
              // edge line while the layer moves.
              blur: 0,
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────
//  Layer 2 — Cup
// ───────────────────────────────────────────────────────────
class _CupLayer extends StatelessWidget {
  final DrinkModel drink;
  final double w, h, floatY, breathe, morph;

  const _CupLayer({
    required this.drink,
    required this.w, required this.h,
    required this.floatY,
    required this.breathe,
    required this.morph,
  });

  @override
  Widget build(BuildContext context) {
    final slideIn = (1.0 - morph) * h * 0.10;
    final scale = 0.90 + morph * 0.10 + math.sin(breathe * math.pi * 2) * 0.012;

    return Opacity(
      opacity: morph.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, -floatY + slideIn),
        child: Transform.scale(
          scale: scale,
          child: Hero(
            tag: 'drink-cup-${drink.id}',
            child: _FadeEdgeImage(
              path: drink.cupPath,
              width: w * 0.70,
              height: h * 0.70,
              blur: 0, // cup is in razor-sharp focus
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────
//  Layer 5 — Large Hero Ingredients (fixed corner items)
// ───────────────────────────────────────────────────────────
class _HeroIngredientsLayer extends StatelessWidget {
  final DrinkModel drink;
  final double w, h, breathe, morph;
  final bool isBackground;

  const _HeroIngredientsLayer({
    required this.drink,
    required this.w,
    required this.h,
    required this.breathe,
    required this.morph,
    required this.isBackground,
  });

  @override
  Widget build(BuildContext context) {
    if (morph < 0.01) return const SizedBox.shrink();
    final paths = drink.ingredientPaths;
    if (paths.isEmpty) return const SizedBox.shrink();

    // Deterministic random positions based on drink ID
    final seed = drink.id.split('').fold(0, (prev, element) => prev + element.codeUnitAt(0));
    final rand = math.Random(seed + (isBackground ? 0 : 1));

    // Choose 2 hero items
    final widgets = <Widget>[];
    for (int i = 0; i < 2; i++) {
      final path = paths[rand.nextInt(paths.length)];
      final floatY = math.sin(breathe * math.pi * 2 + i) * 12.0;

      // Position logic to prevent overlapping the central cup:
      // Keep left items securely on the left wing, right items on the right wing.
      final isLeft = i == 0;
      final isTop = rand.nextBool();

      // Decrease baseline size so the assets don't look awkwardly inflated
      final size = isBackground ? 70.0 : 110.0;

      // Safe outer boundaries so the center area (w*0.2 to w*0.8) remains mostly clear
      final xLeft = rand.nextDouble() * (w * 0.15) - (size * 0.4); 
      final xRight = w * 0.70 + rand.nextDouble() * (w * 0.20);
      final x = isLeft ? xLeft : xRight;

      // Vertical distribution covering top third or bottom third
      final yTop = rand.nextDouble() * (h * 0.25) - (size * 0.2);
      final yBottom = h * 0.55 + rand.nextDouble() * (h * 0.3);
      final y = isTop ? yTop : yBottom;

      // Remove the aggressive blur so the new HD PNGs look sharp and premium
      final blur = isBackground ? 1.5 : 0.0; 
      
      // Keep opacity high so colors pop
      final opacity = isBackground ? 0.6 : 0.95;
      final parallaxX = (isBackground ? -1.0 : 1.0) * 15.0;

      final entryOp = (morph * 2.0 - 0.5).clamp(0.0, 1.0);

      widgets.add(
        Positioned(
          left: x + parallaxX * (1.0 - morph),
          top: y + floatY,
          child: Opacity(
            opacity: opacity * entryOp,
            child: Transform.rotate(
              angle: rand.nextDouble() * math.pi * 2 + (breathe * 0.10),
              child: _IngredientItem(
                path: path,
                size: size,
                blur: blur,
                shadowAlpha: isBackground ? 0.0 : 0.3,
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: widgets,
    );
  }
}

// ───────────────────────────────────────────────────────────
//  Single ingredient item with blur + drop-shadow
// ───────────────────────────────────────────────────────────
class _IngredientItem extends StatelessWidget {
  final String path;
  final double size, blur, shadowAlpha;

  const _IngredientItem({
    required this.path,
    required this.size,
    required this.blur,
    required this.shadowAlpha,
  });

  @override
  Widget build(BuildContext context) {
    Widget base = Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (ctx, err, st) => const SizedBox.shrink(),
    );

    // Depth-of-field blur for background items
    if (blur > 0) {
      base = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: base,
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Drop shadow for foreground items (gives 3D weight)
        if (shadowAlpha > 0)
          Positioned(
            top: 7,
            left: 5,
            child: Opacity(
              opacity: shadowAlpha,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.8),
                    BlendMode.srcATop,
                  ),
                  child: Image.asset(
                    path,
                    width: size,
                    height: size,
                    fit: BoxFit.contain,
                    errorBuilder: (ctx, err, st) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        base,
      ],
    );
  }
}

// ───────────────────────────────────────────────────────────
//  Edge-feathered image widget (ShaderMask + optional blur)
// ───────────────────────────────────────────────────────────
class _FadeEdgeImage extends StatelessWidget {
  final String path;
  final double width, height, blur;

  const _FadeEdgeImage({
    required this.path,
    required this.width,
    required this.height,
    required this.blur,
  });

  @override
  Widget build(BuildContext context) {
    // Two masks: a radial feather for the sides and a vertical feather that
    // fully clears the top and bottom edges. Without the bottom fade the
    // PNG's cut-off reflection edge shows as a thin horizontal line while
    // the layer moves in parallax.
    Widget img = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (Rect bounds) => const RadialGradient(
        colors: [Colors.white, Colors.white, Colors.transparent],
        stops: [0.0, 0.62, 1.0],
      ).createShader(bounds),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (Rect bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x00FFFFFF),
            Color(0xFFFFFFFF),
            Color(0xFFFFFFFF),
            Color(0x00FFFFFF),
          ],
          stops: [0.0, 0.10, 0.84, 1.0],
        ).createShader(bounds),
        child: Image.asset(
          path,
          width: width,
          height: height,
          fit: BoxFit.contain,
          errorBuilder: (ctx, err, st) => const SizedBox.shrink(),
        ),
      ),
    );

    if (blur > 0) {
      img = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: img,
      );
    }
    return img;
  }
}
