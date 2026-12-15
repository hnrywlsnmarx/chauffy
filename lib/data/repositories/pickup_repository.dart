import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/pickup_request.dart';
import '../supabase_client_provider.dart';

class PickupRepository {
  PickupRepository(this._client);

  final SupabaseClient _client;

  Stream<List<PickupRequest>> watchRecent() {
    return _client
        .from('pickup_requests')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .limit(20)
        .map((rows) => rows.map(PickupRequest.fromJson).toList());
  }

  Future<PickupRequest> request({required String requestId, String? note}) {
    return _call('request_pickup', {'p_request_id': requestId, 'p_note': note});
  }

  Future<PickupRequest> cancel(String requestId) {
    return _call('cancel_pickup_request', {'p_request_id': requestId});
  }

  Future<PickupRequest> _call(
    String function,
    Map<String, Object?> params,
  ) async {
    final row = await _client.rpc<Map<String, dynamic>>(
      function,
      params: params,
    );
    return PickupRequest.fromJson(row);
  }
}

final pickupRepositoryProvider = Provider<PickupRepository>((ref) {
  return PickupRepository(ref.watch(supabaseClientProvider));
});
