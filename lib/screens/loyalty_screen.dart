import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/rewards_provider.dart';
import '../repositories/rewards_repository.dart';
import '../core/utils/tier_calculator.dart';
import '../widgets/reward_card.dart';
import '../widgets/bottom_nav.dart';

const _accent = Color(0xFFC8860A);

class LoyaltyScreen extends ConsumerStatefulWidget {
  const LoyaltyScreen({super.key});

  @override
  ConsumerState<LoyaltyScreen> createState() => _LoyaltyScreenState();
}

class _LoyaltyScreenState extends ConsumerState<LoyaltyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userDocProvider);
    final rewardsAsync = ref.watch(rewardsStreamProvider);
    final points = user.value?.brewPoints ?? 0;
    final tier = user.value?.tier ?? 'Bronze';
    final progress = TierCalculator.tierProgress(points);
    final nextTier = TierCalculator.pointsToNextTier(points);

    String nextTierName;
    if (tier == 'Bronze') {
      nextTierName = 'Gold';
    } else if (tier == 'Gold') {
      nextTierName = 'Platinum';
    } else {
      nextTierName = 'Max';
    }

    return Scaffold(
      bottomNavigationBar: const BottomNav(currentIndex: 4),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: _entryController,
                  curve: const Interval(0.0, 0.3),
                ),
                child: const Text(
                  'Rewards',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'serif',
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Shimmer points card
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: _entryController,
                  curve: const Interval(0.1, 0.4),
                ),
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 0.15),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _entryController,
                          curve: const Interval(0.1, 0.4),
                        ),
                      ),
                  child: _ShimmerPointsCard(
                    points: points,
                    tier: tier,
                    progress: progress,
                    nextTier: nextTier,
                    nextTierName: nextTierName,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Redeemable rewards header
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: _entryController,
                  curve: const Interval(0.3, 0.5),
                ),
                child: const Text(
                  'Redeem Rewards',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'serif',
                  ),
                ),
              ),
              const SizedBox(height: 16),

              rewardsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(color: _accent),
                  ),
                ),
                error: (e, _) => Center(
                  child: Text(
                    'Error: $e',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
                data: (rewards) {
                  if (rewards.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Text(
                          'No rewards available yet',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: rewards.length,
                    itemBuilder: (context, index) {
                      final reward = rewards[index];
                      return FadeTransition(
                        opacity: CurvedAnimation(
                          parent: _entryController,
                          curve: Interval(
                            0.35 + index * 0.08,
                            0.65 + index * 0.08,
                          ),
                        ),
                        child: SlideTransition(
                          position:
                              Tween<Offset>(
                                begin: const Offset(0, 0.2),
                                end: Offset.zero,
                              ).animate(
                                CurvedAnimation(
                                  parent: _entryController,
                                  curve: Interval(
                                    0.35 + index * 0.08,
                                    0.65 + index * 0.08,
                                  ),
                                ),
                              ),
                          child: RewardCard(
                            reward: reward,
                            userPoints: points,
                            onRedeem: () => _redeemReward(
                              context,
                              ref,
                              reward.id,
                              reward.title,
                              reward.pointsCost,
                              points,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _redeemReward(
    BuildContext context,
    WidgetRef ref,
    String rewardId,
    String title,
    int cost,
    int currentPoints,
  ) async {
    final uid = ref.read(authStateProvider).value?.id;
    if (uid == null) return;

    try {
      await RewardsRepository().redeemReward(
        uid,
        rewardId,
        cost,
        currentPoints,
      );
      if (context.mounted) {
        _showRedeemDialog(context, title, cost);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showRedeemDialog(BuildContext context, String title, int cost) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (ctx, a1, a2) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim, _, __) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: Tween(begin: 0.85, end: 1.0).animate(curved),
          child: FadeTransition(
            opacity: anim,
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 280,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 32,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A24),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _accent.withValues(alpha: 0.15)),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withValues(alpha: 0.08),
                        blurRadius: 32,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack,
                        builder: (_, val, child) =>
                            Transform.scale(scale: val, child: child),
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _accent.withValues(alpha: 0.2),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check_circle_outline_rounded,
                            color: _accent,
                            size: 36,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Redeemed!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '-$cost points',
                          style: const TextStyle(
                            color: _accent,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Shimmer points card ─────────────────────────────────────────────────

class _ShimmerPointsCard extends StatefulWidget {
  final int points;
  final String tier;
  final double progress;
  final int nextTier;
  final String nextTierName;

  const _ShimmerPointsCard({
    required this.points,
    required this.tier,
    required this.progress,
    required this.nextTier,
    required this.nextTierName,
  });

  @override
  State<_ShimmerPointsCard> createState() => _ShimmerPointsCardState();
}

class _ShimmerPointsCardState extends State<_ShimmerPointsCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  IconData get _tierIcon {
    if (widget.tier == 'Platinum') return Icons.diamond_outlined;
    if (widget.tier == 'Gold') return Icons.workspace_premium_outlined;
    return Icons.star_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _accent.withValues(alpha: 0.12),
                _accent.withValues(alpha: 0.04),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _accent.withValues(alpha: 0.18)),
          ),
          child: Stack(
            children: [
              // Shimmer overlay
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    alignment: Alignment(-1.0 + _shimmer.value * 3.0, 0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            _accent.withValues(alpha: 0.04),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              child!,
            ],
          ),
        );
      },
      child: Column(
        children: [
          // Tier badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_tierIcon, color: _accent, size: 18),
                const SizedBox(width: 6),
                Text(
                  '${widget.tier} Member',
                  style: const TextStyle(
                    color: _accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Points
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: widget.points),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) => Text(
              '$val',
              style: const TextStyle(
                color: _accent,
                fontSize: 52,
                fontWeight: FontWeight.w700,
                fontFamily: 'serif',
              ),
            ),
          ),
          Text(
            'Brew Points',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),

          // Animated progress bar
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: widget.progress),
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) => Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    valueColor: const AlwaysStoppedAnimation<Color>(_accent),
                  ),
                ),
                const SizedBox(height: 10),
                if (widget.tier != 'Platinum')
                  Text(
                    '${widget.nextTier} points to ${widget.nextTierName}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.35),
                      fontSize: 12,
                    ),
                  )
                else
                  Text(
                    'You\'ve reached the highest tier!',
                    style: TextStyle(
                      color: _accent.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
