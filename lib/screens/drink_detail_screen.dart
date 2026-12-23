import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/drink_model.dart';
import '../models/cart_item_model.dart';
import '../providers/cart_provider.dart';
import '../widgets/drink_scene_3d.dart';
import '../widgets/geometric_pattern.dart';
import '../widgets/app_button.dart';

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
  bool _favorite = false;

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

  void _addToCart(BuildContext context) {
    final drink = widget.drink;
    ref
        .read(cartProvider.notifier)
        .addItem(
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
        content: Text(
          'Added to cart  ·  ₱${((drink.price[_selectedSize] ?? 0) * _quantity).toStringAsFixed(0)}',
        ),
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppTheme.card,
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0E1A2B).withValues(alpha: 0.06),
              blurRadius: 16,
              spreadRadius: -6,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor ?? AppTheme.foreground, size: 19),
      ),
    );
  }

  /// Sticky bottom action bar: total on the left, primary action on the right.
  Widget _buildBottomBar(BuildContext context) {
    final drink = widget.drink;
    final total = (drink.price[_selectedSize] ?? 0) * _quantity;
    return AnimatedBuilder(
      animation: _entryController,
      builder: (context, _) {
        return Opacity(
          opacity: _contentFade.value,
          child: Container(
            decoration: const BoxDecoration(
              color: AppTheme.card,
              border: Border(top: BorderSide(color: AppTheme.border)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x140E1A2B),
                  blurRadius: 26,
                  spreadRadius: -10,
                  offset: Offset(0, -10),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOTAL · SIZE $_selectedSize',
                            style: AppFonts.label(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.mutedFg,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '₱${total.toStringAsFixed(0)}',
                            style: AppFonts.price(fontSize: 24),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        expand: true,
                        label: 'Add to Cart',
                        onTap: () => _addToCart(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final drink = widget.drink;
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    // Product scene gets the largest share of the screen (~45%).
    final sceneH = (screenH * 0.45).clamp(250.0, 430.0);
    final horizontal = screenW >= 600 ? 36.0 : 24.0;

    return Scaffold(
      bottomNavigationBar: _buildBottomBar(context),
      body: AnimatedBuilder(
        animation: _entryController,
        builder: (context, _) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x8CEAF2FA),
                  Color(0x1FF4F8FD),
                  Color(0x00F4F8FD),
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: GeometricPatternBackground(
                      color: AppTheme.accent,
                      opacity: 0.025,
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      // Top bar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _circleButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: () => Navigator.pop(context),
                            ),
                            Text(
                              'LOU.',
                              style: AppFonts.heading(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.foreground.withValues(alpha: 0.9),
                                letterSpacing: 4,
                              ),
                            ),
                            _circleButton(
                              icon: _favorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              iconColor:
                                  _favorite ? AppTheme.accent : AppTheme.foreground,
                              onTap: () =>
                                  setState(() => _favorite = !_favorite),
                            ),
                          ],
                        ),
                      ),

                      // Product scene — hero of the page
                      SizedBox(
                        width: double.infinity,
                        height: sceneH,
                        child: ClipRect(
                          child: Center(
                            child: SizedBox(
                              width: screenW * 1.4,
                              height: sceneH,
                              child: Center(
                                child: DrinkScene3D(
                                  drink: drink,
                                  breathe: _breatheController.value,
                                  morphT: _entryController.value,
                                  width: screenW,
                                  height: sceneH,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Details
                      Expanded(
                        child: Opacity(
                          opacity: _contentFade.value,
                          child: Transform.translate(
                            offset: Offset(0, _contentSlide.value),
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                horizontal,
                                4,
                                horizontal,
                                20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Name & rating
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          drink.name,
                                          style: AppFonts.heading(
                                            fontSize: 26,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.5,
                                            height: 1.15,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.card,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: AppTheme.border,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              color: AppTheme.accent,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              drink.rating.toStringAsFixed(1),
                                              style:
                                                  AppFonts.price(fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    drink.subTitle,
                                    style: AppFonts.body(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.mutedFg,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    drink.description,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.editorial(
                                      fontSize: 15,
                                      color: AppTheme.mutedFg,
                                      height: 1.45,
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  // Size + quantity
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'SIZE',
                                              style: AppFonts.label(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.mutedFg,
                                                letterSpacing: 1.1,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: ['S', 'M', 'L']
                                                  .map((size) {
                                                final isSelected =
                                                    size == _selectedSize;
                                                return Expanded(
                                                  child: GestureDetector(
                                                    onTap: () => setState(
                                                      () =>
                                                          _selectedSize = size,
                                                    ),
                                                    behavior:
                                                        HitTestBehavior.opaque,
                                                    child: AnimatedContainer(
                                                      duration: const Duration(
                                                        milliseconds: 220,
                                                      ),
                                                      height: 46,
                                                      margin: EdgeInsets.only(
                                                        right: size == 'L'
                                                            ? 0
                                                            : 8,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: isSelected
                                                            ? AppTheme
                                                                .foreground
                                                            : AppTheme.card,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                          14,
                                                        ),
                                                        border: Border.all(
                                                          color: isSelected
                                                              ? AppTheme
                                                                  .foreground
                                                              : AppTheme.border,
                                                        ),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          size,
                                                          style: AppFonts.heading(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: isSelected
                                                                ? Colors.white
                                                                : AppTheme
                                                                    .foreground,
                                                          ),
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
                                      const SizedBox(width: 16),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'QUANTITY',
                                            style: AppFonts.label(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.mutedFg,
                                              letterSpacing: 1.1,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            height: 46,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.card,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: AppTheme.border,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _QtyButton(
                                                  icon: Icons.remove_rounded,
                                                  size: 36,
                                                  onTap: () {
                                                    if (_quantity > 1) {
                                                      setState(
                                                        () => _quantity--,
                                                      );
                                                    }
                                                  },
                                                ),
                                                SizedBox(
                                                  width: 30,
                                                  child: Center(
                                                    child: Text(
                                                      '$_quantity',
                                                      style: AppFonts.heading(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                _QtyButton(
                                                  icon: Icons.add_rounded,
                                                  size: 36,
                                                  onTap: () => setState(
                                                    () => _quantity++,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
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
            ),
          );
        },
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;

  const _QtyButton({
    required this.icon,
    required this.onTap,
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
          color: AppTheme.muted,
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: AppTheme.border),
        ),
        child: Icon(icon, color: AppTheme.foreground, size: size * 0.46),
      ),
    );
  }
}
