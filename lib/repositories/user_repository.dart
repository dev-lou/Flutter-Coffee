import 'dart:convert';

import '../core/utils/tier_calculator.dart';
import '../data/app_database.dart';
import '../models/user_model.dart';

class UserRepository {
  final AppDatabase _db = AppDatabase.instance;

  Stream<UserModel?> getUserStream(String uid) {
    return _db.watch('users', () => getUser(uid));
  }

  Future<UserModel?> getUser(String uid) async {
    final db = await _db.database;
    final rows = await db.query(
      'users',
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(Map<String, dynamic>.from(rows.first));
  }

  Future<void> updateBrewPoints(String uid, int points) async {
    final db = await _db.database;
    await db.update(
      'users',
      {'brewPoints': points},
      where: 'uid = ?',
      whereArgs: [uid],
    );
    _db.notify('users');
  }

  Future<void> updateTier(String uid, String tier) async {
    final db = await _db.database;
    await db.update(
      'users',
      {'tier': tier},
      where: 'uid = ?',
      whereArgs: [uid],
    );
    _db.notify('users');
  }

  Future<void> toggleFavorite(String uid, String drinkId) async {
    final db = await _db.database;
    final rows = await db.query(
      'users',
      columns: ['favoriteIds'],
      where: 'uid = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isEmpty) return;

    final favorites = List<String>.from(
      jsonDecode(rows.first['favoriteIds'] as String? ?? '[]'),
    );
    if (favorites.contains(drinkId)) {
      favorites.remove(drinkId);
    } else {
      favorites.add(drinkId);
    }

    await db.update(
      'users',
      {'favoriteIds': jsonEncode(favorites)},
      where: 'uid = ?',
      whereArgs: [uid],
    );
    _db.notify('users');
  }

  Future<void> addPoints(String uid, int currentPoints, int pointsToAdd) async {
    final newPoints = currentPoints + pointsToAdd;
    final tier = TierCalculator.calculate(newPoints);

    final db = await _db.database;
    await db.update(
      'users',
      {'brewPoints': newPoints, 'tier': tier},
      where: 'uid = ?',
      whereArgs: [uid],
    );
    _db.notify('users');
  }
}
