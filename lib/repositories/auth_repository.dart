import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  Future<bool> signInWithGoogle() async {
    // Note: On mobile, this usually requires native Google Sign-In setup.
    // On Web, this redirects to Google.
    return await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.brew://login-callback',
    );
  }

  Future<AuthResponse> signInWithEmail(String email, String password) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user != null) {
      await _createOrUpdateUserDoc(response.user!);
    }
    return response;
  }

  Future<AuthResponse> signUpWithEmail(
    String email,
    String password,
    String name,
  ) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
    if (response.user != null) {
      await _createOrUpdateUserDoc(response.user!, name: name);
    }
    return response;
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<void> _createOrUpdateUserDoc(User user, {String? name}) async {
    final userData = await _supabase
        .from('users')
        .select()
        .eq('uid', user.id)
        .maybeSingle();

    if (userData == null) {
      final userModel = UserModel(
        uid: user.id,
        name: name ?? user.userMetadata?['full_name'] ?? 'Coffee Lover',
        email: user.email ?? '',
        photoUrl: user.userMetadata?['avatar_url'] ?? '',
        brewPoints: 0,
        tier: 'Bronze',
        createdAt: DateTime.now(),
      );
      await _supabase.from('users').insert(userModel.toMap());
    } else {
      await _supabase.from('users').update({
        'name': name ?? user.userMetadata?['full_name'] ?? userData['name'],
        'email': user.email ?? userData['email'],
        'photoUrl': user.userMetadata?['avatar_url'] ?? userData['photoUrl'],
      }).eq('uid', user.id);
    }
  }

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
}
