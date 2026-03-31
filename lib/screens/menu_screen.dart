import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../providers/drinks_provider.dart';
import '../providers/auth_provider.dart';
import '../repositories/user_repository.dart';
import '../models/drink_model.dart';
import '../widgets/drink_card.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/cup_painter.dart';
import '../widgets/geometric_pattern.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _staggerController;
  late AnimationController _bannerBreathController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _bannerBreathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    _bannerBreathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drinks = ref.watch(drinksProvider);
    final featured = ref.watch(featuredDrinksProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final user = ref.watch(userDocProvider);
    final favorites = user.value?.favoriteIds ?? [];

    final filtered = selectedCategory == 'all'
        ? drinks
        : drinks.where((d) => d.category == selectedCategory).toList();

    // Pick a hero drink (first featured)
    final heroDrink = featured.isNotEmpty ? featured.last : drinks.first;

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const BottomNav(currentIndex: 1),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.6,
            colors: [Color(0xFF12101A), Color(0xFF0A0A14)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Geometric pattern overlay
              Positioned.fill(
                child: GeometricPatternBackground(
                  color: AppTheme.accentDefault,
                  opacity: 0.025,
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),

                  // Header — "Lou. Coffee" branding + close button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 38),
                        Text(
                          'LOU.',
                          style: AppFonts.heading(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.gold,
                            letterSpacing: 2.5,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.go('/'),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              color: Colors.white.withValues(alpha: 0.4),
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Content list
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // Hero banner
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _HeroBanner(
                            drink: heroDrink,
                            breatheController: _bannerBreathController,
                            onTap: () => context.push(
                              '/drink-detail',
                              extra: heroDrink,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Category pills removed per user request

                        // Grid
                        if (filtered.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 60),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.coffee_outlined,
                                    size: 48,
                                    color: Colors.white.withValues(alpha: 0.1),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Nothing here yet',
                                    style: AppFonts.body(
                                      fontSize: 13,
                                      color:
                                          Colors.white.withValues(alpha: 0.3),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 14,
                                    childAspectRatio: 0.62,
                                  ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final drink = filtered[index];
                                final delay =
                                    (index / filtered.length) * 0.5;
                                final animation = CurvedAnimation(
                                  parent: _staggerController,
                                  curve: Interval(
                                    delay,
                                    1.0,
                                    curve: Curves.easeOutCubic,
                                  ),
                                );

                                return AnimatedBuilder(
                                  animation: animation,
                                  builder: (context, child) {
                                    return Opacity(
                                      opacity: animation.value,
                                      child: Transform.translate(
                                        offset: Offset(
                                          0,
                                          (1 - animation.value) * 30,
                                        ),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: DrinkCard(
                                    drink: drink,
                                    isFavorite:
                                        favorites.contains(drink.id),
                                    onFavorite: () {
                                      final uid = ref
                                          .read(authStateProvider)
                                          .value
                                          ?.id;
                                      if (uid != null) {
                                        UserRepository().toggleFavorite(
                                          uid,
                                          drink.id,
                                        );
                                      }
                                    },
                                    onTap: () => context.push(
                                      '/drink-detail',
                                      extra: drink,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== HERO FEATURED DRINK BANNER =====
class _HeroBanner extends StatelessWidget {
  final DrinkModel drink;
  final AnimationController breatheController;
  final VoidCallback onTap;

  const _HeroBanner({
    required this.drink,
    required this.breatheController,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = drink.flavorColors;
    final screenWidth = MediaQuery.of(context).size.width - 32;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: screenWidth,
        height: 210,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.bgFrom,
              colors.bgTo,
              colors.accent.withValues(alpha: 0.08),
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
          border: Border.all(
            color: colors.accent.withValues(alpha: 0.15),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.accent.withValues(alpha: 0.12),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Subtle geometric overlay
            Positioned.fill(
              child: GeometricPatternBackground(
                color: colors.accent,
                opacity: 0.03,
              ),
            ),

            // Radial glow
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      colors.accent.withValues(alpha: 0.2),
                      colors.accent.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),
            ),

            // Content row
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Left text
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          drink.name
                              .split(' ')
                              .take(2)
                              .join('\n'),
                          style: AppFonts.heading(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          drink.subTitle,
                          style: AppFonts.body(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.5),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '₱${drink.price['S']?.toStringAsFixed(0) ?? '0'}',
                          style: AppFonts.price(
                            fontSize: 22,
                            color: colors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right — 3D Parallax Cup
                  Expanded(
                    flex: 4,
                    child: AnimatedBuilder(
                      animation: breatheController,
                      builder: (context, _) {
                        final breathe = breatheController.value;
                        return Transform.scale(
                          scale: 1.0 + breathe * 0.015,
                          child: ShaderMask(
                            shaderCallback: (Rect bounds) {
                              return const RadialGradient(
                                colors: [
                                  Colors.black,
                                  Colors.black,
                                  Colors.transparent,
                                ],
                                stops: [0.0, 0.40, 1.0],
                              ).createShader(bounds);
                            },
                            blendMode: BlendMode.dstIn,
                            child: Image.asset(
                              drink.imagePath,
                              width: 150,
                              height: 180,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stack) {
                                return CustomPaint(
                                  painter: CupPainter(
                                    colors: colors,
                                    breathe: breathe,
                                    vesselType: drink.vesselType,
                                    showSteam: false,
                                  ),
                                  size: const Size(130, 160),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Star rating badge
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: colors.accent,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      drink.rating.toStringAsFixed(1),
                      style: AppFonts.price(
                        fontSize: 13,
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
