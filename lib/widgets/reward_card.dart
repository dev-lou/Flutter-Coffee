import 'package:flutter/material.dart';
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
        typeIcon = Icons.local_cafe;
        break;
      case 'free_pastry':
        typeIcon = Icons.cookie;
        break;
      case 'voucher':
        typeIcon = Icons.confirmation_number;
        break;
      case 'birthday':
        typeIcon = Icons.cake;
        break;
      default:
        typeIcon = Icons.card_giftcard;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: canRedeem
            ? const Color(0xFFC8860A).withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: canRedeem
              ? const Color(0xFFC8860A).withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: canRedeem
                  ? const Color(0xFFC8860A).withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              typeIcon,
              color: canRedeem
                  ? const Color(0xFFC8860A)
                  : Colors.white.withValues(alpha: 0.3),
              size: 24,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            reward.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reward.description,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${reward.pointsCost} pts',
                style: TextStyle(
                  color: canRedeem
                      ? const Color(0xFFC8860A)
                      : Colors.white.withValues(alpha: 0.3),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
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
                    color: canRedeem
                        ? const Color(0xFFC8860A)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Redeem',
                    style: TextStyle(
                      color: canRedeem
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.3),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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
