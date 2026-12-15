import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase_client_provider.dart';

class AuthRepository {
  AuthRepository(this._auth);

  final GoTrueClient _auth;

  String? get currentUserId => _auth.currentUser?.id;

  Stream<String?> userIdChanges() => _userIds().distinct();

  Stream<String?> _userIds() async* {
    yield currentUserId;
    yield* _auth.onAuthStateChange.map((state) => state.session?.user.id);
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> signOut() => _auth.signOut();
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider).auth);
});
