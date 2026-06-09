import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  const SupabaseService(this.client);

  final SupabaseClient client;

  User? get currentUser => client.auth.currentUser;
  bool get isAuthenticated => currentUser != null;
  bool get isAnonymous => currentUser?.isAnonymous ?? false;

  Stream<AuthState> get authChanges => client.auth.onAuthStateChange;
}
