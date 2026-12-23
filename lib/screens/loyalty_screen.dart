import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/rewards_provider.dart';
import '../repositories/rewards_repository.dart';
import '../core/utils/tier_calculator.dart';
import '../core/theme/app_theme.dart';
import '../models/reward_model.dart';
import '../widgets/reward_card.dart';
import '../widgets/bottom_nav.dart';

const _accent = AppTheme.accentDefault;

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
    final userRewardsAsync = ref.watch(userRewardsProvider);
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
                child: Text(
                  'REWARDS',
                  style: AppFonts.heading(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.02,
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

              // Owned / redeemed rewards
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: _entryController,
                  curve: const Interval(0.2, 0.45),
                ),
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.15),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _entryController,
                      curve: const Interval(0.2, 0.45),
                    ),
                  ),
                  child: _OwnedRewardsSection(
                    userRewardsAsync: userRewardsAsync,
                    rewards: rewardsAsync.value ?? const [],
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
                child: Text(
                  'REDEEM REWARDS',
                  style: AppFonts.heading(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.02,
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
                    style: const TextStyle(color: AppTheme.danger),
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
                            color: AppTheme.foreground.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 230,
                          mainAxisExtent: 232,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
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
            backgroundColor: AppTheme.danger,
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
                    color: AppTheme.card,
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
                          color: AppTheme.foreground,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        style: TextStyle(
                          color: AppTheme.foreground.withValues(alpha: 0.5),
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
              style: AppFonts.heading(
                fontSize: 56,
                fontWeight: FontWeight.w800,
                color: _accent,
                letterSpacing: -0.04 * 56,
              ),
            ),
          ),
          Text(
            'BREW POINTS',
            style: AppFonts.label(
              fontSize: 11,
              color: AppTheme.mutedFg,
              letterSpacing: 2.0,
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
                    backgroundColor: AppTheme.foreground.withValues(alpha: 0.06),
                    valueColor: const AlwaysStoppedAnimation<Color>(_accent),
                  ),
                ),
                const SizedBox(height: 10),
                if (widget.tier != 'Platinum')
                  Text(
                    '${widget.nextTier} points to ${widget.nextTierName}',
                    style: TextStyle(
                      color: AppTheme.foreground.withValues(alpha: 0.35),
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


// ─── Owned (redeemed) rewards ─────────────────────────────────────────────


class _OwnedRewardsSection extends StatelessWidget {
  final AsyncValue<List<UserRewardModel>> userRewardsAsync;
  final List<RewardModel> rewards;

  const _OwnedRewardsSection({
    required this.userRewardsAsync,
    required this.rewards,
  });

  IconData _iconForType(String type) {
    switch (type) {
      case 'free_drink':
        return Icons.local_cafe_outlined;
      case 'free_pastry':
        return Icons.cookie_outlined;
      case 'voucher':
        return Icons.confirmation_number_outlined;
      case 'birthday':
        return Icons.cake_outlined;
      default:
        return Icons.card_giftcard_outlined;
    }
  }

  String _formatDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final rewardById = {for (final r in rewards) r.id: r};
    const accent = AppTheme.accentDefault;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MY REWARDS',
          style: AppFonts.heading(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.02),
        ),
        const SizedBox(height: 12),
        userRewardsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: accent))),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Could not load your rewards', style: TextStyle(color: AppTheme.foreground.withValues(alpha: 0.4), fontSize: 13)),
          ),
          data: (owned) {
            if (owned.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.border)),
                child: Row(
                  children: [
                    Container(width: 40, height: 40, decoration: BoxDecoration(color: AppTheme.muted, shape: BoxShape.circle), child: const Icon(Icons.card_giftcard_outlined, color: AppTheme.mutedFg, size: 20)),
                    const SizedBox(width: 12),
                    Expanded(child: Text('No redeemed rewards yet. Redeem one below.', style: TextStyle(color: AppTheme.foreground.withValues(alpha: 0.45), fontSize: 13))),
                  ],
                ),
              );
            }
            return Column(
              children: owned.map((ur) {
                final reward = rewardById[ur.rewardId];
                final title = reward?.title ?? 'Reward';
                final description = reward?.description ?? '';
                final type = reward?.type ?? 'default';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _OwnedRewardCard(
                    icon: _iconForType(type),
                    title: title,
                    description: description,
                    redeemedAt: _formatDate(ur.redeemedAt),
                    isUsed: ur.isUsed,
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _OwnedRewardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String redeemedAt;
  final bool isUsed;

  const _OwnedRewardCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.redeemedAt,
    required this.isUsed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0E1A2B).withValues(alpha: 0.04), blurRadius: 16, spreadRadius: -10, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isUsed ? AppTheme.muted : AppTheme.accentSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isUsed ? AppTheme.border : AppTheme.accent.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, color: isUsed ? AppTheme.mutedFg : AppTheme.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppFonts.heading(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.foreground)),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(description, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppFonts.body(fontSize: 12, color: AppTheme.mutedFg)),
                ],
                const SizedBox(height: 4),
                Text('Redeemed $redeemedAt', style: AppFonts.label(fontSize: 10, color: AppTheme.mutedFg, letterSpacing: 0.6)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isUsed ? AppTheme.muted : AppTheme.accentSoft,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: isUsed ? AppTheme.border : AppTheme.accent.withValues(alpha: 0.4)),
            ),
            child: Text(
              isUsed ? 'USED' : 'UNUSED',
              style: AppFonts.label(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: isUsed ? AppTheme.mutedFg : AppTheme.accent),
            ),
          ),
        ],
      ),
    );
  }
}
