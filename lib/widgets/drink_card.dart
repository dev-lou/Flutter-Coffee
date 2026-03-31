import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/drink_model.dart';
class DrinkCard extends StatefulWidget {
  final DrinkModel drink;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;

  const DrinkCard({
    super.key,
    required this.drink,
    this.isFavorite = false,
    this.onTap,
    this.onFavorite,
  });

  @override
  State<DrinkCard> createState() => _DrinkCardState();
}

class _DrinkCardState extends State<DrinkCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _breatheController;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breatheController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drink = widget.drink;
    final colors = drink.flavorColors;

    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: Transform.scale(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.accent.withValues(alpha: 0.16),
                colors.accent.withValues(alpha: 0.06),
                colors.accent.withValues(alpha: 0.02),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: colors.accent.withValues(alpha: 0.20),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.accent.withValues(alpha: 0.10),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Subtle radial glow in background
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.4),
                      radius: 1.2,
                      colors: [
                        colors.accent.withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cup with glow
                    Expanded(
                      child: Center(
                        child: AnimatedBuilder(
                          animation: _breatheController,
                          builder: (context, _) {
                            final breathe = _breatheController.value;
                            final scale = 1.0 + breathe * 0.02;
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                // Glow behind cup
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        colors.accent.withValues(alpha: 0.15),
                                        colors.accent.withValues(alpha: 0.05),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                                // True HD Drink Asset
                                Transform.scale(
                                  scale: scale,
                                  child: Hero(
                                    tag: 'drink_cup_${drink.id}',
                                    child: Image.asset(
                                      drink.imagePath,
                                      height: 110,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Name - serif font
                    Text(
                      drink.name,
                      style: AppFonts.heading(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      drink.subTitle,
                      style: AppFonts.body(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Price + rating row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₱${drink.price['S']?.toStringAsFixed(0) ?? '0'}',
                          style: AppFonts.price(
                            fontSize: 16,
                            color: colors.accent,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.star_rounded,
                                color: colors.accent,
                                size: 12,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                drink.rating.toStringAsFixed(1),
                                style: AppFonts.label(
                                  fontSize: 11,
                                  color: colors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Detail Tags
                    SizedBox(
                      height: 22,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: drink.tags.map((tag) {
                          return Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: colors.accent.withValues(alpha: 0.25),
                              ),
                              color: colors.accent.withValues(alpha: 0.05),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              tag,
                              style: AppFonts.label(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: colors.accent,
                                letterSpacing: 0.2,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              // Favorite button
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: widget.onFavorite,
                  child: AnimatedScale(
                    scale: widget.isFavorite ? 1.15 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Icon(
                        widget.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: widget.isFavorite
                            ? const Color(0xFFFF6B6B)
                            : Colors.white.withValues(alpha: 0.25),
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
