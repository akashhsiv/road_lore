import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user_model.dart';
import '../models/profile_model.dart';

class AuthRepository {
  const AuthRepository(this._client);

  final SupabaseClient _client;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  User? get currentUser => _client.auth.currentUser;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
    );
  }

  Future<AuthResponse> continueAsGuest() {
    return _client.auth.signInAnonymously();
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<AppUserModel?> currentAppUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final row = await _client
        .from('users')
        .select('id,email,role,is_anonymous')
        .eq('id', user.id)
        .maybeSingle();

    if (row == null) {
      return AppUserModel(
        id: user.id,
        email: user.email,
        isAnonymous: user.isAnonymous,
      );
    }

    return AppUserModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<bool> isAdmin() async {
    final appUser = await currentAppUser();
    return appUser?.isAdmin ?? false;
  }

  Future<ProfileModel?> profile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final row = await _client
        .from('profiles')
        .select()
        .eq('user_id', user.id)
        .maybeSingle();

    return row == null
        ? null
        : ProfileModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<void> upsertProfile(ProfileModel profile) async {
    await _client.from('profiles').upsert(profile.toJson());
  }
}
