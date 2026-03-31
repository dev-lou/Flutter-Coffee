import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/drink_model.dart';
import '../models/cart_item_model.dart';
import '../providers/cart_provider.dart';
import '../widgets/drink_scene_3d.dart';
import '../widgets/geometric_pattern.dart';

class DrinkDetailScreen extends ConsumerStatefulWidget {
  final DrinkModel drink;

  const DrinkDetailScreen({super.key, required this.drink});

  @override
  ConsumerState<DrinkDetailScreen> createState() => _DrinkDetailScreenState();
}

class _DrinkDetailScreenState extends ConsumerState<DrinkDetailScreen>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _breatheController;
  late Animation<double> _contentFade;
  late Animation<double> _contentSlide;
  String _selectedSize = 'M';
  int _quantity = 1;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _contentFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeIn),
      ),
    );

    _contentSlide = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _entryController.forward();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _breatheController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drink = widget.drink;
    final colors = drink.flavorColors;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _entryController,
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.bgFrom, colors.bgTo, const Color(0xFF0D0D16)],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Geometric pattern overlay
                Positioned.fill(
                  child: GeometricPatternBackground(
                    color: colors.accent,
                    opacity: 0.025,
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      // Top bar
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            Text(
                              'LOU.',
                              style: AppFonts.heading(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.9),
                                letterSpacing: 4,
                              ),
                            ),
                            const SizedBox(width: 48),
                          ],
                        ),
                      ),

                      // Cup — Full 3D Scene
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.26,
                        child: DrinkScene3D(
                          drink: drink,
                          breathe: _breatheController.value,
                          morphT: _entryController.value,
                          width: MediaQuery.of(context).size.width,
                          height: MediaQuery.of(context).size.height * 0.26,
                        ),
                      ),

                      // Content area - Zero Scroll
                      Expanded(
                        child: Opacity(
                          opacity: _contentFade.value,
                          child: Transform.translate(
                            offset: Offset(0, _contentSlide.value),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Name & Rating Row
                                  Column(
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              drink.name,
                                              style: AppFonts.heading(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: -0.5,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: colors.accent.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.star_rounded,
                                                  color: colors.accent,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  drink.rating.toStringAsFixed(1),
                                                  style: AppFonts.price(
                                                    fontSize: 14,
                                                    color: colors.accent,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          drink.subTitle,
                                          style: AppFonts.body(
                                            fontSize: 13,
                                            color: Colors.white.withValues(alpha: 0.4),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Description - Compact
                                  Text(
                                    drink.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.body(
                                      fontSize: 13,
                                      color: Colors.white.withValues(alpha: 0.45),
                                      height: 1.5,
                                    ),
                                  ),

                                  // Interaction Area: [Size Selector] & [Quantity]
                                  Row(
                                    children: [
                                      // Size Selector (Left)
                                      Expanded(
                                        flex: 2,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Size',
                                              style: AppFonts.body(
                                                fontSize: 12,
                                                color: Colors.white.withValues(alpha: 0.5),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: ['S', 'M', 'L'].map((size) {
                                                final isSelected = size == _selectedSize;
                                                return GestureDetector(
                                                  onTap: () => setState(() => _selectedSize = size),
                                                  child: AnimatedContainer(
                                                    duration: const Duration(milliseconds: 250),
                                                    margin: const EdgeInsets.only(right: 8),
                                                    width: 44,
                                                    height: 44,
                                                    decoration: BoxDecoration(
                                                      gradient: isSelected ? const LinearGradient(
                                                        begin: Alignment.topLeft,
                                                        end: Alignment.bottomRight,
                                                        colors: [Color(0xFFD4A855), Color(0xFFB8760A)],
                                                      ) : null,
                                                      color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
                                                      borderRadius: BorderRadius.circular(12),
                                                      border: Border.all(
                                                        color: isSelected ? colors.accent : Colors.white.withValues(alpha: 0.1),
                                                      ),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        size,
                                                        style: AppFonts.heading(
                                                          fontSize: 16,
                                                          fontWeight: FontWeight.w700,
                                                          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Quantity (Right)
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            'Quantity',
                                            style: AppFonts.body(
                                              fontSize: 12,
                                              color: Colors.white.withValues(alpha: 0.5),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(alpha: 0.05),
                                              borderRadius: BorderRadius.circular(14),
                                              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _QtyButton(
                                                  icon: Icons.remove_rounded,
                                                  size: 36,
                                                  onTap: () {
                                                    if (_quantity > 1) setState(() => _quantity--);
                                                  },
                                                  accent: colors.accent,
                                                ),
                                                SizedBox(
                                                  width: 30,
                                                  child: Center(
                                                    child: Text(
                                                      '$_quantity',
                                                      style: AppFonts.heading(fontSize: 16, fontWeight: FontWeight.w700),
                                                    ),
                                                  ),
                                                ),
                                                _QtyButton(
                                                  icon: Icons.add_rounded,
                                                  size: 36,
                                                  onTap: () => setState(() => _quantity++),
                                                  accent: colors.accent,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  // Buy Button
                                  GestureDetector(
                                    onTap: () {
                                      ref.read(cartProvider.notifier).addItem(
                                        CartItemModel(
                                          drinkId: drink.id,
                                          name: drink.name,
                                          size: _selectedSize,
                                          quantity: _quantity,
                                          price: drink.price[_selectedSize] ?? 0,
                                          flavorColors: drink.flavorColors,
                                        ),
                                      );
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Added to cart  –  ₱${((drink.price[_selectedSize] ?? 0) * _quantity).toStringAsFixed(0)}'),
                                          backgroundColor: colors.accent,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      height: 60,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(18),
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [colors.accent, colors.accent.withValues(alpha: 0.8)],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: colors.accent.withValues(alpha: 0.4),
                                            blurRadius: 15,
                                            offset: const Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Add to Cart  –  ₱${((drink.price[_selectedSize] ?? 0) * _quantity).toStringAsFixed(0)}',
                                          style: AppFonts.label(
                                            fontSize: 16,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
          );
        },
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color accent;
  final double size;

  const _QtyButton({
    required this.icon,
    required this.onTap,
    required this.accent,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: accent.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: accent, size: size * 0.46),
      ),
    );
  }
}
