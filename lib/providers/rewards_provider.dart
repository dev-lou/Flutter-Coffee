import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reward_model.dart';
import '../repositories/rewards_repository.dart';
import 'auth_provider.dart';

final rewardsRepositoryProvider = Provider<RewardsRepository>((ref) {
  return RewardsRepository();
});

final rewardsStreamProvider = StreamProvider<List<RewardModel>>((ref) {
  return ref.watch(rewardsRepositoryProvider).getRewards();
});

final userRewardsProvider = StreamProvider<List<UserRewardModel>>((ref) {
  final auth = ref.watch(authStateProvider);
  final uid = auth.value?.id;
  if (uid == null) return Stream.value([]);
  return ref.watch(rewardsRepositoryProvider).getUserRewards(uid);
});
