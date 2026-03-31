import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/drink_model.dart';

class DrinksRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Stream<List<DrinkModel>> getDrinks() {
    return _supabase.from('drinks').stream(primaryKey: ['id']).map((snapshot) {
      return snapshot.map((data) => DrinkModel.fromMap(data)).toList();
    });
  }

  Stream<List<DrinkModel>> getDrinksByCategory(String category) {
    return _supabase
        .from('drinks')
        .stream(primaryKey: ['id'])
        .eq('category', category)
        .map((snapshot) {
          return snapshot.map((data) => DrinkModel.fromMap(data)).toList();
        });
  }

  Future<List<DrinkModel>> fetchDrinks() async {
    final data = await _supabase.from('drinks').select();
    return data.map((row) => DrinkModel.fromMap(row)).toList();
  }

  Future<DrinkModel?> getDrinkById(String id) async {
    final data = await _supabase
        .from('drinks')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return DrinkModel.fromMap(data);
  }

  Future<void> seedDrinks(List<Map<String, dynamic>> drinksData) async {
    try {
      final response = await _supabase.from('drinks').select('id').limit(1);
      if (response.isNotEmpty) {
        debugPrint('Drinks already seeded: ${response.length} found');
        return;
      }

      debugPrint('Seeding ${drinksData.length} drinks...');
      await _supabase.from('drinks').insert(drinksData);
      debugPrint('Seeding complete!');
    } catch (e) {
      debugPrint('Seed error: $e');
    }
  }
}
