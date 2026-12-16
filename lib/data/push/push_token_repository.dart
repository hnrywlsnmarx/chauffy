import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase_client_provider.dart';

class PushTokenRepository {
  PushTokenRepository(this._client);

  final SupabaseClient _client;

  Future<void> register(String token, String platform) async {
    await _client.rpc<void>(
      'register_push_token',
      params: {'p_token': token, 'p_platform': platform},
    );
  }

  Future<void> unregister(String token) async {
    await _client.rpc<void>(
      'unregister_push_token',
      params: {'p_token': token},
    );
  }
}

final pushTokenRepositoryProvider = Provider<PushTokenRepository>((ref) {
  return PushTokenRepository(ref.watch(supabaseClientProvider));
});
