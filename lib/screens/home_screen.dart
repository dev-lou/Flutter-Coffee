import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/color_lerp.dart';
import '../models/drink_model.dart';
import '../providers/drinks_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/morph_animation.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/floating_arrows.dart';
import '../widgets/geometric_pattern.dart';
import '../widgets/drink_scene_3d.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  MorphAnimationController? _morphController;
  Timer? _breatheTimer;
  double _breatheValue = 0.0;
  late PageController _pageController;
  int _currentDisplayIndex = 0;
  bool _arrowsVisible = true;
  Timer? _arrowHideTimer;

  @override
  void initState() {
    super.initState();
    _morphController = MorphAnimationController(
      vsync: this,
      initialColor: FlavorColor.caramel,
    );
    _morphController!.addListener(() => setState(() {}));

    _pageController = PageController(viewportFraction: 0.82);

    _breatheTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      _breatheValue += 0.025;
      _morphController?.updateBreathe(_breatheValue);
    });

    _arrowHideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _arrowsVisible = false);
    });
  }

  @override
  void dispose() {
    _breatheTimer?.cancel();
    _arrowHideTimer?.cancel();
    _morphController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int newIndex, List<DrinkModel> drinks) {
    if (newIndex == _currentDisplayIndex) return;
    final direction = newIndex > _currentDisplayIndex ? 1 : -1;
    _morphController?.morphTo(drinks[newIndex].flavorColors, direction);
    ref.read(activeDrinkIndexProvider.notifier).state = newIndex;
    setState(() {
      _currentDisplayIndex = newIndex;
      _arrowsVisible = true;
    });
    _arrowHideTimer?.cancel();
    _arrowHideTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _arrowsVisible = false);
    });
  }

  void _goToPage(int index, int total) {
    if (index >= 0 && index < total) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final drinks = ref.watch(featuredDrinksProvider);
    final user = ref.watch(userDocProvider);

    if (drinks.isEmpty) {
      return Scaffold(
        body: Center(
          child: Icon(
            Icons.local_cafe,
            size: 64,
            color: Colors.white.withValues(alpha: 0.15),
          ),
        ),
      );
    }

    final ci = _currentDisplayIndex.clamp(0, drinks.length - 1);
    final drink = drinks[ci];
    final colors = _morphController?.currentColor ?? drink.flavorColors;

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const BottomNav(currentIndex: 0),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.3),
            radius: 1.6,
            colors: [colors.bgFrom, colors.bgTo],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Geometric diamond pattern background
              Positioned.fill(
                child: GeometricPatternBackground(
                  color: colors.accent,
                  opacity: 0.035,
                ),
              ),
              Positioned.fill(
                child: Stack(
                  children: [
                    // Cup area — expanded full screen, rendered first so text can be on top or text behind?
                  // User wants cup overlapping text. So we render Bottom section FIRST.
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Dot indicators
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(drinks.length, (index) {
                            final isActive = index == ci;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: isActive ? 28 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? colors.accent
                                    : colors.accent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 12),
                        // Drink info
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.15),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: _DrinkInfo(
                            key: ValueKey(drink.id),
                            drink: drink,
                            colors: colors,
                            onTapDetails: () =>
                                context.push('/drink-detail', extra: drink),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),

                  // Cup PageView rendered OVER the text
                  Positioned.fill(
                    bottom: MediaQuery.of(context).size.height * 0.28,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: drinks.length,
                      onPageChanged: (i) => _onPageChanged(i, drinks),
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        final d = drinks[index];
                        final isActive = index == ci;
                        final breathe = _morphController?.breathe ?? 0;

                        return GestureDetector(
                          onTap: () =>
                              context.push('/drink-detail', extra: d),
                          child: Center(
                            child: DrinkScene3D(
                              key: ValueKey(d.id),
                              drink: d,
                              breathe: breathe,
                              morphT: isActive
                                  ? (_morphController?.morphT ?? 1.0)
                                  : 0.0,
                              width: MediaQuery.of(context).size.width,
                              height: MediaQuery.of(context).size.height * 0.62,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Header
                  Positioned(
                    top: 8,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // True Center Focal Brand
                          Text(
                            'LOU.',
                            style: AppFonts.heading(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.5,
                            ),
                          ),
                          // Sides content
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back,',
                                    style: AppFonts.label(
                                      fontSize: 10,
                                      color: Colors.white.withValues(alpha: 0.4),
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.value?.name.split(' ').first ?? 'Lou',
                                    style: AppFonts.body(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  _PointsBadge(
                                    points: user.value?.brewPoints ?? 0,
                                    accentColor: colors.accent,
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => ref
                                        .read(authRepositoryProvider)
                                        .signOut(),
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.05),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.06),
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.logout_rounded,
                                        color: Colors.white.withValues(alpha: 0.5),
                                        size: 16,
                                      ),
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
                ],
              ),
              ),

              // Floating arrows
              Positioned(
                left: 6,
                right: 6,
                top: MediaQuery.of(context).size.height * 0.25,
                child: FloatingArrows(
                  color: colors.accent,
                  visible: _arrowsVisible,
                  showLeft: ci > 0,
                  showRight: ci < drinks.length - 1,
                  onLeftTap: ci > 0
                      ? () => _goToPage(ci - 1, drinks.length)
                      : null,
                  onRightTap: ci < drinks.length - 1
                      ? () => _goToPage(ci + 1, drinks.length)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrinkInfo extends StatelessWidget {
  final DrinkModel drink;
  final FlavorColor colors;
  final VoidCallback onTapDetails;

  const _DrinkInfo({
    super.key,
    required this.drink,
    required this.colors,
    required this.onTapDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          // Drink name - serif font for luxury
          Text(
            drink.name,
            style: AppFonts.heading(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            drink.subTitle,
            style: AppFonts.body(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.45),
              letterSpacing: 0.5,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 6),

          // Rating & Price row
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: colors.accent, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${drink.rating} (${drink.totalOrders} orders)',
                    style: AppFonts.body(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              Text(
                'from ₱${drink.price['S']?.toStringAsFixed(0) ?? '0'}',
                style: AppFonts.price(
                  fontSize: 16,
                  color: colors.accent.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tags
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: drink.tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  tag,
                  style: AppFonts.label(
                    fontSize: 11,
                    color: colors.accent.withValues(alpha: 0.9),
                    letterSpacing: 0.5,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Modern Pill Order button
          GestureDetector(
            onTap: onTapDetails,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFD4A855),
                    colors.accent,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.accent.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: colors.accent.withValues(alpha: 0.1),
                    blurRadius: 40,
                    spreadRadius: 2,
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFFD4A855).withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Order Now',
                    style: AppFonts.label(
                      fontSize: 13,
                      color: Colors.white,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PointsBadge extends StatelessWidget {
  final int points;
  final Color accentColor;

  const _PointsBadge({required this.points, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(Icons.star_rounded, color: accentColor, size: 14),
          const SizedBox(width: 5),
          Text(
            '$points',
            style: AppFonts.price(fontSize: 13, color: accentColor),
          ),
        ],
      ),
    );
  }
}
