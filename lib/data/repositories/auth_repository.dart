import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile_model.dart';

class AuthRepository {
  final SupabaseClient _client;
  AuthRepository(this._client);

  Future<AuthResponse> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(email: email, password: password);
    if (response.user != null) {
      await _client.from('profiles').upsert({
        'id': response.user!.id,
        'name': name,
        'email': email,
        'onboarding_complete': false,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    return response;
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<bool> signInWithGoogle() async {
    final result = await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.banana://login-callback',
    );
    return result;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<ProfileModel?> getProfile(String userId) async {
    final data = await _client.from('profiles').select().eq('id', userId).maybeSingle();
    if (data == null) return null;
    return ProfileModel.fromJson(data);
  }

  Future<void> upsertProfile(ProfileModel profile) async {
    await _client.from('profiles').upsert(profile.toJson());
  }

  Future<void> ensureProfileExists(User user) async {
    final existing = await _client
        .from('profiles')
        .select('id')
        .eq('id', user.id)
        .maybeSingle();
    if (existing == null) {
      await _client.from('profiles').insert({
        'id': user.id,
        'name': user.userMetadata?['full_name'] ?? user.email?.split('@').first ?? '',
        'email': user.email ?? '',
        'onboarding_complete': false,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }
}
