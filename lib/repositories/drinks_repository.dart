import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/app_database.dart';
import '../models/drink_model.dart';

class DrinksRepository {
  final AppDatabase _db = AppDatabase.instance;

  Stream<List<DrinkModel>> getDrinks() => _db.watch('drinks', _fetchAll);

  Stream<List<DrinkModel>> getDrinksByCategory(String category) {
    return _db.watch(
      'drinks',
      () async =>
          (await _fetchAll()).where((d) => d.category == category).toList(),
    );
  }

  Future<List<DrinkModel>> fetchDrinks() => _fetchAll();

  Future<DrinkModel?> getDrinkById(String id) async {
    final db = await _db.database;
    final rows = await db.query(
      'drinks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _drinkFromRow(rows.first);
  }

  Future<void> seedDrinks(List<Map<String, dynamic>> drinksData) async {
    try {
      final db = await _db.database;
      final existing = await db.query('drinks', columns: ['id'], limit: 1);
      if (existing.isNotEmpty) {
        debugPrint('Drinks already seeded');
        return;
      }

      await db.transaction((txn) async {
        for (final drink in drinksData) {
          await txn.insert('drinks', {
            'id': drink['id'],
            'data': jsonEncode(drink),
          });
        }
      });
      _db.notify('drinks');
      debugPrint('Seeding complete!');
    } catch (e) {
      debugPrint('Seed error: $e');
    }
  }

  Future<List<DrinkModel>> _fetchAll() async {
    final db = await _db.database;
    final rows = await db.query('drinks');
    return rows.map(_drinkFromRow).toList();
  }

  DrinkModel _drinkFromRow(Map<String, Object?> row) {
    final data = jsonDecode(row['data'] as String) as Map<String, dynamic>;
    return DrinkModel.fromMap(data);
  }
}
