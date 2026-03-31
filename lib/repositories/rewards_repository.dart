import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/reward_model.dart';

class RewardsRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Stream<List<RewardModel>> getRewards() {
    return _supabase
        .from('rewards')
        .stream(primaryKey: ['id'])
        .eq('isAvailable', true)
        .map((data) {
          return data.map((item) => RewardModel.fromMap(item)).toList();
        });
  }

  Stream<List<UserRewardModel>> getUserRewards(String userId) {
    return _supabase
        .from('userRewards')
        .stream(primaryKey: ['id'])
        .eq('userId', userId)
        .map((data) {
          return data.map((item) {
            final id = item['id'] as String;
            return UserRewardModel.fromMap(item, id);
          }).toList();
        });
  }

  Future<void> redeemReward(
    String userId,
    String rewardId,
    int pointsCost,
    int currentPoints,
  ) async {
    if (currentPoints < pointsCost) throw Exception('Not enough points');

    await _supabase.rpc(
      'redeem_reward',
      params: {
        'p_user_id': userId,
        'p_reward_id': rewardId,
        'p_points_cost': pointsCost,
      },
    );
  }
}
