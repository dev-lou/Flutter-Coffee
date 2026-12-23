import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/reward_model.dart';

class RewardCard extends StatelessWidget {
  final RewardModel reward;
  final int userPoints;
  final VoidCallback? onRedeem;

  const RewardCard({
    super.key,
    required this.reward,
    required this.userPoints,
    this.onRedeem,
  });

  @override
  Widget build(BuildContext context) {
    final canRedeem = userPoints >= reward.pointsCost;

    IconData typeIcon;
    switch (reward.type) {
      case 'free_drink':
        typeIcon = Icons.local_cafe_outlined;
        break;
      case 'free_pastry':
        typeIcon = Icons.cookie_outlined;
        break;
      case 'voucher':
        typeIcon = Icons.confirmation_number_outlined;
        break;
      case 'birthday':
        typeIcon = Icons.cake_outlined;
        break;
      default:
        typeIcon = Icons.card_giftcard_outlined;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: canRedeem ? AppTheme.cardHover : AppTheme.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: canRedeem ? AppTheme.accent.withValues(alpha: 0.4) : AppTheme.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: canRedeem ? AppTheme.accentSoft : AppTheme.muted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: canRedeem ? AppTheme.accent.withValues(alpha: 0.5) : AppTheme.border,
              ),
            ),
            child: Icon(
              typeIcon,
              color: canRedeem ? AppTheme.accent : AppTheme.mutedFg,
              size: 22,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            reward.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.heading(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reward.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.body(
              fontSize: 13,
              color: AppTheme.mutedFg,
              height: 1.35,
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${reward.pointsCost} PTS',
                style: AppFonts.label(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: canRedeem ? AppTheme.accent : AppTheme.mutedFg,
                ),
              ),
              GestureDetector(
                onTap: canRedeem ? onRedeem : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: canRedeem ? AppTheme.accent : AppTheme.muted,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'REDEEM',
                    style: AppFonts.label(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: canRedeem ? AppTheme.background : AppTheme.mutedFg,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
