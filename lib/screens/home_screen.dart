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
import '../widgets/app_button.dart';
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
            color: AppTheme.foreground.withValues(alpha: 0.15),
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
      body: Container(
        color: Colors.transparent,
        child: SafeArea(
          child: Stack(
            children: [
              // Home-specific geometric diamond pattern; the shared
              // EditorialBackdrop already supplies grain, dots and the LOU word.
              Positioned.fill(
                child: GeometricPatternBackground(
                  color: AppTheme.accent,
                  opacity: 0.03,
                ),
              ),
              Positioned.fill(
                child: Stack(
                  children: [
                    // Cup PageView rendered FIRST (behind) so text stays on top.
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
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width * 1.4,
                                height: MediaQuery.of(context).size.height * 0.62,
                                child: ClipRect(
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
                                ),
                              ),
                            ),
                          );
                      },
                    ),
                  ),

                    // Bottom text layered in FRONT so the cup image cannot hide it.
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                                children: [
          // Dot indicators (non-interactive so swipes pass through)
          IgnorePointer(
            ignoring: true,
            child: Row(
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
                                      ? AppTheme.accent
                                      : AppTheme.border,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              );
                            }),
                          ),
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
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.28,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome back,',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppFonts.body(
                                        fontSize: 11,
                                        color: AppTheme.mutedFg,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user.value?.name.split(' ').first ?? 'Lou',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppFonts.body(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.foreground,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  _PointsBadge(
                                    points: user.value?.brewPoints ?? 0,
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () async {
                                      await ref
                                          .read(authRepositoryProvider)
                                          .signOut();
                                      if (context.mounted) context.go('/auth');
                                    },
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: AppTheme.card,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: AppTheme.border),
                                      ),
                                      child: const Icon(
                                        Icons.logout_rounded,
                                        color: AppTheme.mutedFg,
                                        size: 17,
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
                  color: AppTheme.accent,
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
          // Text content ignores pointers so swipes pass through to the cup.
          IgnorePointer(
            ignoring: true,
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
              fontSize: 15,
              color: AppTheme.mutedFg,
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
                  const Icon(Icons.star_rounded, color: AppTheme.accent, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${drink.rating} (${drink.totalOrders} orders)',
                    style: AppFonts.body(
                      fontSize: 13,
                      color: AppTheme.mutedFg,
                    ),
                  ),
                ],
              ),
              Text(
                'from ₱${drink.price['S']?.toStringAsFixed(0) ?? '0'}',
                style: AppFonts.price(fontSize: 17),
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
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.tagBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppTheme.border.withValues(alpha: 0.8),
                  ),
                ),
                child: Text(
                  tag,
                  style: AppFonts.label(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.tagText,
                    letterSpacing: 0.1,
                  ),
                ),
              );
            }).toList(),
          ),
          ],
        ),
        ),
          const SizedBox(height: 16),

          // Primary pill button
          AppButton(label: 'Order Now', onTap: onTapDetails),
        ],
      ),
    );
  }
}

class _PointsBadge extends StatelessWidget {
  final int points;

  const _PointsBadge({required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: AppTheme.accent, size: 15),
          const SizedBox(width: 5),
          Text(
            '$points',
            style: AppFonts.price(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
