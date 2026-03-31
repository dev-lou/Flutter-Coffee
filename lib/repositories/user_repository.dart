import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class UserRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Stream<UserModel?> getUserStream(String uid) {
    return _supabase
        .from('users')
        .stream(primaryKey: ['uid'])
        .eq('uid', uid)
        .map((data) {
          if (data.isEmpty) return null;
          return UserModel.fromMap(data.first);
        });
  }

  Future<UserModel?> getUser(String uid) async {
    final data = await _supabase
        .from('users')
        .select()
        .eq('uid', uid)
        .maybeSingle();
    if (data == null) return null;
    return UserModel.fromMap(data);
  }

  Future<void> updateBrewPoints(String uid, int points) async {
    await _supabase.from('users').update({'brewPoints': points}).eq('uid', uid);
  }

  Future<void> updateTier(String uid, String tier) async {
    await _supabase.from('users').update({'tier': tier}).eq('uid', uid);
  }

  Future<void> toggleFavorite(String uid, String drinkId) async {
    await _supabase.rpc(
      'toggle_favorite',
      params: {'p_user_id': uid, 'p_drink_id': drinkId},
    );
  }

  Future<void> addPoints(String uid, int currentPoints, int pointsToAdd) async {
    final newPoints = currentPoints + pointsToAdd;
    String tier;
    if (newPoints >= 500) {
      tier = 'Platinum';
    } else if (newPoints >= 200) {
      tier = 'Gold';
    } else {
      tier = 'Bronze';
    }

    await _supabase
        .from('users')
        .update({'brewPoints': newPoints, 'tier': tier})
        .eq('uid', uid);
  }
}
