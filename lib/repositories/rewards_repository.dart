import 'package:uuid/uuid.dart';

import '../core/utils/tier_calculator.dart';
import '../data/app_database.dart';
import '../models/reward_model.dart';

class RewardsRepository {
  final AppDatabase _db = AppDatabase.instance;

  Stream<List<RewardModel>> getRewards() {
    return _db.watch('rewards', () async {
      final db = await _db.database;
      final rows = await db.query('rewards', where: 'isAvailable = 1');
      return rows.map((row) {
        final map = Map<String, dynamic>.from(row);
        map['isAvailable'] = row['isAvailable'] == 1;
        return RewardModel.fromMap(map);
      }).toList();
    });
  }

  Stream<List<UserRewardModel>> getUserRewards(String userId) {
    return _db.watch('userRewards', () async {
      final db = await _db.database;
      final rows = await db.query(
        'userRewards',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'redeemedAt DESC',
      );
      return rows.map((row) {
        final map = Map<String, dynamic>.from(row);
        map['isUsed'] = row['isUsed'] == 1;
        return UserRewardModel.fromMap(map, row['id'] as String);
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

    final db = await _db.database;
    await db.transaction((txn) async {
      final users = await txn.query(
        'users',
        columns: ['brewPoints'],
        where: 'uid = ?',
        whereArgs: [userId],
        limit: 1,
      );
      if (users.isEmpty) throw Exception('User not found');

      final points = users.first['brewPoints'] as int? ?? 0;
      if (points < pointsCost) throw Exception('Not enough points');

      final rewards = await txn.query(
        'rewards',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [rewardId],
        limit: 1,
      );
      if (rewards.isEmpty) throw Exception('Reward not found');

      final remaining = points - pointsCost;
      await txn.update(
        'users',
        {'brewPoints': remaining, 'tier': TierCalculator.calculate(remaining)},
        where: 'uid = ?',
        whereArgs: [userId],
      );
      await txn.insert('userRewards', {
        'id': const Uuid().v4(),
        'userId': userId,
        'rewardId': rewardId,
        'redeemedAt': DateTime.now().toIso8601String(),
        'isUsed': 0,
      });
    });

    _db.notify('users');
    _db.notify('userRewards');
  }
}
