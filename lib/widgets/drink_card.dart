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
      onTapDown: (_) => setState(() => _scale = 0.97),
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
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.border),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0E1A2B).withValues(alpha: 0.07),
                blurRadius: 28,
                spreadRadius: -14,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product shot on a soft flavor wash
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppTheme.flavorWash(colors.accent, strength: 0.16),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                        child: AnimatedBuilder(
                          animation: _breatheController,
                          builder: (context, _) {
                            final breathe = _breatheController.value;
                            final scale = 1.0 + breathe * 0.02;
                            return Transform.scale(
                              scale: scale,
                              child: Hero(
                                tag: 'drink_cup_${drink.id}',
                                child: Image.asset(
                                  drink.imagePath,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    // Favorite button
                    Positioned(
                      top: 10,
                      right: 10,
                      child: GestureDetector(
                        onTap: widget.onFavorite,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppTheme.card.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Icon(
                            widget.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: widget.isFavorite
                                ? AppTheme.accent
                                : AppTheme.mutedFg,
                            size: 17,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Info block
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      drink.name,
                      style: AppFonts.heading(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.01,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      drink.subTitle,
                      style: AppFonts.body(
                        fontSize: 12,
                        color: AppTheme.mutedFg,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₱${drink.price['S']?.toStringAsFixed(0) ?? '0'}',
                          style: AppFonts.price(fontSize: 17),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppTheme.accent,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              drink.rating.toStringAsFixed(1),
                              style: AppFonts.label(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.mutedFg,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 24,
                      width: double.infinity,
                      child: LayoutBuilder(
                        builder: (context, tagConstraints) {
                          // On narrow phone cards show two tags so none gets cut.
                          final maxTags = tagConstraints.maxWidth < 150 ? 2 : 3;
                          return ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const NeverScrollableScrollPhysics(),
                        children: drink.tags.take(maxTags).map((tag) {
                          return Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            decoration: BoxDecoration(
                              color: AppTheme.tagBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: AppTheme.border.withValues(alpha: 0.8),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              tag,
                              style: AppFonts.label(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.tagText,
                                letterSpacing: 0.1,
                              ),
                            ),
                          );
                        }).toList(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
